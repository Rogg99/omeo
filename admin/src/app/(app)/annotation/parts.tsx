"use client";

import { useTranslations } from "next-intl";

import { Tag } from "@/components/ui/Tags";
import type { components } from "@/lib/api/schema";

type S = components["schemas"];

const TIER_TONE = {
  calibrating: "blue",
  good: "green",
  watch: "amber",
  retrain: "orange",
  suspended: "red",
} as const satisfies Record<S["AnnotatorTier"], string>;

const STATUS_TONE = {
  to_pay: "orange",
  paid: "green",
  below_minimum: "",
  frozen: "red",
  empty: "",
} as const satisfies Record<S["PayrollStatementStatus"], string>;

/** Montants en cents USD, affichés en dollars (la paie est en USD, F15). */
export function formatUsd(cents: number): string {
  return new Intl.NumberFormat("fr-FR", { style: "currency", currency: "USD" }).format(cents / 100);
}

export function TierBadge({ tier }: { tier: S["AnnotatorTier"] }) {
  const t = useTranslations("admin.annotation");
  return <Tag tone={TIER_TONE[tier]}>{t(`tier_${tier}`)}</Tag>;
}

export function PayrollStatusTag({ status }: { status: S["PayrollStatementStatus"] }) {
  const t = useTranslations("admin.annotation");
  return <Tag tone={STATUS_TONE[status]}>{t(`pay_${status}`)}</Tag>;
}

/** Écart de score sur 7 jours, en points ; le signe porte l'information, pas seulement la couleur. */
export function Trend({ points }: { points: number | null }) {
  const t = useTranslations("admin.annotation");
  if (points === null || points === 0) return null;
  return (
    <span className={`d small ${points < 0 ? "down" : "up"}`} aria-label={t("trend_label", { points })}>
      {points > 0 ? `+${points}` : points}
    </span>
  );
}
