import "server-only";

import { api, authed, call } from "../http";
import type { BlogCommentRow, BlogModerationRepository, BlogTopic } from ".";

export const blogApi: BlogModerationRepository = {
  comments: async (query, ctx) => {
    const r = await call(() => api.GET("/admin/blog/comments", { params: { query }, ...authed(ctx) }));
    if (!r.ok) return r;
    const { results, count, page, page_size, counts } = r.data;
    return { ok: true, data: { results: results ?? [], count, page, page_size, counts } };
  },
  moderate: async (id, body, ctx) => {
    const r = await call(() =>
      api.POST("/admin/blog/comments/{id}/moderate", { params: { path: { id } }, body, ...authed(ctx) }),
    );
    return r.ok ? { ok: true, data: (r.data as BlogCommentRow | undefined) ?? null } : r;
  },
  topics: async (query, ctx) => {
    const r = await call(() => api.GET("/admin/blog/topics", { params: { query }, ...authed(ctx) }));
    if (!r.ok) return r;
    const { results, count, page, page_size, counts, pillars } = r.data;
    return { ok: true, data: { results: results ?? [], count, page, page_size, counts, pillars } };
  },
  createTopic: (body, ctx) => call(() => api.POST("/admin/blog/topics", { body, ...authed(ctx) })),
  topicAction: async (id, body, ctx) => {
    const r = await call(() =>
      api.POST("/admin/blog/topics/{id}/action", { params: { path: { id } }, body, ...authed(ctx) }),
    );
    return r.ok ? { ok: true, data: (r.data as BlogTopic | undefined) ?? null } : r;
  },
};
