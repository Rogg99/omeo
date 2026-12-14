import "server-only";

import { audit, matches, paginate, problem, run } from "@/server/mock/runtime";
import { store } from "@/server/mock/state";

import type { BetaRepository } from ".";

export const betaMock: BetaRepository = {
  list: (query, ctx) =>
    run(ctx, { permission: "beta.view" }, () =>
      paginate(
        store()
          .betaTesters.filter((b) => !query.status || b.status === query.status)
          .filter((b) => !query.platform || b.platform === query.platform)
          .filter((b) => matches(query.q, b.email, b.name))
          .sort((a, b) => b.created_at.localeCompare(a.created_at)),
        query,
      ),
    ),

  decide: (id, decision, ctx) =>
    run(ctx, { permission: "beta.manage" }, ({ staff }) => {
      const tester = store().betaTesters.find((b) => b.id === id);
      if (!tester) return problem(404, "not_found");
      if (tester.status === "pending" || tester.status === "unsubscribed") return problem(409, "beta_not_confirmed");
      const version = String(store().settings.beta?.latest_version ?? "");
      const before = { status: tester.status };
      tester.status = decision === "approve" ? "approved" : "rejected";
      tester.decided_at = new Date().toISOString();
      if (decision === "approve") {
        tester.last_version_sent = version || null;
        tester.last_sent_at = tester.decided_at;
      }
      audit(staff, `beta.${decision}`, { type: "beta_tester", id }, before, { status: tester.status });
      return tester;
    }),

  release: (ctx) =>
    run(ctx, { permission: "beta.manage" }, ({ staff }) => {
      const version = String(store().settings.beta?.latest_version ?? "");
      if (!version) return problem(409, "beta_version_missing");
      let sent = 0;
      for (const tester of store().betaTesters) {
        if (tester.status !== "approved" || tester.last_version_sent === version) continue;
        tester.last_version_sent = version;
        tester.last_sent_at = new Date().toISOString();
        sent += 1;
      }
      audit(staff, "beta.release", { type: "beta", id: version }, null, { version, sent });
      return { sent };
    }),
};
