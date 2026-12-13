import type { BlogComment } from "../../types";

/**
 * Likes et commentaires simulés, en mémoire, avec les règles de l'API : réponses à un seul niveau,
 * modification 15 minutes, racine supprimée conservée si elle a des réponses, masquage au 3e signalement.
 */

export type Viewer = { id: string; firstName: string; lastName: string; emailVerified: boolean } | undefined;

type StoredComment = {
  id: string;
  articleId: string;
  parentId: string | null;
  authorId: string | null;
  author: { name: string; initials: string } | null;
  replyToName: string | null;
  body: string;
  status: "visible" | "deleted";
  likes: Set<string>;
  reports: Set<string>;
  createdAt: number;
  editedAt: number | null;
};

const EDIT_WINDOW_MS = 15 * 60 * 1000;
const REPORTS_TO_HIDE = 3;
const PREVIEW = 2;

const articleLikes = new Map<string, Set<string>>();
const comments = new Map<string, StoredComment>();

function seed(articleId: string, body: string, name: string, minutesAgo: number, parentId: string | null = null): string {
  const id = crypto.randomUUID();
  const [first = "", last = ""] = name.split(" ");
  comments.set(id, {
    id,
    articleId,
    parentId,
    authorId: null,
    author: { name: `${first} ${last.charAt(0)}.`, initials: `${first.charAt(0)}${last.charAt(0)}`.toUpperCase() },
    replyToName: null,
    body,
    status: "visible",
    likes: new Set(Array.from({ length: Math.max(0, 6 - (minutesAgo % 7)) }, (_, i) => `seed-${i}`)),
    reports: new Set(),
    createdAt: Date.now() - minutesAgo * 60_000,
    editedAt: null,
  });
  return id;
}

let seeded = false;
/** Quelques échanges de démonstration sur le premier article. */
export function seedSocial(firstArticleId: string): void {
  if (seeded) return;
  seeded = true;
  articleLikes.set(firstArticleId, new Set(Array.from({ length: 12 }, (_, i) => `seed-${i}`)));
  const root = seed(firstArticleId, "Très clair, merci ! Je marche 20 minutes après le déjeuner depuis une semaine.", "Mireille Nkoulou", 300);
  seed(firstArticleId, "Pareil, et je dors mieux depuis.", "Ousmane Sow", 240, root);
  seed(firstArticleId, "Est-ce que monter les escaliers compte aussi ?", "Aya Kouassi", 60);
}

const isVisible = (c: StoredComment) => c.status === "visible" || (c.status === "deleted" && repliesOf(c.id).length > 0);
const repliesOf = (id: string) =>
  [...comments.values()].filter((c) => c.parentId === id && c.status === "visible").sort((a, b) => a.createdAt - b.createdAt);

function out(c: StoredComment, viewer: Viewer, withReplies: boolean): BlogComment {
  const deleted = c.status === "deleted";
  const mine = !!viewer && c.authorId === viewer.id;
  const replies = c.parentId ? [] : repliesOf(c.id);
  return {
    id: c.id,
    parent_id: c.parentId,
    author: deleted ? null : c.author,
    body: deleted ? "" : c.body,
    status: c.status,
    is_mine: mine && !deleted,
    liked: !!viewer && c.likes.has(viewer.id),
    likes_count: c.likes.size,
    replies_count: replies.length,
    reply_to_name: c.replyToName,
    edited: c.editedAt !== null,
    can_edit: mine && !deleted && Date.now() - c.createdAt < EDIT_WINDOW_MS,
    created_at: new Date(c.createdAt).toISOString(),
    ...(withReplies ? { replies: replies.slice(0, PREVIEW).map((r) => out(r, viewer, false)) } : {}),
  };
}

export const articleLikesCount = (articleId: string) => articleLikes.get(articleId)?.size ?? 0;
export const articleLiked = (articleId: string, viewer: Viewer) => !!viewer && !!articleLikes.get(articleId)?.has(viewer.id);
export const articleCommentsCount = (articleId: string) =>
  [...comments.values()].filter((c) => c.articleId === articleId && c.status === "visible").length;

