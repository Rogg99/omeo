/**
 * Modèles OpenRouter conseillés pour chaque réglage `ai.*_model`, classés par rapport qualité / prix.
 *
 * Prix relevés sur https://openrouter.ai/api/v1/models le 2026-12-13, en dollars par million de tokens.
 * Ils bougent souvent : revérifier avant de changer de modèle, et mettre `checkedAt` à jour.
 * Le premier modèle de chaque liste est la recommandation.
 */

export type AIModelCategory = "vision" | "text" | "translation" | "foodscan";

export type AIModelSuggestion = {
  /** Identifiant OpenRouter, valeur enregistrée dans le réglage. */
  id: string;
  label: string;
  /** Prix en $ par million de tokens. */
  inputUsdPerM: number;
  outputUsdPerM: number;
  /** Le modèle accepte des images. */
  vision: boolean;
  note: string;
};

export const suggestionAIModelCheckedAt = "2026-12-13";

export const suggestionAIModel: Record<AIModelCategory, readonly AIModelSuggestion[]> = {
  vision: [
    {
      id: "qwen/qwen3.8-flash",
      label: "Qwen 3.8 Flash",
      inputUsdPerM: 0.15,
      outputUsdPerM: 0.47,
      vision: true,
      note: "Le meilleur rapport qualité / prix : images et vidéo, sortie peu chère.",
    },
    {
      id: "openai/gpt-6-luna",
      label: "GPT-6 Luna",
      inputUsdPerM: 0.1,
      outputUsdPerM: 0.5,
      vision: true,
      note: "Prix proche, très fiable pour sortir du JSON.",
    },
    {
      id: "google/gemini-3.5-flash-lite",
      label: "Gemini 3.5 Flash-Lite",
      inputUsdPerM: 0.3,
      outputUsdPerM: 2.5,
      vision: true,
      note: "Plus cher en sortie, mais très bon sur les photos du quotidien.",
    },
  ],
  text: [
    {
      id: "deepseek/deepseek-v4.1-flash",
      label: "DeepSeek V4.1 Flash",
      inputUsdPerM: 0.05,
      outputUsdPerM: 0.48,
      vision: true,
      note: "Le choix le plus cité pour un gros volume pas cher.",
    },
    {
      id: "qwen/qwen3.7-flash",
      label: "Qwen 3.7 Flash",
      inputUsdPerM: 0.03,
      outputUsdPerM: 0.13,
      vision: true,
      note: "Presque gratuit, bien pour les tâches simples.",
    },
    {
      id: "openai/gpt-oss-120b",
      label: "GPT-OSS 120B",
      inputUsdPerM: 0.09,
      outputUsdPerM: 0.36,
      vision: false,
      note: "Modèle ouvert, bon raisonnement pour le prix.",
    },
    {
      id: "anthropic/claude-haiku-5.5",
      label: "Claude Haiku 5.5",
      inputUsdPerM: 0.1,
      outputUsdPerM: 0.5,
      vision: true,
      note: "Un peu plus cher, rédaction plus soignée.",
    },
  ],
  translation: [
    {
      id: "deepseek/deepseek-v4.1-flash",
      label: "DeepSeek V4.1 Flash",
      inputUsdPerM: 0.05,
      outputUsdPerM: 0.48,
      vision: true,
      note: "Bon multilingue pour un prix très bas.",
    },
    {
      id: "anthropic/claude-haiku-5.5",
      label: "Claude Haiku 5.5",
      inputUsdPerM: 0.1,
      outputUsdPerM: 0.5,
      vision: true,
      note: "Traductions plus naturelles, garde mieux le ton et le format.",
    },
    {
      id: "qwen/qwen3.8-flash",
      label: "Qwen 3.8 Flash",
      inputUsdPerM: 0.15,
      outputUsdPerM: 0.47,
      vision: true,
      note: "Solide en chinois et en japonais.",
    },
  ],
  foodscan: [
    {
      id: "google/gemini-3.5-flash-lite",
      label: "Gemini 3.5 Flash-Lite",
      inputUsdPerM: 0.3,
      outputUsdPerM: 2.5,
      vision: true,
      note: "Reconnaît mieux les plats et les portions. La réponse est un JSON court, donc la sortie pèse peu.",
    },
    {
      id: "qwen/qwen3.8-flash",
      label: "Qwen 3.8 Flash",
      inputUsdPerM: 0.15,
      outputUsdPerM: 0.47,
      vision: true,
      note: "Environ 2 fois moins cher : à essayer sur de vraies photos de repas.",
    },
    {
      id: "google/gemini-3.1-flash-lite",
      label: "Gemini 3.1 Flash-Lite",
      inputUsdPerM: 0.25,
      outputUsdPerM: 1.5,
      vision: true,
      note: "Génération précédente, un peu moins chère.",
    },
    {
      id: "openai/gpt-6-luna",
      label: "GPT-6 Luna",
      inputUsdPerM: 0.1,
      outputUsdPerM: 0.5,
      vision: true,
      note: "Le moins cher en entrée, très fiable sur le JSON.",
    },
  ],
};

/** Catégorie de suggestions pour un réglage (`ai.vision_model` → `vision`), ou null si ce n'est pas un modèle. */
export const AI_MODEL_SETTINGS: Readonly<Record<string, AIModelCategory>> = {
  "ai.vision_model": "vision",
  "ai.text_model": "text",
  "ai.translation_model": "translation",
  "ai.foodscan_model": "foodscan",
};
