"use client";

import { useFormatter, useTranslations } from "next-intl";
import { useCallback, useEffect, useId, useRef, useState, type FormEvent } from "react";

import { Icon } from "@/components/icons/Icon";
import type { BlogComment, BlogCommentsPage, BlogLikeState, BlogReportReason } from "@/server/data/types";

/**
 * Likes et commentaires d'un article : îlot client chargé à l'approche de la section, jamais indexé
 * (le contenu de l'utilisateur n'entre pas dans le HTML servi aux moteurs). Tous les appels passent
 * par le proxy /api du site ; un 401 sur /viewer signifie visiteur non connecté.
 */

const MAX_LENGTH = 1000;
const REASONS: BlogReportReason[] = ["spam", "abuse", "misinformation", "other"];

type Problem = { status: number; code?: string };
type Outcome<T> = { ok: true; data: T } | { ok: false; problem: Problem };

async function request<T>(path: string, init?: { method?: string; body?: unknown }): Promise<Outcome<T>> {
  try {
    const response = await fetch(`/api/${path}`, {
      method: init?.method ?? "GET",
      cache: "no-store",
      headers: init?.body === undefined ? undefined : { "content-type": "application/json" },
      body: init?.body === undefined ? undefined : JSON.stringify(init.body),
    });
    if (response.status === 204) return { ok: true, data: null as T };
    const json: unknown = await response.json().catch(() => null);
    if (response.ok) return { ok: true, data: json as T };
    const code = typeof json === "object" && json !== null && "code" in json ? String(json.code) : undefined;
    return { ok: false, problem: { status: response.status, code } };
  } catch {
    return { ok: false, problem: { status: 0 } };
  }
}

type Labels = ReturnType<typeof useTranslations<"web.blog.social">>;

function errorMessage(t: Labels, problem: Problem): string {
  if (problem.code === "email_not_verified") return t("verify_email");
  if (problem.status === 429) return t("rate_limited");
  if (problem.code === "edit_window_closed") return t("edit_closed");
  if (problem.status === 401) return t("login_prompt");
  return t("error");
}

type Viewer = "unknown" | "anonymous" | "member";

type Shared = {
  t: Labels;
  viewer: Viewer;
  loginHref: string;
  onError: (problem: Problem) => void;
  onReply: (root: BlogComment, target: BlogComment) => void;
  onChange: (comment: BlogComment) => void;
  onRemove: (comment: BlogComment) => void;
  onReplies: (rootId: string, replies: BlogComment[]) => void;
};

