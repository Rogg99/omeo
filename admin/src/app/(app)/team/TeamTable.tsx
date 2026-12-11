"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { Tag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { STAFF_ROLES } from "@/lib/domain";
import { formatRelative, initials } from "@/lib/format";

import { inviteStaff, updateStaff } from "./actions";

type Member = components["schemas"]["StaffMember"];
type Role = components["schemas"]["StaffRole"];

function RolePicker({
  value,
  onChange,
  idPrefix,
}: {
  value: Role[];
  onChange: (roles: Role[]) => void;
  idPrefix: string;
}) {
  const t = useTranslations("admin");
  return (
    <fieldset className="f">
      <legend>{t("team.roles")}</legend>
      {STAFF_ROLES.map((r) => (
        <label key={r} className="row small" htmlFor={`${idPrefix}-${r}`}>
          <input
            id={`${idPrefix}-${r}`}
            type="checkbox"
            checked={value.includes(r)}
            onChange={(e) => onChange(e.target.checked ? [...value, r] : value.filter((x) => x !== r))}
          />
          {t(`role.${r}`)}
        </label>
      ))}
    </fieldset>
  );
}

export function InviteDialog() {
  const t = useTranslations("admin.team");
  const { run } = useAction(inviteStaff);
  const [email, setEmail] = useState("");
  const [roles, setRoles] = useState<Role[]>([]);
  const valid = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim()) && roles.length > 0;
  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn primary">
          <Icon name="plus" />
          {t("invite")}
        </button>
      }
      title={t("invite")}
      description={t("invite_body")}
      confirmLabel={t("invite_send")}
      canConfirm={valid}
      onConfirm={async () => {
        const r = await run({ email: email.trim(), roles }, { success: t("invited") });
        if (r.ok) {
          setEmail("");
          setRoles([]);
        }
        return r.ok;
      }}
    >
      <div className="f">
        <label htmlFor="invite-email">{t("email")}</label>
        <input
          id="invite-email"
          type="email"
          autoComplete="off"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
      </div>
      <RolePicker value={roles} onChange={setRoles} idPrefix="invite" />
    </ConfirmDialog>
  );
}

function MemberActions({ member, isMe }: { member: Member; isMe: boolean }) {
  const t = useTranslations("admin.team");
  const { run } = useAction(updateStaff);
  const [roles, setRoles] = useState<Role[]>(member.roles);
  const name = member.name ?? member.email;
  return (
    <span className="r">
      <ConfirmDialog
        trigger={
          <button type="button" className="btn sm ghost">
            <Icon name="shield" />
            {t("edit_roles")}
          </button>
        }
        title={t("edit_roles_title", { name })}
        confirmLabel={t("save")}
        canConfirm={roles.length > 0}
        onConfirm={async () => (await run({ id: member.id, roles }, { success: t("updated") })).ok}
      >
        <RolePicker value={roles} onChange={setRoles} idPrefix={`roles-${member.id}`} />
      </ConfirmDialog>
      {member.mfa_enabled ? (
        <ConfirmDialog
          trigger={
            <button type="button" className="btn sm ghost">
              <Icon name="key" />
              {t("reset_mfa")}
            </button>
          }
          title={t("reset_mfa")}
          description={t("reset_mfa_body", { name })}
          confirmLabel={t("reset_mfa")}
          danger
          onConfirm={async () => (await run({ id: member.id, reset_mfa: true }, { success: t("updated") })).ok}
        />
      ) : null}
      {isMe ? null : (
        <ConfirmDialog
          trigger={
            <button type="button" className={`btn sm ${member.active ? "danger" : "ghost"}`}>
              <Icon name={member.active ? "ban" : "check"} />
              {member.active ? t("deactivate") : t("reactivate")}
            </button>
          }
          title={member.active ? t("deactivate") : t("reactivate")}
          description={member.active ? t("deactivate_body", { name }) : undefined}
          confirmLabel={member.active ? t("deactivate") : t("reactivate")}
          danger={member.active}
          confirmValue={member.active ? member.email : undefined}
          onConfirm={async () => (await run({ id: member.id, active: !member.active }, { success: t("updated") })).ok}
        />
      )}
    </span>
  );
}

export function TeamTable({ members, meId }: { members: Member[]; meId: string }) {
  const t = useTranslations("admin");
  return (
    <div className="tbl-wrap">
      <div className="tbl-scroll">
        <table>
          <caption className="sr-only">{t("team.title")}</caption>
          <thead>
            <tr>
              <th>{t("team.col_member")}</th>
              <th>{t("team.roles")}</th>
              <th>{t("team.col_security")}</th>
              <th>{t("team.col_last_login")}</th>
              <th>
                <span className="sr-only">{t("common.actions")}</span>
              </th>
            </tr>
          </thead>
          <tbody>
            {members.map((m) => (
              <tr key={m.id}>
                <td>
                  <div className="row">
                    <span className="av" aria-hidden="true">
                      {initials(m.name ?? m.email)}
                    </span>
                    <div>
                      <b>{m.name ?? m.email}</b>
                      {m.id === meId ? <span className="faint small"> · {t("team.you")}</span> : null}
                      <div className="faint small">{m.email}</div>
                    </div>
                  </div>
                </td>
                <td>
                  <span className="r" style={{ flexWrap: "wrap" }}>
                    {m.roles.map((r) => (
                      <Tag key={r}>{t(`role.${r}`)}</Tag>
                    ))}
                  </span>
                </td>
                <td>
                  <span className="r">
                    {m.active ? null : <Tag tone="red">{t("team.inactive")}</Tag>}
                    {m.mfa_enabled ? (
                      <Tag tone="green">{t("team.mfa_on")}</Tag>
                    ) : (
                      <Tag tone="amber">{t("team.mfa_off")}</Tag>
                    )}
                  </span>
                </td>
                <td suppressHydrationWarning>{formatRelative(m.last_login_at)}</td>
                <td>
                  <MemberActions member={m} isMe={m.id === meId} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
