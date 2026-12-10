"use client";

import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import { useState } from "react";

import { RefPicker } from "@/components/content/fields";
import { Icon, type IconName } from "@/components/icons/Icon";
import { useAction } from "@/hooks/use-action";

import { resolveFeedback } from "../actions";

type Action = "handled" | "ignore" | "create_dish" | "create_food" | "add_alias" | "report_defect";

const ACTIONS: { action: Action; icon: IconName; content?: boolean }[] = [
  { action: "handled", icon: "check" },
  { action: "add_alias", icon: "tag", content: true },
  { action: "create_dish", icon: "utensils", content: true },
  { action: "create_food", icon: "plus", content: true },
  { action: "report_defect", icon: "flag" },
  { action: "ignore", icon: "x" },
];

/** Suites à donner à un avis. Créer un plat ou un aliment ouvre le brouillon créé par l'API. */
export function ResolvePanel({
  id,
  status,
  dishLabel,
  canSearchDishes,
  canEditContent,
}: {
  id: string;
  status: "new" | "handled" | "ignored";
  dishLabel: string;
  canSearchDishes: boolean;
  canEditContent: boolean;
}) {
  const t = useTranslations("admin.feedback");
  const router = useRouter();
  const { run, busy } = useAction(resolveFeedback);
  const [note, setNote] = useState("");
  const [alias, setAlias] = useState(dishLabel);
  const [dishId, setDishId] = useState<string | undefined>();
  const available = ACTIONS.filter((a) => !a.content || (a.action === "add_alias" ? canSearchDishes : canEditContent));

  async function resolve(action: Action) {
    const result = await run(
      {
        id,
        action,
        ...(note.trim() ? { note: note.trim() } : {}),
        ...(action === "add_alias" ? { dish_id: dishId, alias: alias.trim() } : {}),
      },
      { success: t(`done_${action}`) },
    );
    if (result.ok && "data" in result && result.data.created_content_id) {
      router.push(`/content/${action === "create_food" ? "foods" : "dishes"}/${result.data.created_content_id}`);
    }
  }

  return (
    <section className="card" aria-busy={busy}>
      <div className="ch">
        <h3>{t("resolve")}</h3>
      </div>
      {status !== "new" ? <p className="faint small">{t("already_handled")}</p> : null}
      <div className="stack">
        <div className="f">
          <label htmlFor="feedback-note">{t("note")}</label>
          <textarea
            id="feedback-note"
            rows={3}
            maxLength={1000}
            value={note}
            onChange={(e) => setNote(e.target.value)}
          />
        </div>
        {available.map(({ action, icon }) =>
          action === "add_alias" ? (
            <fieldset key={action} className="f">
              <legend>{t("action_add_alias")}</legend>
              <RefPicker
                type="dishes"
                label={t("alias_dish")}
                value={dishId ?? null}
                onChange={(v) => setDishId(typeof v === "string" ? v : undefined)}
              />
              <label htmlFor="feedback-alias">{t("alias_name")}</label>
              <input id="feedback-alias" maxLength={80} value={alias} onChange={(e) => setAlias(e.target.value)} />
              <button
                type="button"
                className="btn ghost mt1"
                disabled={busy || !dishId || !alias.trim()}
                onClick={() => void resolve(action)}
              >
                <Icon name={icon} />
                {t("action_add_alias")}
              </button>
            </fieldset>
          ) : (
            <button
              key={action}
              type="button"
              className={`btn ${action === "handled" ? "primary" : "ghost"}`}
              disabled={busy}
              onClick={() => void resolve(action)}
            >
              <Icon name={icon} />
              {t(`action_${action}`)}
            </button>
          ),
        )}
      </div>
    </section>
  );
}
