"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import { staffAction } from "@/server/action";
import source from "@/server/data/source";
import type { Integration } from "@/server/data/integrations";

const schema = z.object({
  kind: z.enum(["payment", "ai"]),
  code: z.enum(["chariow", "stripe", "openrouter", "rodiumai"]),
  enabled: z.boolean().optional(),
  priority: z.number().int().min(1).max(1000).optional(),
  config: z.record(z.string(), z.string().max(500).nullable()).optional(),
  // Clé absente = secret inchangé ; chaîne vide = supprimé. Jamais relus en clair.
  secrets: z.record(z.string(), z.string().max(4000).nullable()).optional(),
  reason: z.string().trim().min(3).max(500),
});

/** Configuration d'un fournisseur : step-up et motif, imposés et audités par l'API. */
export async function updateIntegration(raw: unknown): Promise<ActionResult<Integration>> {
  return staffAction(raw, schema, ({ kind, code, ...input }, ctx) =>
    source.integrations.update(kind, code, input, ctx),
  );
}
