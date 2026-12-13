import "server-only";

import { audit, matches, paginate, problem, run } from "@/server/mock/runtime";

import type { BlogCommentRow, BlogModerationRepository } from ".";

const now = Date.now();
const ago = (hours: number) => new Date(now - hours * 3_600_000).toISOString();
const article = { id: "0193b000-0000-7000-8000-000000000001", title: "10 000 pas par jour : mythe ou repère utile ?", slug: "10000-pas-par-jour-mythe-ou-repere" };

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
      audit(staff, `blog.comment_${input.action}`, { type: "blog_comment", id }, before, { reason: input.reason ?? "" });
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
};