export function setArticleLike(articleId: string, userId: string, liked: boolean) {
  const set = articleLikes.get(articleId) ?? new Set<string>();
  if (liked) set.add(userId);
  else set.delete(userId);
  articleLikes.set(articleId, set);
  return { liked, likes_count: set.size };
}

export function listRoots(articleId: string, viewer: Viewer): BlogComment[] {
  return [...comments.values()]
    .filter((c) => c.articleId === articleId && c.parentId === null && isVisible(c))
    .sort((a, b) => b.createdAt - a.createdAt)
    .map((c) => out(c, viewer, true));
}

export function listReplies(id: string, viewer: Viewer): BlogComment[] | undefined {
  const root = comments.get(id);
  if (!root || root.parentId !== null || !isVisible(root)) return undefined;
  return repliesOf(id).map((r) => out(r, viewer, false));
}

export function addComment(articleId: string, viewer: NonNullable<Viewer>, body: string, parentId: string | null): BlogComment | "not_found" {
  let parent = parentId ? comments.get(parentId) : undefined;
  if (parentId && (!parent || parent.articleId !== articleId || !isVisible(parent))) return "not_found";
  let replyToName: string | null = null;
  if (parent?.parentId) {
    replyToName = parent.author?.name ?? null;
    parent = comments.get(parent.parentId);
  }
  const id = crypto.randomUUID();
  const c: StoredComment = {
    id,
    articleId,
    parentId: parent?.id ?? null,
    authorId: viewer.id,
    author: {
      name: `${viewer.firstName} ${viewer.lastName.charAt(0)}.`.trim(),
      initials: `${viewer.firstName.charAt(0)}${viewer.lastName.charAt(0)}`.toUpperCase(),
    },
    replyToName,
    body: body.trim(),
    status: "visible",
    likes: new Set(),
    reports: new Set(),
    createdAt: Date.now(),
    editedAt: null,
  };
  comments.set(id, c);
  return out(c, viewer, c.parentId === null);
}

type Failure = "not_found" | "not_comment_author" | "edit_window_closed" | "cannot_report_own_comment";

function owned(id: string, viewer: NonNullable<Viewer>): StoredComment | Failure {
  const c = comments.get(id);
  if (!c || c.status !== "visible") return "not_found";
  return c.authorId === viewer.id ? c : "not_comment_author";
}

export function editComment(id: string, viewer: NonNullable<Viewer>, body: string): BlogComment | Failure {
  const c = owned(id, viewer);
  if (typeof c === "string") return c;
  if (Date.now() - c.createdAt >= EDIT_WINDOW_MS) return "edit_window_closed";
  c.body = body.trim();
  c.editedAt = Date.now();
  return out(c, viewer, false);
}

export function removeComment(id: string, viewer: NonNullable<Viewer>): Failure | null {
  const c = owned(id, viewer);
  if (typeof c === "string") return c;
  if (c.parentId === null && repliesOf(c.id).length > 0) c.status = "deleted";
  else comments.delete(id);
  return null;
}

export function likeComment(id: string, viewer: NonNullable<Viewer>, liked: boolean) {
  const c = comments.get(id);
  if (!c || c.status !== "visible") return undefined;
  if (liked) c.likes.add(viewer.id);
  else c.likes.delete(viewer.id);
  return { liked, likes_count: c.likes.size };
}

export function reportComment(id: string, viewer: NonNullable<Viewer>): Failure | null {
  const c = comments.get(id);
  if (!c || c.status !== "visible") return "not_found";
  if (c.authorId === viewer.id) return "cannot_report_own_comment";
  c.reports.add(viewer.id);
  if (c.reports.size >= REPORTS_TO_HIDE) comments.delete(id);
  return null;
}
