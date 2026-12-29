import type { BodyOf, Page, QueryOf, ResponseOf, Result, Schemas, StaffContext } from "../types";

export type MarketingOverview = Schemas["MarketingOverview"];
export type MarketingDecision = Schemas["MarketingDecision"];
export type MarketingMoment = Schemas["MarketingMoment"];
export type MarketingFreeze = Schemas["MarketingFreeze"];
export type MarketingAsset = Schemas["MarketingAsset"];
export type MarketingPublication = Schemas["MarketingPublication"];
export type Partner = Schemas["Partner"];
export type PartnerInput = Schemas["PartnerInput"];
export type PartnerPatch = Schemas["PartnerPatch"];
export type AdCampaign = Schemas["AdCampaign"];
export type RetentionCaseRow = Schemas["RetentionCaseRow"];
export type MarketingListening = Schemas["MarketingListening"];
export type DecisionQuery = QueryOf<"adminListMarketingDecisions">;
export type AssetQuery = QueryOf<"adminListMarketingAssets">;
export type PublicationQuery = QueryOf<"adminListPublications">;
export type PartnerQuery = QueryOf<"adminListPartners">;
export type PageQuery = QueryOf<"adminListAdCampaigns">;
export type RetentionQuery = QueryOf<"adminListRetentionCases">;
export type FreezeInput = BodyOf<"adminFreezeCountry">;
export type MomentPatch = Schemas["MarketingMomentPatch"];
export type SeedResult = ResponseOf<"adminSeedMoments", 200>;
export type PublicationActionInput = BodyOf<"adminPublicationAction">;

/** Moteur marketing (docs/technique/moteur-marketing.md) : l'admin affiche, l'API décide et exécute. */
export interface MarketingRepository {
  overview(ctx: StaffContext): Promise<Result<MarketingOverview>>;
  decisions(query: DecisionQuery, ctx: StaffContext): Promise<Result<Page<MarketingDecision>>>;
  /** Décision critique : approuver exécute l'action prévue (modèle, accord, campagne…), refuser l'écarte. */
  resolveDecision(id: string, decision: "approve" | "refuse", ctx: StaffContext): Promise<Result<MarketingDecision>>;
  moments(year: number, ctx: StaffContext): Promise<Result<{ items: MarketingMoment[] }>>;
  seedMoments(year: number, ctx: StaffContext): Promise<Result<SeedResult>>;
  updateMoment(id: string, patch: MomentPatch, ctx: StaffContext): Promise<Result<MarketingMoment>>;
  freezes(ctx: StaffContext): Promise<Result<{ items: MarketingFreeze[] }>>;
  freeze(input: FreezeInput, ctx: StaffContext): Promise<Result<null>>;
  liftFreeze(country: string, ctx: StaffContext): Promise<Result<null>>;
  assets(query: AssetQuery, ctx: StaffContext): Promise<Result<Page<MarketingAsset>>>;
  publications(query: PublicationQuery, ctx: StaffContext): Promise<Result<Page<MarketingPublication>>>;
  partners(query: PartnerQuery, ctx: StaffContext): Promise<Result<Page<Partner>>>;
  createPartner(input: PartnerInput, ctx: StaffContext): Promise<Result<Partner>>;
  updatePartner(id: string, patch: PartnerPatch, ctx: StaffContext): Promise<Result<Partner>>;
  /** Publication faite à la main, vues saisies, ou annulation. */
  publicationAction(
    id: string,
    input: PublicationActionInput,
    ctx: StaffContext,
  ): Promise<Result<MarketingPublication>>;
  ads(query: PageQuery, ctx: StaffContext): Promise<Result<Page<AdCampaign>>>;
  adAction(id: string, action: "pause" | "resume" | "end", ctx: StaffContext): Promise<Result<AdCampaign>>;
  retention(query: RetentionQuery, ctx: StaffContext): Promise<Result<Page<RetentionCaseRow>>>;
  listening(ctx: StaffContext): Promise<Result<MarketingListening>>;
}
