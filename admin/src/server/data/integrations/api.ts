import "server-only";

import { api, authed, call } from "../http";
import type { IntegrationsRepository } from ".";

export const integrationsApi: IntegrationsRepository = {
  list: (ctx) => call(() => api.GET("/admin/integrations", authed(ctx))),
  update: (kind, code, body, ctx) =>
    call(() =>
      api.PATCH("/admin/integrations/{kind}/{code}", { params: { path: { kind, code } }, body, ...authed(ctx) }),
    ),
};
