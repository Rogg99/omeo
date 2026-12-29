import "server-only";

import { api, authed, call, callEmpty, paged } from "../http";
import type { MarketingRepository } from ".";

export const marketingApi: MarketingRepository = {
  overview: (ctx) => call(() => api.GET("/admin/marketing/overview", authed(ctx))),
  decisions: (query, ctx) => paged(() => api.GET("/admin/marketing/decisions", { params: { query }, ...authed(ctx) })),
  resolveDecision: (id, decision, ctx) =>
    call(() =>
      api.POST("/admin/marketing/decisions/{id}", { params: { path: { id } }, body: { decision }, ...authed(ctx) }),
    ),
  moments: (year, ctx) =>
    call(() => api.GET("/admin/marketing/moments", { params: { query: { year } }, ...authed(ctx) })),
  seedMoments: (year, ctx) => call(() => api.POST("/admin/marketing/moments/seed", { body: { year }, ...authed(ctx) })),
  updateMoment: (id, patch, ctx) =>
    call(() => api.PATCH("/admin/marketing/moments/{id}", { params: { path: { id } }, body: patch, ...authed(ctx) })),
  freezes: (ctx) => call(() => api.GET("/admin/marketing/freezes", authed(ctx))),
  freeze: (input, ctx) => callEmpty(() => api.POST("/admin/marketing/freezes", { body: input, ...authed(ctx) })),
  liftFreeze: (country, ctx) =>
    callEmpty(() =>
      api.DELETE("/admin/marketing/freezes/{country}", { params: { path: { country } }, ...authed(ctx) }),
    ),
  assets: (query, ctx) => paged(() => api.GET("/admin/marketing/assets", { params: { query }, ...authed(ctx) })),
  publications: (query, ctx) =>
    paged(() => api.GET("/admin/marketing/publications", { params: { query }, ...authed(ctx) })),
  partners: (query, ctx) => paged(() => api.GET("/admin/marketing/partners", { params: { query }, ...authed(ctx) })),
  createPartner: (input, ctx) => call(() => api.POST("/admin/marketing/partners", { body: input, ...authed(ctx) })),
  updatePartner: (id, patch, ctx) =>
    call(() => api.PATCH("/admin/marketing/partners/{id}", { params: { path: { id } }, body: patch, ...authed(ctx) })),
  publicationAction: (id, input, ctx) =>
    call(() =>
      api.POST("/admin/marketing/publications/{id}", { params: { path: { id } }, body: input, ...authed(ctx) }),
    ),
  ads: (query, ctx) => paged(() => api.GET("/admin/marketing/ads", { params: { query }, ...authed(ctx) })),
  adAction: (id, action, ctx) =>
    call(() => api.POST("/admin/marketing/ads/{id}", { params: { path: { id } }, body: { action }, ...authed(ctx) })),
  retention: (query, ctx) => paged(() => api.GET("/admin/marketing/retention", { params: { query }, ...authed(ctx) })),
  listening: (ctx) => call(() => api.GET("/admin/marketing/listening", authed(ctx))),
};
