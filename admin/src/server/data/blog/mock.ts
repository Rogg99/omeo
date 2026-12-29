import "server-only";

import { randomUUID } from "node:crypto";

import { audit, matches, paginate, problem, run } from "@/server/mock/runtime";

import type { BlogCommentRow, BlogModerationRepository, BlogTopic, BlogTopicPillar } from ".";

const now = Date.now();
const ago = (hours: number) => new Date(now - hours * 3_600_000).toISOString();
const article = {
  id: "0193b000-0000-7000-8000-000000000001",
  title: "10 000 pas par jour : mythe ou repère utile ?",
  slug: "10000-pas-par-jour-mythe-ou-repere",
};

/** Commentaires de démonstration : un en attente (lien), un signalé deux fois, un masqué au 3e signalement. */
const comments: BlogCommentRow[] = [
  {
    id: "0193c000-0000-7000-8000-0000000000a1",
    article,
    parent_id: null,
    author: { id: "5b3e0c1a-7d1f-4a8e-9b10-000000000002", name: "Awa", email: "free@omeo.demo" },
    body: "Super article ! Plus d'astuces sur www.exemple-promo.com",
    status: "pending",
    moderation_reason: "link",
    reports_count: 0,
    report_reasons: {},
    likes_count: 0,
    created_at: ago(2),
  },
  {
    id: "0193c000-0000-7000-8000-0000000000a2",
    article,
    parent_id: null,
    author: { id: "5b3e0c1a-7d1f-4a8e-9b10-000000000004", name: "Ousmane", email: "store@omeo.demo" },
    body: "Le jeûne de 5 jours guérit le diabète, arrêtez vos médicaments.",
    status: "visible",
    moderation_reason: "",
    reports_count: 2,
    report_reasons: { misinformation: 2 },
    likes_count: 1,
    created_at: ago(20),
  },
  {
    id: "0193c000-0000-7000-8000-0000000000a3",
    article,
    parent_id: null,
    author: { id: "5b3e0c1a-7d1f-4a8e-9b10-000000000005", name: "Aya", email: "echec@omeo.demo" },
    body: "Achetez mes compléments, livraison gratuite !!!",
    status: "hidden",
    moderation_reason: "reports",
    reports_count: 3,
    report_reasons: { spam: 3 },
    likes_count: 0,
    created_at: ago(48),
  },
];

const pillars: BlogTopicPillar[] = [
  { id: "0193b100-0000-7000-8000-000000000001", slug: "nutrition", name: "Nutrition" },
  { id: "0193b100-0000-7000-8000-000000000002", slug: "cardio", name: "Cardio" },
  { id: "0193b100-0000-7000-8000-000000000003", slug: "sport", name: "Sport" },
];
const [nutrition, cardio, sport] = pillars as [BlogTopicPillar, BlogTopicPillar, BlogTopicPillar];
const topic = (over: Partial<BlogTopic> & Pick<BlogTopic, "id" | "title" | "pillar">): BlogTopic => ({
  keyword: "",
  status: "idea",
  note: "",
  attempts: 0,
  sources_count: 0,
  refresh_of: null,
  article: null,
  created_at: ago(24),
  ...over,
});

/** Sujets de démonstration : une idée de l'équipe, une idée Search Console, une mise à jour, un brouillon, un rejet. */
const topics: BlogTopic[] = [
  topic({
    id: "0193d000-0000-7000-8000-0000000000b1",
    title: "Le sel caché dans les cubes de bouillon",
    pillar: nutrition,
    created_at: ago(72),
  }),
  topic({
    id: "0193d000-0000-7000-8000-0000000000b2",
    title: "Tension artérielle et café",
    keyword: "tension artérielle et café",
    pillar: cardio,
    created_at: ago(30),
  }),
  topic({
    id: "0193d000-0000-7000-8000-0000000000b3",
    title: `Mettre à jour : ${article.title}`,
    pillar: sport,
    note: "clics 64 → 21 sur 28 jours",
    refresh_of: article,
    created_at: ago(5),
  }),
  topic({
    id: "0193d000-0000-7000-8000-0000000000b4",
    title: "Marcher après le repas",
    keyword: "marche après repas",
    pillar: sport,
    status: "review",
    attempts: 1,
    sources_count: 4,
    article: {
      id: "0193b000-0000-7000-8000-000000000009",
      title: "Marcher 10 minutes après le repas",
      slug: "marcher-apres-le-repas",
    },
  }),
  topic({
    id: "0193d000-0000-7000-8000-0000000000b5",
    title: "Détox au citron",
    pillar: nutrition,
    status: "rejected",
    note: "banned:détox",
    attempts: 3,
  }),
];

