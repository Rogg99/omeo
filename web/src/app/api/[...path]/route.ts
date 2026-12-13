/**
 * Proxy des îlots client vers l'API Omeo.
 *
 * Le navigateur n'appelle jamais l'API : il appelle /api/... sur ce domaine. Seule une liste
 * blanche d'endpoints est servie, chacun par la couche de données (même code en mock et en réel) :
 * l'adresse de l'API et les jetons restent sur le serveur, le jeton d'accès est lu dans le cookie
 * httpOnly et renouvelé au besoin. Limitation de débit par adresse IP.
 */
import type { NextRequest } from "next/server";
import { z } from "zod";

import { DEFAULT_LOCALE, isLocale } from "@/i18n/routing";
import source from "@/server/data/source";
import type { AuthedContext, Problem, RequestContext, Result } from "@/server/data/types";
import { hit, RATE_LIMITS } from "@/server/rate-limit";
import { clientIpFrom, rateKey } from "@/server/request";
import { ensureSession } from "@/server/session";

type Handler = (request: NextRequest, ctx: RequestContext) => Promise<Response>;

const PROBLEM_TYPE = "application/problem+json";

function problem(status: number, code: string, extra?: Partial<Problem>): Response {
  const body: Problem = { type: "about:blank", title: code, status, code, ...extra };
  return Response.json(body, { status, headers: { "content-type": PROBLEM_TYPE, "cache-control": "no-store" } });
}

function reply<T>(result: Result<T>): Response {
  if (!result.ok) {
    return Response.json(result.problem, {
      status: result.problem.status,
      headers: { "content-type": PROBLEM_TYPE, "cache-control": "no-store" },
    });
  }
  return Response.json(result.data, { headers: { "cache-control": "private, no-store" } });
}

async function body<T>(request: NextRequest, schema: z.ZodType<T>): Promise<T | undefined> {
  try {
    const parsed = schema.safeParse(await request.json());
    return parsed.success ? parsed.data : undefined;
  } catch {
    return undefined;
  }
}

function authed(run: (request: NextRequest, ctx: AuthedContext) => Promise<Response>): Handler {
  return async (request, ctx) => {
    const session = await ensureSession(ctx);
    return session ? run(request, session) : problem(401, "not_authenticated");
  };
}

const promoInput = z.object({ code: z.string().trim().min(1).max(40), plan_code: z.enum(["plus_monthly", "plus_annual"]) });

/** Liste blanche : « MÉTHODE chemin » → traitement. */
const ROUTES: Record<string, Handler> = {
  "GET me/subscription": authed(async (_request, ctx) => reply(await source.billing.subscription(ctx))),
  "GET me/payments": authed(async (request, ctx) =>
    reply(await source.billing.payments(request.nextUrl.searchParams.get("cursor") ?? undefined, ctx)),
  ),
  "POST me/billing/promo-check": authed(async (request, ctx) => {
    const input = await body(request, promoInput);
    return input ? reply(await source.billing.promoCheck(input, ctx)) : problem(400, "validation_error");
  }),
};

type ParamHandler = (request: NextRequest, ctx: RequestContext, param: string) => Promise<Response>;

const SLUG = "([a-z0-9][a-z0-9-]{0,199})";
const UUID = "([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})";

const commentInput = z.object({ body: z.string().trim().min(1).max(1000), parent_id: z.string().uuid().nullish() });
const editInput = z.object({ body: z.string().trim().min(1).max(1000) });
const reportInput = z.object({ reason: z.enum(["spam", "abuse", "misinformation", "other"]) });

function authedParam(run: (request: NextRequest, ctx: AuthedContext, param: string) => Promise<Response>): ParamHandler {
  return async (request, ctx, param) => {
    const session = await ensureSession(ctx);
    return session ? run(request, session, param) : problem(401, "not_authenticated");
  };
}

/** Lecture publique enrichie quand le visiteur est connecté (`liked`, `is_mine`). */
function optionalParam(run: (request: NextRequest, ctx: RequestContext | AuthedContext, param: string) => Promise<Response>): ParamHandler {
  return async (request, ctx, param) => run(request, (await ensureSession(ctx)) ?? ctx, param);
}

const done = (result: Result<null>) => (result.ok ? new Response(null, { status: 204, headers: { "cache-control": "no-store" } }) : reply(result));

