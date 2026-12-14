"use client";

import { useActionState, useId } from "react";

import { FormAlert, fieldProps } from "@/components/forms/FormAlert";
import { Turnstile } from "@/components/forms/Turnstile";
import { Icon } from "@/components/icons/Icon";
import { IDLE, type FormState } from "@/lib/form-state";

import { confirmBeta, signupBeta, unsubscribeBeta } from "./actions";

type SignupLabels = {
  title: string;
  email: string;
  name: string;
  platform: string;
  android: string;
  ios: string;
  consent: string;
  submit: string;
  sending: string;
  sentTitle: string;
  sentBody: string;
};

export function BetaSignupForm({
  labels,
  captcha,
}: {
  labels: SignupLabels;
  captcha?: { siteKey: string; locale: string };
}) {
  const [state, action, pending] = useActionState<
    FormState<{ email: string }>,
    FormData
  >(signupBeta, IDLE);
  const errorId = useId();

  if (state.status === "success") {
    return (
      <div className="card" role="status">
        <span className="ib">
          <Icon name="mail" />
        </span>
        <h2 className="h3 mt16">{labels.sentTitle}</h2>
        <p className="muted mt8">
          {labels.sentBody.replace("{email}", state.data.email)}
        </p>
      </div>
    );
  }

  return (
    <form action={action} className="card stack">
      <h2 className="h3">{labels.title}</h2>
      <FormAlert state={state} id={errorId} />
      <div className="f">
        <label htmlFor="beta-email">{labels.email}</label>
        <input
          id="beta-email"
          className="input"
          type="email"
          required
          maxLength={254}
          autoComplete="email"
          inputMode="email"
          {...fieldProps(state, "email", errorId)}
        />
      </div>
      <div className="f">
        <label htmlFor="beta-name">{labels.name}</label>
        <input
          id="beta-name"
          className="input"
          type="text"
          maxLength={80}
          autoComplete="given-name"
          {...fieldProps(state, "name", errorId)}
        />
      </div>
      <fieldset className="f">
        <legend>{labels.platform}</legend>
        <div className="row wrapf" style={{ gap: "var(--space-4)" }}>
          <label className="row">
            <input
              type="radio"
              name="platform"
              value="android"
              required
              defaultChecked
            />
            {labels.android}
          </label>
          <label className="row">
            <input type="radio" name="platform" value="ios" required />
            {labels.ios}
          </label>
        </div>
      </fieldset>
      <label className="row small">
        <input
          type="checkbox"
          required
          {...fieldProps(state, "consent", errorId)}
        />
        <span>{labels.consent}</span>
      </label>
      {captcha ? (
        <Turnstile
          reset={state}
          siteKey={captcha.siteKey}
          locale={captcha.locale}
          action="beta_signup"
        />
      ) : null}
      <button type="submit" className="btn green" disabled={pending}>
        {pending ? labels.sending : labels.submit}
      </button>
    </form>
  );
}

type TokenLabels = {
  submit: string;
  sending: string;
  invalid: string;
  doneTitle: string;
  doneBody: string;
};

/** Bouton de confirmation ou de désinscription (jamais au simple chargement : les antispams ouvrent les liens). */
export function BetaTokenForm({
  token,
  labels,
  kind,
}: {
  token: string;
  labels: TokenLabels;
  kind: "confirm" | "unsubscribe";
}) {
  const [state, action, pending] = useActionState<FormState, FormData>(
    kind === "confirm" ? confirmBeta : unsubscribeBeta,
    IDLE,
  );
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
      <button
        type="submit"
        className={`btn ${kind === "confirm" ? "green" : "ghost"}`}
        disabled={pending}
      >
        {pending ? labels.sending : labels.submit}
      </button>
    </form>
  );
}
