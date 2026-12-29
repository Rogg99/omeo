"use client";

import { useTranslations } from "next-intl";
import { useId, useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";

import { createProofUpload, markPaid } from "../actions";
import { formatUsd } from "../parts";

type Row = components["schemas"]["AdminPayrollRow"];

const ACCEPT = ["image/jpeg", "image/png", "image/webp"] as const;
const MAX_BYTES = 5 * 1024 * 1024;
const REFERENCE = /^[A-Za-z0-9._/-]{4,80}$/;

function put(url: string, file: File, headers: Record<string, string>): Promise<boolean> {
  return fetch(url, { method: "PUT", body: file, headers })
    .then((r) => r.ok)
    .catch(() => false);
}

function today(): string {
  const now = new Date();
  return new Date(now.getTime() - now.getTimezoneOffset() * 60_000).toISOString().slice(0, 10);
}

/**
 * Marquage « payé » : référence de la transaction, date et capture du reçu. La preuve part directement
 * vers le stockage privé (URL présignée) ; l'API vérifie son type réel et la ré-encode sans métadonnées.
 * Le montant n'est pas modifiable.
 */
export function MarkPaidDialog({ row }: { row: Row }) {
  const t = useTranslations("admin.annotation");
  const ids = useId();
  const ticket = useAction(createProofUpload);
  const mark = useAction(markPaid);
  const [reference, setReference] = useState("");
  const [paidOn, setPaidOn] = useState(today);
  const [file, setFile] = useState<File | null>(null);
  const [fileError, setFileError] = useState<string | null>(null);

  const referenceOk = REFERENCE.test(reference.trim());
  const ready = referenceOk && paidOn !== "" && paidOn <= today() && file !== null && fileError === null;

  function pick(next: File | null) {
    setFile(next);
    if (!next) return setFileError(null);
    if (!(ACCEPT as readonly string[]).includes(next.type)) return setFileError(t("proof_type"));
    setFileError(next.size > MAX_BYTES ? t("proof_size") : null);
  }

  async function confirm(): Promise<boolean> {
    if (!file || !ready) return false;
    const upload = await ticket.run({ content_type: file.type, size: file.size });
    if (!upload.ok || !("data" in upload)) return false;
    if (!(await put(upload.data.upload_url, file, upload.data.headers))) {
      setFileError(t("proof_upload_failed"));
      return false;
    }
    const result = await mark.run(
      { id: row.id, reference: reference.trim(), paid_on: paidOn, upload_id: upload.data.id },
      { success: t("marked_paid") },
    );
    if (result.ok) {
      setReference("");
      setFile(null);
    }
    return result.ok;
  }

  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn sm">
          <Icon name="check" />
          {t("mark_paid")}
        </button>
      }
      title={t("mark_paid")}
      description={t("mark_paid_body", { name: row.annotator.name, amount: formatUsd(row.total_cents) })}
      confirmLabel={t("mark_paid")}
      canConfirm={ready}
      onConfirm={confirm}
    >
      <div className="f">
        <label htmlFor={`${ids}-ref`}>{t("reference")}</label>
        <input
          id={`${ids}-ref`}
          value={reference}
          maxLength={80}
          autoComplete="off"
          onChange={(e) => setReference(e.target.value)}
          aria-invalid={reference !== "" && !referenceOk}
          aria-describedby={`${ids}-ref-hint`}
        />
        <div id={`${ids}-ref-hint`} className="faint small">
          {t("reference_hint")}
        </div>
      </div>
      <div className="f">
        <label htmlFor={`${ids}-date`}>{t("paid_on")}</label>
        <input
          id={`${ids}-date`}
          type="date"
          max={today()}
          value={paidOn}
          onChange={(e) => setPaidOn(e.target.value)}
        />
      </div>
      <div className="f">
        <label htmlFor={`${ids}-proof`}>{t("proof")}</label>
        <input
          id={`${ids}-proof`}
          type="file"
          accept={ACCEPT.join(",")}
          onChange={(e) => pick(e.target.files?.[0] ?? null)}
          aria-invalid={fileError !== null}
          aria-describedby={`${ids}-proof-hint`}
        />
        <div
          id={`${ids}-proof-hint`}
          className={fileError ? "small down" : "faint small"}
          role={fileError ? "alert" : undefined}
        >
          {fileError ?? t("proof_hint")}
        </div>
      </div>
    </ConfirmDialog>
  );
}