export function ArticleSocial({ slug, loginHref, likesCount }: { slug: string; loginHref: string; likesCount: number }) {
  const t = useTranslations("web.blog.social");
  const sectionRef = useRef<HTMLElement>(null);
  const [visible, setVisible] = useState(false);
  const [viewer, setViewer] = useState<Viewer>("unknown");
  const [like, setLike] = useState<BlogLikeState>({ liked: false, likes_count: likesCount });
  const [page, setPage] = useState<BlogCommentsPage | null>(null);
  const [loadingMore, setLoadingMore] = useState(false);
  const [notice, setNotice] = useState<string | null>(null);
  const [replyTo, setReplyTo] = useState<{ root: BlogComment; target: BlogComment } | null>(null);

  const onError = useCallback((problem: Problem) => setNotice(errorMessage(t, problem)), [t]);

  // Chargement différé : rien n'est demandé tant que la section n'approche pas de l'écran.
  useEffect(() => {
    const node = sectionRef.current;
    if (!node) return;
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((e) => e.isIntersecting)) {
          setVisible(true);
          observer.disconnect();
        }
      },
      { rootMargin: "600px 0px" },
    );
    observer.observe(node);
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    if (!visible) return;
    let cancelled = false;
    void (async () => {
      const [state, comments] = await Promise.all([
        request<BlogLikeState>(`blog/articles/${slug}/viewer`),
        request<BlogCommentsPage>(`blog/articles/${slug}/comments`),
      ]);
      if (cancelled) return;
      if (state.ok) {
        setViewer("member");
        setLike(state.data);
      } else {
        setViewer("anonymous");
      }
      if (comments.ok) setPage(comments.data);
      else setNotice(t("error"));
    })();
    return () => {
      cancelled = true;
    };
  }, [visible, slug, t]);

  async function toggleLike() {
    const next = !like.liked;
    const previous = like;
    setLike({ liked: next, likes_count: Math.max(0, like.likes_count + (next ? 1 : -1)) });
    const r = await request<BlogLikeState>(`blog/articles/${slug}/like`, { method: next ? "PUT" : "DELETE" });
    if (r.ok) setLike(r.data);
    else {
      setLike(previous);
      onError(r.problem);
    }
  }

  async function loadMore() {
    if (!page?.next_cursor) return;
    setLoadingMore(true);
    const r = await request<BlogCommentsPage>(`blog/articles/${slug}/comments?cursor=${encodeURIComponent(page.next_cursor)}`);
    setLoadingMore(false);
    if (r.ok) setPage({ ...r.data, results: [...page.results, ...r.data.results] });
    else onError(r.problem);
  }

  const updateTree = (map: (c: BlogComment) => BlogComment | null) =>
    setPage((p) => {
      if (!p) return p;
      const walk = (list: BlogComment[]): BlogComment[] =>
        list.flatMap((c) => {
          const mapped = map(c);
          if (!mapped) return [];
          return [mapped.replies ? { ...mapped, replies: walk(mapped.replies) } : mapped];
        });
      return { ...p, results: walk(p.results) };
    });

  function created(comment: BlogComment) {
    setNotice(null);
    setPage((p) => {
      if (!p) return p;
      if (!comment.parent_id) return { ...p, results: [{ ...comment, replies: [] }, ...p.results], comments_count: p.comments_count + 1 };
      return {
        ...p,
        comments_count: p.comments_count + 1,
        results: p.results.map((root) =>
          root.id === comment.parent_id
            ? { ...root, replies_count: root.replies_count + 1, replies: [...(root.replies ?? []), comment] }
            : root,
        ),
      };
    });
    setReplyTo(null);
  }

  const shared: Shared = {
    t,
    viewer,
    loginHref,
    onError,
    onReply: (root, target) => setReplyTo({ root, target }),
    onChange: (comment) => updateTree((c) => (c.id === comment.id ? { ...comment, replies: c.replies } : c)),
    onReplies: (rootId, replies) => updateTree((c) => (c.id === rootId ? { ...c, replies } : c)),
    onRemove: (comment) => {
      setPage((p) => (p ? { ...p, comments_count: Math.max(0, p.comments_count - 1) } : p));
      updateTree((c) => {
        if (c.id === comment.id) {
          // Une racine qui garde des réponses reste affichée comme « Commentaire supprimé ».
          return !c.parent_id && c.replies_count > 0 ? { ...c, status: "deleted", author: null, body: "", is_mine: false, can_edit: false } : null;
        }
        if (c.id === comment.parent_id) return { ...c, replies_count: Math.max(0, c.replies_count - 1) };
        return c;
      });
    },
  };

  return (
    <section ref={sectionRef} id="comments" className="blog-social mt48" aria-labelledby="comments-title" data-nosnippet>
      <div className="blog-social-head">
        <h2 id="comments-title" className="h3">
          {page ? t("count", { count: page.comments_count }) : t("title")}
        </h2>
        <LikeButton
          liked={like.liked}
          count={like.likes_count}
          label={t("like_article")}
          countLabel={t("likes", { count: like.likes_count })}
          disabled={viewer !== "member"}
          onClick={toggleLike}
        />
      </div>

      {notice ? (
        <p className="note warn mt16" role="alert">
          <Icon name="info" />
          <span>{notice}</span>
        </p>
      ) : null}

      {viewer === "member" ? (
        <Composer t={t} slug={slug} onCreated={created} onError={onError} />
      ) : viewer === "anonymous" ? (
        <p className="card soft blog-login mt16">
          <span>{t("login_prompt")}</span>
          <a className="btn sm" href={loginHref}>
            {t("login")}
          </a>
        </p>
      ) : null}

      <p className="small muted mt8">{t("rules")}</p>

      {page === null ? (
        <p className="muted mt24" aria-live="polite">
          {visible ? t("loading") : null}
        </p>
      ) : page.results.length === 0 ? (
        <p className="muted mt24">{t("empty")}</p>
      ) : (
        <ol className="comment-list mt24">
          {page.results.map((root) => (
            <li key={root.id}>
              <CommentItem comment={root} shared={shared} root={root} />
              <Replies root={root} shared={shared} />
              {replyTo?.root.id === root.id ? (
                <Composer
                  t={t}
                  slug={slug}
                  parent={replyTo.target}
                  onCreated={created}
                  onError={onError}
                  onCancel={() => setReplyTo(null)}
                />
              ) : null}
            </li>
          ))}
        </ol>
      )}

      {page?.next_cursor ? (
        <button type="button" className="btn ghost mt24" onClick={loadMore} disabled={loadingMore}>
          {t("more")}
        </button>
      ) : null}
    </section>
  );
}

