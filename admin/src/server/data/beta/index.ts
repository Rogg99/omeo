import type { BodyOf, Page, QueryOf, ResponseOf, Result, Schemas, StaffContext } from "../types";

export type BetaTester = Schemas["BetaTester"];
export type BetaStatus = Schemas["BetaStatus"];
export type BetaQuery = QueryOf<"adminListBetaTesters">;
export type BetaDecision = BodyOf<"adminDecideBetaTester">["decision"];
export type BetaRelease = ResponseOf<"adminSendBetaRelease", 200>;

export interface BetaRepository {
  list(query: BetaQuery, ctx: StaffContext): Promise<Result<Page<BetaTester>>>;
  /** Validation : email avec le lien de la dernière version (réglages beta.*). 409 si email non confirmé. */
  decide(id: string, decision: BetaDecision, ctx: StaffContext): Promise<Result<BetaTester>>;
  /** Envoie la version courante aux testeurs validés qui ne l'ont pas encore reçue. */
  release(ctx: StaffContext): Promise<Result<BetaRelease>>;
}
