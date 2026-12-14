import "server-only";

import { audit, problem, run } from "@/server/mock/runtime";
import { store } from "@/server/mock/state";

import type { Integration, IntegrationsRepository } from ".";

const mask = (value: string | null | undefined) => ({
  set: Boolean(value),
  last4: value && value.length >= 8 ? value.slice(-4) : null,
});

export const integrationsMock: IntegrationsRepository = {
  list: (ctx) => run(ctx, { permission: "settings.view" }, () => store().integrations),

  update: (kind, code, input, ctx) =>
    run(ctx, { permission: "settings.edit", stepUp: true }, ({ staff }) => {
      const row = store().integrations.find((i) => i.kind === kind && i.code === code);
      if (!row) return problem(404, "not_found");
      if (!input.reason || input.reason.trim().length < 3) {
        return problem(400, "validation_error", {
          errors: { reason: [{ code: "required", message: "Motif obligatoire" }] },
        });
      }
      const before = structuredClone(row);
      const next: Integration = structuredClone(row);
      for (const [name, value] of Object.entries(input.config ?? {})) next.config[name] = value || null;
      for (const [name, value] of Object.entries(input.secrets ?? {})) next.secrets[name] = mask(value);
      if (input.priority !== undefined) next.priority = input.priority;
      if (input.enabled !== undefined) next.enabled = input.enabled;
      const missing = [
        ...(next.required.secrets ?? []).filter((n) => !next.secrets[n]?.set),
        ...(next.required.config ?? []).filter((n) => !next.config[n]),
      ];
      next.configured = missing.length === 0;
      if (next.enabled && missing.length) {
        return problem(400, "validation_error", {
          errors: Object.fromEntries(
            missing.map((n) => [n, [{ code: "required", message: "Obligatoire pour activer" }]]),
          ),
        });
      }
      Object.assign(row, next, { updated_at: new Date().toISOString() });
      if (row.enabled && row.kind === "payment") {
        for (const other of store().integrations) if (other !== row && other.kind === "payment") other.enabled = false;
      }
      audit(staff, "integration.update", { type: "integration", id: `${kind}:${code}` }, before, row);
      return row;
    }),
};
