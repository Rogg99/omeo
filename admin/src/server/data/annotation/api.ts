import "server-only";

import { api, authed, call, paged } from "../http";
import type { AnnotationRepository } from ".";

export const annotationApi: AnnotationRepository = {
  list: (query, ctx) => paged(() => api.GET("/admin/annotation/annotators", { params: { query }, ...authed(ctx) })),
  get: (id, ctx) =>
    call(() => api.GET("/admin/annotation/annotators/{id}", { params: { path: { id } }, ...authed(ctx) })),
  setStatus: (id, body, ctx) =>
    call(() =>
      api.POST("/admin/annotation/annotators/{id}/status", { params: { path: { id } }, body, ...authed(ctx) }),
    ),
  adjust: (id, body, ctx) =>
    call(() =>
      api.POST("/admin/annotation/annotators/{id}/adjustments", { params: { path: { id } }, body, ...authed(ctx) }),
    ),
  payroll: async (query, ctx) => {
    const result = await call(() => api.GET("/admin/annotation/payroll", { params: { query }, ...authed(ctx) }));
    if (!result.ok) return result;
    const { results, count, page, page_size, summary } = result.data;
    return { ok: true, data: { results: results ?? [], count, page, page_size, summary } };
  },
  createProofUpload: (body, ctx) =>
    call(() => api.POST("/admin/annotation/payroll/proof-uploads", { body, ...authed(ctx) })),
  markPaid: (id, body, ctx) =>
    call(() =>
      api.POST("/admin/annotation/payroll/{id}/mark-paid", { params: { path: { id } }, body, ...authed(ctx) }),
    ),
  cancelPaid: (id, reason, ctx) =>
    call(() =>
      api.POST("/admin/annotation/payroll/{id}/cancel-paid", {
        params: { path: { id } },
        body: { reason },
        ...authed(ctx),
      }),
    ),
  proof: (id, ctx) =>
    call(() => api.GET("/admin/annotation/payroll/{id}/proof", { params: { path: { id } }, ...authed(ctx) })),
  resendReport: (week, ctx) =>
    call(() => api.POST("/admin/annotation/payroll/report", { body: { week }, ...authed(ctx) })),
};
