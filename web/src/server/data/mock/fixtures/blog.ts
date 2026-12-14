import type { Locale } from "@/i18n/routing";

import type { BlogArticle, BlogArticleSummary, BlogPillar, BlogSitemapEntry } from "../../types";
import { articleCommentsCount, articleLikesCount, seedSocial } from "./blog-social";

/**
 * Blog simulé (DATA_SOURCE=mock) : trois articles courts en français et en anglais, mêmes formes et même
 * repli de langue que l'API (langue demandée si rédigée, sinon anglais, puis français).
 */

type Written = "fr" | "en";
type Text = Record<Written, string>;

type PillarFixture = { slug: string; color: string; name: Text; description: Text };

type ArticleFixture = {
  id: string;
  pillar: string;
  slug: Text;
  title: Text;
  excerpt: Text;
  body: Text;
  keyPoints: Record<Written, string[]>;
  faq: { question: Text; answer: Text }[];
  keyword: Text;
  daysAgo: number;
};

const PILLARS: PillarFixture[] = [
  { slug: "nutrition", color: "#c25e1c", name: { fr: "Nutrition", en: "Nutrition" }, description: { fr: "Ce que tu manges, expliqué simplement.", en: "What you eat, explained simply." } },
  { slug: "cardio", color: "#b23a3a", name: { fr: "Cardio & cœur", en: "Cardio & heart" }, description: { fr: "Comprendre ton cœur pour l'entraîner.", en: "Understand your heart to train it." } },
  { slug: "sport", color: "#33422f", name: { fr: "Sport & mouvement", en: "Sport & movement" }, description: { fr: "Bouger plus et mieux.", en: "Move more, move better." } },
  { slug: "tracking", color: "#25627f", name: { fr: "Suivi santé", en: "Health tracking" }, description: { fr: "Les bons indicateurs.", en: "The right metrics." } },
  { slug: "wellbeing", color: "#6b4f8c", name: { fr: "Bien-être & sommeil", en: "Wellbeing & sleep" }, description: { fr: "Sommeil, stress, récupération.", en: "Sleep, stress, recovery." } },
  { slug: "research", color: "#8a6a17", name: { fr: "Veille & recherche", en: "Research watch" }, description: { fr: "Les nouvelles études au crible.", en: "New studies put to the test." } },
];

const SOURCE = {
  title: "World Health Organization 2020 guidelines on physical activity and sedentary behaviour",
  publisher: "British Journal of Sports Medicine",
  url: "https://doi.org/10.1136/bjsports-2020-102955",
  doi: "10.1136/bjsports-2020-102955",
  year: 2020,
};

const ARTICLES: ArticleFixture[] = [
  {
    id: "0193b000-0000-7000-8000-000000000001",
    pillar: "sport",
    slug: { fr: "10000-pas-par-jour-mythe-ou-repere", en: "10000-steps-a-day-myth-or-target" },
    title: { fr: "10 000 pas par jour : mythe ou repère utile ?", en: "10,000 steps a day: myth or useful target?" },
    excerpt: {
      fr: "Le chiffre vient d'une publicité des années 1960. Les études récentes disent pourtant quelque chose d'intéressant.",
      en: "The number comes from a 1960s ad. Yet recent studies say something interesting.",
    },
    body: {
      fr: "## Un chiffre né d'une publicité\n\nEn 1965, un podomètre japonais popularise les 10 000 pas.\n\n## Ce que disent les études\n\nLe bénéfice augmente avec les pas, puis se stabilise.",
      en: "## A number born from marketing\n\nIn 1965, a Japanese pedometer popularised 10,000 steps.\n\n## What studies say\n\nThe benefit grows with steps, then levels off.",
    },
    keyPoints: { fr: ["Le chiffre ne vient pas d'une étude.", "Le plus gros gain vient des premiers pas en plus."], en: ["The number does not come from a study.", "The biggest gain comes from the first extra steps."] },
    faq: [{ question: { fr: "Le vélo compte-t-il ?", en: "Does cycling count?" }, answer: { fr: "En minutes d'activité, oui.", en: "As active minutes, yes." } }],
    keyword: { fr: "10000 pas par jour", en: "10000 steps a day" },
    daysAgo: 1,
  },
  {
    id: "0193b000-0000-7000-8000-000000000002",
    pillar: "cardio",
    slug: { fr: "zone-2-cardio-lent-endurance", en: "zone-2-training-slow-cardio" },
    title: { fr: "Zone 2 : pourquoi le cardio lent change tout", en: "Zone 2: why slow cardio changes everything" },
    excerpt: { fr: "Courir moins vite pour progresser plus ? C'est le principe de la zone 2.", en: "Run slower to improve faster? That is the idea behind zone 2." },
    body: {
      fr: "## Qu'est-ce que la zone 2 ?\n\nUne intensité où tu peux encore parler.\n\n## Comment la trouver\n\nLe test de la parole suffit.",
      en: "## What is zone 2?\n\nAn intensity at which you can still talk.\n\n## How to find it\n\nThe talk test is enough.",
    },
    keyPoints: { fr: ["Tu dois pouvoir parler."], en: ["You should be able to talk."] },
    faq: [],
    keyword: { fr: "zone 2 cardio", en: "zone 2 training" },
    daysAgo: 8,
  },
  {
    id: "0193b000-0000-7000-8000-000000000003",
    pillar: "nutrition",
    slug: { fr: "proteines-combien-selon-ton-objectif", en: "how-much-protein-do-you-need" },
    title: { fr: "Protéines : combien en manger selon ton objectif ?", en: "Protein: how much do you need for your goal?" },
    excerpt: { fr: "Ce que disent vraiment les études, objectif par objectif.", en: "What the research actually says, goal by goal." },
    body: {
      fr: "## La référence\n\nEnviron 0,83 g par kilo et par jour.\n\n| Aliment | Protéines |\n|---|---|\n| 1 œuf | 6 g |",
      en: "## The reference\n\nAbout 0.83 g per kilo per day.\n\n| Food | Protein |\n|---|---|\n| 1 egg | 6 g |",
    },
    keyPoints: { fr: ["0,83 g/kg/jour suffit à la plupart des adultes."], en: ["0.83 g/kg/day is enough for most adults."] },
    faq: [],
    keyword: { fr: "protéines par jour", en: "protein per day" },
    daysAgo: 15,
  },
];

