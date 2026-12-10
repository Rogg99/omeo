"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { STAFF_ROLES } from "@/lib/domain";
import { staffAction } from "@/server/action";
import source from "@/server/data/source";

type Member = components["schemas"]["StaffMember"];
const roles = z.array(z.enum(STAFF_ROLES)).min(1).max(STAFF_ROLES.length);

/** Invitation par email (`team.manage`, step-up imposé par l'API). */
export async function inviteStaff(raw: unknown): Promise<ActionResult<Member>> {
  return staffAction(raw, z.object({ email: z.email().max(254), roles }), (input, ctx) =>
    source.team.invite(input, ctx),
  );
}

/** Rôles, activation ou réinitialisation de la double authentification d'un membre. */
export async function updateStaff(raw: unknown): Promise<ActionResult<Member>> {
  return staffAction(
    raw,
    z.object({
      id: z.uuid(),
      roles: roles.optional(),
      active: z.boolean().optional(),
      reset_mfa: z.literal(true).optional(),
    }),
    ({ id, ...input }, ctx) => source.team.update(id, input, ctx),
  );
}