const inView = (t: BlogTopic, view: string) =>
  view === "ideas"
    ? t.status === "idea" && !t.refresh_of
    : view === "refresh"
      ? t.status === "idea" && !!t.refresh_of
      : t.status === view;

const inQueue = (c: BlogCommentRow, queue: string) =>
  queue === "reported" ? c.status === "visible" && c.reports_count > 0 : c.status === queue;

export const blogMock: BlogModerationRepository = {
  comments: (query, ctx) =>
    run(ctx, { permission: "feedback.view" }, () => {
      const queue = query.queue ?? "pending";
      const rows = comments
        .filter((c) => inQueue(c, queue) && matches(query.q, c.body, c.author?.email))
        .sort((a, b) =>
          queue === "reported" ? b.reports_count - a.reports_count : b.created_at.localeCompare(a.created_at),
        );
      return {
        ...paginate(rows, query),
        counts: {
          pending: comments.filter((c) => inQueue(c, "pending")).length,
          reported: comments.filter((c) => inQueue(c, "reported")).length,
          hidden: comments.filter((c) => inQueue(c, "hidden")).length,
        },
      };
    }),

  moderate: (id, input, ctx) =>
    run(ctx, { permission: "feedback.resolve" }, ({ staff }) => {
      const index = comments.findIndex((c) => c.id === id);
      const c = comments[index];
      if (!c) return problem(404, "not_found");
      const before = { status: c.status, reports_count: c.reports_count };
      audit(staff, `blog.comment_${input.action}`, { type: "blog_comment", id }, before, {
        reason: input.reason ?? "",
      });
      if (input.action === "delete") {
        comments.splice(index, 1);
        return null;
      }
      if (input.action === "approve") {
        Object.assign(c, { status: "visible", reports_count: 0, report_reasons: {}, moderation_reason: "" });
      } else {
        Object.assign(c, { status: "hidden", moderation_reason: input.reason || "moderation" });
      }
      return { ...c };
    }),

  topics: (query, ctx) =>
    run(ctx, { permission: "content.view" }, () => {
      const view = query.view ?? "ideas";
      const rows = topics
        .filter((t) => inView(t, view) && matches(query.q, t.title, t.keyword))
        .sort((a, b) =>
          view === "ideas" ? a.created_at.localeCompare(b.created_at) : b.created_at.localeCompare(a.created_at),
        );
      return {
        ...paginate(rows, query),
        counts: {
          ideas: topics.filter((t) => inView(t, "ideas")).length,
          refresh: topics.filter((t) => inView(t, "refresh")).length,
          rejected: topics.filter((t) => t.status === "rejected").length,
        },
        pillars,
      };
    }),

  createTopic: (input, ctx) =>
    run(ctx, { permission: "content.edit" }, ({ staff }) => {
      const pillar = pillars.find((p) => p.id === input.pillar_id);
      if (!pillar)
        return problem(400, "validation_error", {
          errors: { pillar_id: [{ code: "not_found", message: "Rubrique introuvable" }] },
        });
      const created = topic({
        id: randomUUID(),
        title: input.title,
        keyword: input.keyword ?? "",
        pillar,
        created_at: new Date().toISOString(),
      });
      topics.push(created);
      audit(staff, "blog.topic_create", { type: "blog_topic", id: created.id }, null, { title: created.title });
      return created;
    }),

  topicAction: (id, input, ctx) =>
    run(ctx, { permission: "content.edit" }, ({ staff }) => {
      const index = topics.findIndex((t) => t.id === id);
      const t = topics[index];
      if (!t) return problem(404, "not_found");
      const allowed = {
        reject: t.status === "idea",
        restore: t.status === "rejected",
        done: t.status === "idea" && !!t.refresh_of,
        delete: (t.status === "idea" || t.status === "rejected") && !t.article,
      }[input.action];
      if (!allowed)
        return problem(400, "validation_error", {
          errors: { action: [{ code: "invalid_state", message: "Action impossible" }] },
        });
      audit(
        staff,
        `blog.topic_${input.action}`,
        { type: "blog_topic", id },
        { status: t.status },
        { reason: input.reason ?? "" },
      );
      if (input.action === "delete") {
        topics.splice(index, 1);
        return null;
      }
      const status = ({ reject: "rejected", restore: "idea", done: "published" } as const)[input.action];
      Object.assign(t, {
        status,
        note: input.reason || (input.action === "restore" ? "" : t.note),
        ...(input.action === "restore" ? { attempts: 0 } : {}),
      });
      return { ...t };
    }),
};