/** Liste blanche des chemins à paramètre (adresse d'article ou identifiant de commentaire). */
const PARAM_ROUTES: [method: string, pattern: RegExp, handler: ParamHandler][] = [
  ["GET", new RegExp(`^blog/articles/${SLUG}/viewer$`), authedParam(async (_r, ctx, slug) => reply(await source.blogSocial.viewer(slug, ctx)))],
  ["PUT", new RegExp(`^blog/articles/${SLUG}/like$`), authedParam(async (_r, ctx, slug) => reply(await source.blogSocial.likeArticle(slug, true, ctx)))],
  ["DELETE", new RegExp(`^blog/articles/${SLUG}/like$`), authedParam(async (_r, ctx, slug) => reply(await source.blogSocial.likeArticle(slug, false, ctx)))],
  [
    "GET",
    new RegExp(`^blog/articles/${SLUG}/comments$`),
    optionalParam(async (request, ctx, slug) =>
      reply(await source.blogSocial.comments(slug, request.nextUrl.searchParams.get("cursor") ?? undefined, ctx)),
    ),
  ],
  [
    "POST",
    new RegExp(`^blog/articles/${SLUG}/comments$`),
    authedParam(async (request, ctx, slug) => {
      const input = await body(request, commentInput);
      return input ? reply(await source.blogSocial.createComment(slug, input, ctx)) : problem(400, "validation_error");
    }),
  ],
  ["GET", new RegExp(`^blog/comments/${UUID}/replies$`), optionalParam(async (_r, ctx, id) => reply(await source.blogSocial.replies(id, ctx)))],
  [
    "PATCH",
    new RegExp(`^blog/comments/${UUID}$`),
    authedParam(async (request, ctx, id) => {
      const input = await body(request, editInput);
      return input ? reply(await source.blogSocial.editComment(id, input.body, ctx)) : problem(400, "validation_error");
    }),
  ],
  ["DELETE", new RegExp(`^blog/comments/${UUID}$`), authedParam(async (_r, ctx, id) => done(await source.blogSocial.deleteComment(id, ctx)))],
  ["PUT", new RegExp(`^blog/comments/${UUID}/like$`), authedParam(async (_r, ctx, id) => reply(await source.blogSocial.likeComment(id, true, ctx)))],
  ["DELETE", new RegExp(`^blog/comments/${UUID}/like$`), authedParam(async (_r, ctx, id) => reply(await source.blogSocial.likeComment(id, false, ctx)))],
  [
    "POST",
    new RegExp(`^blog/comments/${UUID}/report$`),
    authedParam(async (request, ctx, id) => {
      const input = await body(request, reportInput);
      return input ? done(await source.blogSocial.reportComment(id, input.reason, ctx)) : problem(400, "validation_error");
    }),
  ],
];

function resolve(method: string, path: string): Handler | undefined {
  const exact = ROUTES[`${method} ${path}`];
  if (exact) return exact;
  for (const [m, pattern, handler] of PARAM_ROUTES) {
    const match = m === method ? pattern.exec(path) : null;
    if (match?.[1]) {
      const param = match[1];
      return (request, ctx) => handler(request, ctx, param);
    }
  }
  return undefined;
}

function localeOf(request: NextRequest) {
  const header = request.headers.get("accept-language")?.split(",")[0]?.split("-")[0];
  const cookie = request.cookies.get("NEXT_LOCALE")?.value;
  return isLocale(cookie) ? cookie : isLocale(header) ? header : DEFAULT_LOCALE;
}

async function handle(request: NextRequest, { params }: { params: Promise<{ path: string[] }> }) {
  const { path } = await params;
  const route = resolve(request.method, path.join("/"));
  if (!route) return problem(404, "not_found");

  const ctx: RequestContext = { locale: localeOf(request), clientIp: clientIpFrom(request.headers) };
  const limit = hit(rateKey("api", ctx), RATE_LIMITS.api);
  if (!limit.ok) {
    const response = problem(429, "rate_limited");
    response.headers.set("retry-after", String(limit.retryAfterSeconds));
    return response;
  }
  return route(request, ctx);
}

export { handle as DELETE, handle as GET, handle as PATCH, handle as POST, handle as PUT };