function LikeButton(props: { liked: boolean; count: number; label: string; countLabel: string; disabled: boolean; onClick: () => void; small?: boolean }) {
  return (
    <button
      type="button"
      className={`like-btn${props.liked ? " on" : ""}${props.small ? " sm" : ""}`}
      aria-pressed={props.liked}
      aria-label={`${props.label} (${props.countLabel})`}
      title={props.label}
      disabled={props.disabled}
      onClick={props.onClick}
    >
      <Icon name="heart" />
      <span aria-hidden="true">{props.count}</span>
    </button>
  );
}

function Composer(props: {
  t: Labels;
  slug: string;
  parent?: BlogComment;
  onCreated: (c: BlogComment) => void;
  onError: (p: Problem) => void;
  onCancel?: () => void;
}) {
  const { t, parent } = props;
  const id = useId();
  const [body, setBody] = useState("");
  const [sending, setSending] = useState(false);
  const ref = useRef<HTMLTextAreaElement>(null);
  const name = parent?.author?.name ?? "";

  useEffect(() => {
    if (parent) ref.current?.focus();
  }, [parent]);

  async function submit(event: FormEvent) {
    event.preventDefault();
    const text = body.trim();
    if (!text || sending) return;
    setSending(true);
    const r = await request<BlogComment>(`blog/articles/${props.slug}/comments`, {
      method: "POST",
      body: { body: text, parent_id: parent?.id ?? null },
    });
    setSending(false);
    if (r.ok) {
      setBody("");
      props.onCreated(r.data);
    } else props.onError(r.problem);
  }

  const label = parent ? t("reply_placeholder", { name }) : t("placeholder");
  return (
    <form className={`comment-form${parent ? " reply" : ""} mt16`} onSubmit={submit}>
      <label htmlFor={id} className="sr-only">
        {label}
      </label>
      <textarea
        ref={ref}
        id={id}
        className="input"
        rows={parent ? 2 : 3}
        maxLength={MAX_LENGTH}
        placeholder={label}
        value={body}
        onChange={(e) => setBody(e.target.value)}
        required
      />
      <div className="comment-form-foot">
        <span className="small muted" aria-live="polite">
          {body.length > MAX_LENGTH - 200 ? t("chars_left", { count: MAX_LENGTH - body.length }) : null}
        </span>
        {props.onCancel ? (
          <button type="button" className="btn ghost sm" onClick={props.onCancel}>
            {t("cancel")}
          </button>
        ) : null}
        <button type="submit" className="btn sm" disabled={sending || !body.trim()}>
          {sending ? t("sending") : t("send")}
        </button>
      </div>
    </form>
  );
}

function Replies({ root, shared }: { root: BlogComment; shared: Shared }) {
  const [loading, setLoading] = useState(false);
  const list = root.replies ?? [];
  const hidden = root.replies_count - list.length;

  async function expand() {
    setLoading(true);
    const r = await request<BlogComment[]>(`blog/comments/${root.id}/replies`);
    setLoading(false);
    if (r.ok) shared.onReplies(root.id, r.data);
    else shared.onError(r.problem);
  }

  if (list.length === 0 && hidden <= 0) return null;
  return (
    <div className="comment-replies">
      {list.length > 0 ? (
        <ol>
          {list.map((reply) => (
            <li key={reply.id}>
              <CommentItem comment={reply} shared={shared} root={root} />
            </li>
          ))}
        </ol>
      ) : null}
      {hidden > 0 ? (
        <button type="button" className="link-btn small" onClick={expand} disabled={loading}>
          {shared.t("show_replies", { count: root.replies_count })}
        </button>
      ) : null}
    </div>
  );
}

