import type { AnnotatorDetail, PayrollRow } from "@/server/data/annotation";

/** Annotateurs et relevés simulés (F16) : numéros toujours masqués, comme l'API. */
const PEOPLE = [
  ["Awa N.", "awa.ngono@example.cm", "CM", "good", 92, 3, 412],
  ["Paul E.", "paul.etoa@example.cm", "CM", "watch", 74, -9, 260],
  ["Fatou D.", "fatou.diop@example.sn", "SN", "good", 88, 1, 198],
  ["Koffi A.", "koffi.ama@example.ci", "CI", "retrain", 61, -16, 75],
  ["Mariam T.", "mariam.toure@example.sn", "SN", "suspended", 48, -22, 120],
  ["Jean B.", "jean.bella@example.cm", "CM", "calibrating", null, null, 12],
] as const;

const DAY = 86_400_000;
const MONDAY = "2026-12-21";
const iso = (offsetDays: number) => new Date(Date.parse("2026-12-28T09:00:00Z") - offsetDays * DAY).toISOString();

function uuid(prefix: string, i: number): string {
  return `${prefix}-0000-4000-8000-${String(i + 1).padStart(12, "0")}`;
}

export const ANNOTATORS: AnnotatorDetail[] = PEOPLE.map(([name, email, country, tier, score, trend, judged], i) => {
  const weekCorrect = tier === "suspended" ? 0 : Math.round(judged / 4);
  const suspended = tier === "suspended";
  return {
    id: uuid("a0a0a0a0", i),
    name,
    email,
    country,
    status: suspended ? "suspended" : "active",
    tier,
    score_percent: score,
    trend_points: trend,
    judged_count: judged,
    week_reviews: weekCorrect + 8,
    week_correct: weekCorrect,
    week_earned_cents: weekCorrect * 2,
    is_validator: i === 0,
    suspended_reason: suspended ? "anomaly" : null,
    since: iso(60 - i * 5),
    history: Array.from({ length: 14 }, (_, d) => ({
      day: iso(13 - d).slice(0, 10),
      score_percent:
        score === null ? null : Math.max(0, Math.min(100, score - Math.round(((trend ?? 0) * (13 - d)) / 13))),
      tier,
    })),
    breakdown: { correct: Math.round(judged * 0.8), wrong: Math.round(judged * 0.15), skip: Math.round(judged * 0.05) },
    control_rate_percent: score,
    weak_dishes: [
      { label: "Eru", mistakes: 4 },
      { label: "Okok", mistakes: 2 },
    ],
    median_review_ms: 4200 + i * 600,
    warnings: suspended ? [{ kind: "too_fast", params: {}, read: true, created_at: iso(3) }] : [],
    events: [{ action: "annotation.tier", after: { tier }, reason: "", created_at: iso(7) }],
    statements: [],
    adjustments: [],
    payout: {
      operator: country === "CM" ? "mtn_momo" : "orange_money",
      phone_masked: `+${country === "CM" ? "237" : country === "SN" ? "221" : "225"} •••• ••${String(10 + i * 7).slice(-2)}`,
      verified: true,
      changed_at: iso(40),
    },
  };
});

export const PAYROLL: PayrollRow[] = ANNOTATORS.map((a, i) => {
  const earned = a.week_correct * 2;
  const status =
    a.status === "suspended" ? "frozen" : earned === 0 ? "empty" : earned < 100 ? "below_minimum" : "to_pay";
  return {
    id: uuid("b0b0b0b0", i),
    week_start: MONDAY,
    week_end: "2026-12-27",
    correct_count: a.week_correct,
    earned_cents: earned,
    carried_in_cents: 0,
    adjustment_cents: 0,
    total_cents: earned,
    status: i === 2 ? "paid" : status,
    over_cap: false,
    payout_changed: i === 1,
    payment:
      i === 2
        ? { reference: "MP261222.1530.A1", paid_on: "2026-12-28", recorded_at: iso(0), recorded_by: "Nadia" }
        : null,
    cancelled_payments: 0,
    annotator: { id: a.id, name: a.name, country: a.country },
    payout: a.payout,
  } as PayrollRow;
});
