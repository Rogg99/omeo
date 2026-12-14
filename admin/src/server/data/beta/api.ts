import "server-only";

import { api, authed, call, paged } from "../http";
import type { BetaRepository } from ".";

export const betaApi: BetaRepository = {
  list: (query, ctx) => paged(() => api.GET("/admin/beta-testers", { params: { query }, ...authed(ctx) })),
  decide: (id, decision, ctx) =>
    call(() =>
      api.POST("/admin/beta-testers/{id}/decision", { params: { path: { id } }, body: { decision }, ...authed(ctx) }),
    ),
  release: (ctx) => call(() => api.POST("/admin/beta/release", authed(ctx))),
};
