"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";

import { Tag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { formatRelative } from "@/lib/format";

import { decideBetaTester, sendBetaRelease } from "./actions";

type Row = components["schemas"]["BetaTester"];
type Status = components["schemas"]["BetaStatus"];

const TONE = { pending: "", confirmed: "blue", approved: "green", rejected: "orange", unsubscribed: "" } as const;

export function BetaTable({
  rows,
  status,
  statuses,
  canManage,
}: {
  rows: Row[];
  status: Status;
  statuses: readonly Status[];
  canManage: boolean;
}) {
  const t = useTranslations("admin.beta");
  const decide = useAction(decideBetaTester);
  const release = useAction(sendBetaRelease);

  return (
    <section className="card">
      <div className="ch">
        <nav className="r" aria-label={t("filter")}>
          {statuses.map((s) => (
            <Link
              key={s}
              className={`btn sm ${s === status ? "primary" : "ghost"}`}
              href={`/beta?status=${s}`}
              aria-current={s === status ? "page" : undefined}
            >
              {t(`status_${s}`)}
            </Link>
          ))}
        </nav>
        {canManage ? (
          <button
            type="button"
            className="btn primary"
            disabled={release.busy}
            onClick={() => void release.run({}, { success: t("release_done") })}
          >
            {t("release")}
          </button>
        ) : null}
      </div>
      <p className="faint small">{t("hint")}</p>
      <div className="tbl-scroll">
        <table>
          <caption className="sr-only">{t("title")}</caption>
          <thead>
            <tr>
              <th>{t("col_email")}</th>
              <th>{t("col_platform")}</th>
              <th>{t("col_status")}</th>
              <th>{t("col_version")}</th>
              <th>{t("col_created")}</th>
              {canManage ? (
                <th>
                  <span className="sr-only">{t("actions")}</span>
                </th>
              ) : null}
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={6} className="faint">
                  {t("empty")}
                </td>
              </tr>
            ) : null}
            {rows.map((r) => (
              <tr key={r.id}>
                <td>
                  <b>{r.email}</b>
                  <div className="faint small">{[r.name, r.country, r.locale].filter(Boolean).join(" · ")}</div>
                </td>
                <td>{r.platform === "ios" ? "iPhone" : "Android"}</td>
                <td>
                  <Tag tone={TONE[r.status] || undefined}>{t(`status_${r.status}`)}</Tag>
                </td>
                <td className="small">{r.last_version_sent ?? "—"}</td>
                <td className="small">{formatRelative(r.created_at)}</td>
                {canManage ? (
                  <td>
                    <span className="r">
                      {r.status === "confirmed" || r.status === "rejected" ? (
                        <button
                          type="button"
                          className="btn sm primary"
                          disabled={decide.busy}
                          onClick={() => void decide.run({ id: r.id, decision: "approve" }, { success: t("approved") })}
                        >
                          {t("approve")}
                        </button>
                      ) : null}
                      {r.status === "confirmed" || r.status === "approved" ? (
                        <button
                          type="button"
                          className="btn sm ghost"
                          disabled={decide.busy}
                          onClick={() => void decide.run({ id: r.id, decision: "reject" }, { success: t("rejected") })}
                        >
                          {t("reject")}
                        </button>
                      ) : null}
                    </span>
                  </td>
                ) : null}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}
