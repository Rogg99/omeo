"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { Icon, type IconName } from "@/components/icons/Icon";
import { useCan } from "@/components/providers/StaffProvider";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { useAction } from "@/hooks/use-action";

import { addAdjustment, setAnnotatorStatus } from "../actions";

type Annotator = { id: string; name: string; status: "active" | "suspended"; isValidator: boolean };
type StatusAction = "retrain" | "suspend" | "reactivate" | "grant_validator" | "revoke_validator";

const SPECS: { action: StatusAction; icon: IconName; danger?: boolean; visible: (a: Annotator) => boolean }[] = [
  { action: "retrain", icon: "refresh", visible: (a) => a.status === "active" },
  { action: "grant_validator", icon: "award", visible: (a) => a.status === "active" && !a.isValidator },
  { action: "revoke_validator", icon: "minus", visible: (a) => a.isValidator },
  { action: "reactivate", icon: "check", visible: (a) => a.status === "suspended" },
  { action: "suspend", icon: "ban", danger: true, visible: (a) => a.status === "active" },
];

/** Actions d'équipe sur un annotateur : motif obligatoire, journalisé ; régularisation pour la finance. */
export function AnnotatorActions({ annotator }: { annotator: Annotator }) {
  const t = useTranslations("admin.annotation");
  const can = useCan();
  const status = useAction(setAnnotatorStatus);
  const adjust = useAction(addAdjustment);
  const [dollars, setDollars] = useState("");
  const cents = Math.round(Number(dollars.replace(",", ".")) * 100);
  const centsOk = Number.isFinite(cents) && cents !== 0 && Math.abs(cents) <= 5000;

  return (
    <div className="r">
      {can("annotation.payroll_manage") ? (
        <ConfirmDialog
          trigger={
            <button type="button" className="btn ghost">
              <Icon name="dollar" />
              {t("adjust")}
            </button>
          }
          title={t("adjust")}
          description={t("adjust_body", { name: annotator.name })}
          confirmLabel={t("adjust")}
          requireReason
          canConfirm={centsOk}
          onConfirm={async (reason) =>
            (await adjust.run({ id: annotator.id, cents, reason }, { success: t("action_done") })).ok
          }
        >
          <div className="f">
            <label htmlFor="adjust-usd">{t("adjust_amount")}</label>
            <input
              id="adjust-usd"
              inputMode="decimal"
              placeholder="-0,40"
              value={dollars}
              onChange={(e) => setDollars(e.target.value)}
              aria-invalid={dollars !== "" && !centsOk}
            />
          </div>
        </ConfirmDialog>
      ) : null}
      {can("annotation.manage")
        ? SPECS.filter((s) => s.visible(annotator)).map((spec) => (
            <ConfirmDialog
              key={spec.action}
              trigger={
                <button type="button" className={spec.danger ? "btn danger" : "btn ghost"}>
                  <Icon name={spec.icon} />
                  {t(`action_${spec.action}`)}
                </button>
              }
              title={t(`action_${spec.action}`)}
              description={t(`action_${spec.action}_body`, { name: annotator.name })}
              confirmLabel={t(`action_${spec.action}`)}
              danger={spec.danger}
              requireReason
              onConfirm={async (reason) =>
                (await status.run({ id: annotator.id, action: spec.action, reason }, { success: t("action_done") })).ok
              }
            />
          ))
        : null}
    </div>
  );
}
