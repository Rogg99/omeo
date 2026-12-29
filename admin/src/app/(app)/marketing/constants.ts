/** Filtres des listes du moteur marketing (valeurs du contrat). */
export const ASSET_STATUSES = ["draft", "rejected", "pending", "approved", "archived"] as const;
export const PUBLICATION_STATUSES = ["scheduled", "published", "failed", "canceled"] as const;
export const TRIGGERS = ["cancel_flow", "store_cancel", "refund_request"] as const;