const WRITTEN: readonly Written[] = ["fr", "en"];

function servedLocale(locale: Locale): Written {
  return locale === "fr" || locale === "en" ? locale : "en";
}

const DAY_MS = 86_400_000;

function date(daysAgo: number): string {
  return new Date(Date.now() - daysAgo * DAY_MS).toISOString();
}

function pillarOf(slug: string): PillarFixture {
  const pillar = PILLARS.find((p) => p.slug === slug);
  if (!pillar) throw new Error(`Pilier simulé inconnu : ${slug}`);
  return pillar;
}

function summary(a: ArticleFixture, locale: Locale): BlogArticleSummary {
  const l = servedLocale(locale);
  const pillar = pillarOf(a.pillar);
  return {
    id: a.id,
    slug: a.slug[l],
    locale: l,
    pillar: { slug: pillar.slug, name: pillar.name[l], color: pillar.color },
    title: a.title[l],
    excerpt: a.excerpt[l],
    cover: null,
    cover_alt: "",
    reading_minutes: 4,
    published_at: date(a.daysAgo),
    updated_at: date(a.daysAgo),
    likes_count: articleLikesCount(a.id),
    comments_count: articleCommentsCount(a.id),
  };
}

export function mockPillars(locale: Locale): BlogPillar[] {
  const l = servedLocale(locale);
  return PILLARS.map((p) => ({
    slug: p.slug,
    name: p.name[l],
    color: p.color,
    description: p.description[l],
    articles_count: ARTICLES.filter((a) => a.pillar === p.slug).length,
  }));
}

export function mockArticles(locale: Locale, pillar?: string): BlogArticleSummary[] {
  return ARTICLES.filter((a) => !pillar || a.pillar === pillar).map((a) => summary(a, locale));
}

export function mockArticle(locale: Locale, slug: string): BlogArticle | undefined {
  const a = ARTICLES.find((x) => x.slug.fr === slug || x.slug.en === slug);
  if (!a) return undefined;
  const l = servedLocale(locale);
  return {
    ...summary(a, locale),
    locales: [...WRITTEN],
    slugs: { ...a.slug },
    body: a.body[l],
    key_points: a.keyPoints[l],
    faq: a.faq.map((f) => ({ question: f.question[l], answer: f.answer[l] })),
    quotes: [{ text: l === "fr" ? "Chaque mouvement compte." : "Every move counts.", author: "Organisation mondiale de la Santé", source_url: SOURCE.url }],
    sources: [SOURCE],
    seo: { title: a.title[l], description: a.excerpt[l], keyword: a.keyword[l] },
    author_name: "Omeo",
    reviewed_by_name: null,
    liked: false,
    related: ARTICLES.filter((x) => x.id !== a.id && x.pillar === a.pillar).map((x) => summary(x, locale)),
  };
}

/** Identifiant d'un article par son adresse (fr ou en). */
export function mockArticleId(slug: string): string | undefined {
  return ARTICLES.find((x) => x.slug.fr === slug || x.slug.en === slug)?.id;
}

export function mockSitemap(): BlogSitemapEntry[] {
  return ARTICLES.map((a) => ({ pillar: a.pillar, slugs: { ...a.slug }, updated_at: date(a.daysAgo) }));
}

seedSocial(ARTICLES[0]!.id);
