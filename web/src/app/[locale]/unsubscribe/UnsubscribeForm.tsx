"use client";

import { useActionState, useId } from "react";

import { FormAlert } from "@/components/forms/FormAlert";
import { Icon } from "@/components/icons/Icon";
import { IDLE, type FormState } from "@/lib/form-state";

import { unsubscribe } from "./actions";

type Labels = { submit: string; sending: string; invalid: string; doneTitle: string; doneBody: string };

export function UnsubscribeForm({ token, labels }: { token: string; labels: Labels }) {
  const [state, action, pending] = useActionState<FormState, FormData>(unsubscribe, IDLE);
  const errorId = useId();

  if (state.status === "success") {
    return (
      <div className="note ok" role="status">
        <Icon name="check" />
        <div>
          <b>{labels.doneTitle}</b>
          <p>{labels.doneBody}</p>
        </div>
      </div>
    );
  }

  // Lien altéré : la désinscription reste possible depuis l'app (Profil > Confidentialité).
  if (state.status === "error" && state.fields.includes("token")) {
    return (
      <p className="note danger" role="alert">
        <Icon name="alert" />
        <span>{labels.invalid}</span>
      </p>
    );
  }

  return (
    <form action={action} className="stack">
      <FormAlert state={state} id={errorId} />
      <input type="hidden" name="token" value={token} />
      <button type="submit" className="btn primary" disabled={pending}>
        {pending ? labels.sending : labels.submit}
      </button>
    </form>
  );
}
