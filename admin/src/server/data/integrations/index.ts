import type { BodyOf, Result, Schemas, StaffContext } from "../types";

export type Integration = Schemas["Integration"];
export type IntegrationUpdate = BodyOf<"adminUpdateIntegration">;
export type IntegrationKind = Integration["kind"];
export type IntegrationCode = Integration["code"];

export interface IntegrationsRepository {
  /** Fournisseurs de paiement web et d'IA ; secrets masqués (défini + 4 derniers caractères). */
  list(ctx: StaffContext): Promise<Result<Integration[]>>;
  /** Step-up et motif. Activer un fournisseur incomplet est refusé (400). */
  update(
    kind: IntegrationKind,
    code: IntegrationCode,
    input: IntegrationUpdate,
    ctx: StaffContext,
  ): Promise<Result<Integration>>;
}
