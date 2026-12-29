import type { BodyOf, Page, QueryOf, Result, Schemas, StaffContext } from "../types";

export type AnnotatorRow = Schemas["AdminAnnotatorRow"];
export type AnnotatorDetail = Schemas["AdminAnnotatorDetail"];
export type AnnotatorStatusInput = Schemas["AdminAnnotatorStatusInput"];
export type AnnotatorAdjustmentInput = Schemas["AdminAnnotatorAdjustmentInput"];
export type AnnotatorsQuery = QueryOf<"adminListAnnotators">;
export type PayrollRow = Schemas["AdminPayrollRow"];
export type PayrollSummary = Schemas["AdminPayrollSummary"];
export type PayrollQuery = QueryOf<"adminListAnnotatorPayroll">;
export type PayrollPage = Page<PayrollRow> & { summary: PayrollSummary };
export type MarkPaidInput = Schemas["AdminMarkPaidInput"];
export type ProofUploadInput = BodyOf<"adminCreatePaymentProofUpload">;
export type UploadTicket = Schemas["UploadTicket"];

/** Panneau des annotateurs et paie (F16). Aucun paiement n'est fait depuis Omeo : on enregistre ceux faits à côté. */
export interface AnnotationRepository {
  list(query: AnnotatorsQuery, ctx: StaffContext): Promise<Result<Page<AnnotatorRow>>>;
  get(id: string, ctx: StaffContext): Promise<Result<AnnotatorDetail>>;
  /** Motif obligatoire, journalisé par l'API. */
  setStatus(id: string, input: AnnotatorStatusInput, ctx: StaffContext): Promise<Result<AnnotatorDetail>>;
  adjust(id: string, input: AnnotatorAdjustmentInput, ctx: StaffContext): Promise<Result<AnnotatorDetail>>;
  payroll(query: PayrollQuery, ctx: StaffContext): Promise<Result<PayrollPage>>;
  createProofUpload(input: ProofUploadInput, ctx: StaffContext): Promise<Result<UploadTicket>>;
  /** Step-up imposé par l'API. */
  markPaid(id: string, input: MarkPaidInput, ctx: StaffContext): Promise<Result<PayrollRow>>;
  cancelPaid(id: string, reason: string, ctx: StaffContext): Promise<Result<PayrollRow>>;
  proof(id: string, ctx: StaffContext): Promise<Result<{ url: string; expires_in: number }>>;
  resendReport(week: string, ctx: StaffContext): Promise<Result<{ sent: boolean }>>;
}
