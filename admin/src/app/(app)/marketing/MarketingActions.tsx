"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { useAction } from "@/hooks/use-action";

import { freezeCountry, liftFreeze, resolveDecision, updateMoment } from "./actions";

export function DecisionButtons({ id }: { id: string }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(resolveDecision);
  return (
    <div className="r">
      <button
        type="button"
        className="btn"
        disabled={action.busy}
        onClick={() => action.run({ id, decision: "approve" }, { success: t("done") })}
      >
        {t("approve")}
      </button>
      <button
        type="button"
        className="btn ghost"
        disabled={action.busy}
        onClick={() => action.run({ id, decision: "refuse" }, { success: t("done") })}
      >
        {t("refuse")}
      </button>
    </div>
  );
}

export function MomentToggle({ id, suspended }: { id: string; suspended: boolean }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(updateMoment);
  return (
    <button
      type="button"
      className="btn ghost"
      disabled={action.busy}
      onClick={() => action.run({ id, status: suspended ? "planned" : "suspended" }, { success: t("done") })}
    >
      {suspended ? t("resume") : t("suspend")}
    </button>
  );
}

export function LiftFreezeButton({ country }: { country: string }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(liftFreeze);
  return (
    <button
      type="button"
      className="btn ghost"
      disabled={action.busy}
      onClick={() => action.run({ country }, { success: t("done") })}
    >
      {t("lift")}
    </button>
  );
}

/** Gel d'un pays : confirmé avec motif, car il coupe toutes les communications marketing du pays. */
export function FreezeForm() {
  const t = useTranslations("admin.marketing");
  const action = useAction(freezeCountry);
  const [country, setCountry] = useState("");
  const valid = /^[A-Za-z]{2}$/.test(country);
  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn ghost">
          {t("freeze")}
        </button>
      }
      title={t("freeze")}
      description={t("freeze_body")}
      confirmLabel={t("freeze")}
      requireReason
      canConfirm={valid}
      onConfirm={async (reason) => (await action.run({ country, reason }, { success: t("done") })).ok}
    >
      <div className="f">
        <label htmlFor="freeze-country">{t("country")}</label>
        <input
          id="freeze-country"
          maxLength={2}
          placeholder="CM"
          value={country}
          onChange={(e) => setCountry(e.target.value.toUpperCase())}
        />
      </div>
    </ConfirmDialog>
  );
}
