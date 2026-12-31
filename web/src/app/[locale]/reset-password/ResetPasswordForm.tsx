"use client";

import { useActionState, useId } from "react";

import { FormAlert, fieldProps } from "@/components/forms/FormAlert";
import { Icon } from "@/components/icons/Icon";
import { IDLE, type FormState } from "@/lib/form-state";

import { resetPassword } from "./actions";

type Labels = {
  password: string;
  confirm: string;
  rules: string;
  submit: string;
  sending: string;
  invalid: string;
  doneTitle: string;
  doneBody: string;
};

export function ResetPasswordForm({ token, labels }: { token: string; labels: Labels }) {
  const [state, action, pending] = useActionState<FormState, FormData>(resetPassword, IDLE);
  const errorId = useId();
  const rulesId = useId();
  const password = fieldProps(state, "password", errorId);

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

  // Lien invalide ou expiré (1 heure) : nouvelle demande depuis l'app.
  if (state.status === "error" && state.fields.includes("token")) {
    return (
      <p className="note danger" role="alert">
        <Icon name="alert" />
        <span>{labels.invalid}</span>
      </p>
    );
  }

  return (
    <form action={action} className="card stack">
      <FormAlert state={state} id={errorId} />
      <input type="hidden" name="token" value={token} />
      <div className="f">
        <label htmlFor="reset-password">{labels.password}</label>
        <input
          id="reset-password"
          className="input"
          type="password"
          required
          minLength={10}
          maxLength={128}
          autoComplete="new-password"
          {...password}
          aria-describedby={[rulesId, password["aria-describedby"]].filter(Boolean).join(" ")}
        />
        <p id={rulesId} className="small muted">
          {labels.rules}
        </p>
      </div>
      <div className="f">
        <label htmlFor="reset-confirm">{labels.confirm}</label>
        <input
          id="reset-confirm"
          className="input"
          type="password"
          required
          maxLength={128}
          autoComplete="new-password"
          {...fieldProps(state, "confirm", errorId)}
        />
      </div>
      <button type="submit" className="btn primary" disabled={pending}>
        {pending ? labels.sending : labels.submit}
      </button>
    </form>
  );
}