function CommentItem({ comment, shared, root }: { comment: BlogComment; shared: Shared; root: BlogComment }) {
  const { t, viewer } = shared;
  const format = useFormatter();
  const [editing, setEditing] = useState(false);
  const [draft, setDraft] = useState(comment.body);
  const [reporting, setReporting] = useState(false);
  const [reported, setReported] = useState(false);
  const [busy, setBusy] = useState(false);
  const member = viewer === "member";

  if (comment.status === "deleted") {
    return (
      <article className="comment deleted">
        <p className="muted small">{t("deleted")}</p>
      </article>
    );
  }

  async function toggleLike() {
    const next = !comment.liked;
    shared.onChange({ ...comment, liked: next, likes_count: Math.max(0, comment.likes_count + (next ? 1 : -1)) });
    const r = await request<BlogLikeState>(`blog/comments/${comment.id}/like`, { method: next ? "PUT" : "DELETE" });
    if (r.ok) shared.onChange({ ...comment, ...r.data });
    else {
      shared.onChange(comment);
      shared.onError(r.problem);
    }
  }

  async function save(event: FormEvent) {
    event.preventDefault();
    const text = draft.trim();
    if (!text) return;
    setBusy(true);
    const r = await request<BlogComment>(`blog/comments/${comment.id}`, { method: "PATCH", body: { body: text } });
    setBusy(false);
    if (r.ok) {
      setEditing(false);
      shared.onChange(r.data);
    } else shared.onError(r.problem);
  }

  async function remove() {
    if (!window.confirm(t("delete_confirm"))) return;
    setBusy(true);
    const r = await request<null>(`blog/comments/${comment.id}`, { method: "DELETE" });
    setBusy(false);
    if (r.ok) shared.onRemove(comment);
    else shared.onError(r.problem);
  }

  async function report(reason: BlogReportReason) {
    setBusy(true);
    const r = await request<null>(`blog/comments/${comment.id}/report`, { method: "POST", body: { reason } });
    setBusy(false);
    setReporting(false);
    if (r.ok) setReported(true);
    else shared.onError(r.problem);
  }

  return (
    <article className={`comment${comment.status === "pending" ? " pending" : ""}`}>
      <span className="comment-avatar" aria-hidden="true">
        {comment.author?.initials}
      </span>
      <div className="comment-main">
        <p className="comment-meta small">
          <strong>{comment.author?.name}</strong>
          {comment.reply_to_name ? <span className="muted"> · {t("replying_to", { name: comment.reply_to_name })}</span> : null}
          <span className="muted">
            {" · "}
            <time dateTime={comment.created_at}>{format.relativeTime(new Date(comment.created_at))}</time>
            {comment.edited ? ` · ${t("edited")}` : null}
          </span>
        </p>

        {comment.status === "pending" ? <p className="small comment-pending">{t("pending")}</p> : null}

        {editing ? (
          <form className="comment-form mt8" onSubmit={save}>
            <textarea
              className="input"
              rows={3}
              maxLength={MAX_LENGTH}
              value={draft}
              onChange={(e) => setDraft(e.target.value)}
              aria-label={t("edit")}
              required
            />
            <div className="comment-form-foot">
              <span />
              <button type="button" className="btn ghost sm" onClick={() => setEditing(false)}>
                {t("cancel")}
              </button>
              <button type="submit" className="btn sm" disabled={busy || !draft.trim()}>
                {t("save")}
              </button>
            </div>
          </form>
        ) : (
          <p className="comment-body">{comment.body}</p>
        )}

        <div className="comment-actions small">
          <LikeButton
            small
            liked={comment.liked}
            count={comment.likes_count}
            label={t("like")}
            countLabel={t("likes", { count: comment.likes_count })}
            disabled={!member || comment.status !== "visible"}
            onClick={toggleLike}
          />
          {member && comment.status === "visible" ? (
            <button type="button" className="link-btn" onClick={() => shared.onReply(root, comment)}>
              {t("reply")}
            </button>
          ) : null}
          {!member && viewer === "anonymous" ? (
            <a className="link-btn" href={shared.loginHref}>
              {t("reply")}
            </a>
          ) : null}
          {comment.can_edit && !editing ? (
            <button type="button" className="link-btn" onClick={() => (setDraft(comment.body), setEditing(true))}>
              {t("edit")}
            </button>
          ) : null}
          {comment.is_mine ? (
            <button type="button" className="link-btn" onClick={remove} disabled={busy}>
              {t("delete")}
            </button>
          ) : null}
          {member && !comment.is_mine && !reported ? (
            <button type="button" className="link-btn" aria-expanded={reporting} onClick={() => setReporting((v) => !v)}>
              {t("report")}
            </button>
          ) : null}
          {reported ? (
            <span className="muted" role="status">
              {t("reported")}
            </span>
          ) : null}
        </div>

        {reporting ? (
          <fieldset className="comment-report small">
            <legend>{t("report_title")}</legend>
            {REASONS.map((reason) => (
              <button key={reason} type="button" className="btn ghost sm" disabled={busy} onClick={() => report(reason)}>
                {t(`reason_${reason}`)}
              </button>
            ))}
          </fieldset>
        ) : null}
      </div>
    </article>
  );
}
