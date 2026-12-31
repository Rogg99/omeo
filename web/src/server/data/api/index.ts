import "server-only";

import { cacheLife, cacheTag } from "next/cache";

import type { Locale } from "@/i18n/routing";

import { CACHE_TAGS } from "../cache-tags";
import type { AuthedContext, DataSource, LegalKind, RequestContext, Result } from "../types";
import { api, authHeaders, call, callWithBody, headers, orThrow, requestInit, settle } from "./client";

/** Implémentation de la couche de données sur l'API réelle (DATA_SOURCE=api). */

/** En-têtes d'un lecteur anonyme ou connecté. */
const viewerHeaders = (ctx: RequestContext | AuthedContext) => ("accessToken" in ctx ? authHeaders(ctx) : headers(ctx));

async function done(request: Promise<Result<unknown>>): Promise<Result<null>> {
  const r = await request;
  return r.ok ? { ok: true as const, data: null } : r;
}

async function cachedPlans(locale: Locale) {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.plans);
  return orThrow(callWithBody(() => api.GET("/billing/plans", { headers: headers({ locale }), ...requestInit() })));
}

async function cachedFaq(locale: Locale) {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.faq);
  return orThrow(
    callWithBody(() => api.GET("/faq", { params: { query: { audience: "web" } }, headers: headers({ locale }), ...requestInit() })),
  );
}

async function cachedLegal(locale: Locale, kind: LegalKind) {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.legal, `${CACHE_TAGS.legal}:${kind}`);
  return orThrow(
    callWithBody(() => api.GET("/legal/{kind}", { params: { path: { kind } }, headers: headers({ locale }), ...requestInit() })),
  );
}

async function cachedBlogPillars(locale: Locale) {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.blog);
  return orThrow(callWithBody(() => api.GET("/blog/pillars", { headers: headers({ locale }), ...requestInit() })));
}

async function cachedBlogArticles(locale: Locale, pillar?: string, cursor?: string, limit?: number) {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.blog);
  return orThrow(
    callWithBody(() =>
      api.GET("/blog/articles", { params: { query: { pillar, cursor, limit } }, headers: headers({ locale }), ...requestInit() }),
    ),
  );
}

async function cachedBlogArticle(locale: Locale, slug: string) {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.blog);
  return orThrow(
    callWithBody(() => api.GET("/blog/articles/{slug}", { params: { path: { slug } }, headers: headers({ locale }), ...requestInit() })),
  );
}

async function cachedBlogSitemap() {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.blog);
  return orThrow(callWithBody(() => api.GET("/blog/sitemap", { headers: headers({ locale: "en" }), ...requestInit() })));
}

/** Liens et visibilité des stores, extraits de la configuration publique (réglages de l'admin). */
async function cachedStores() {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.config);
  const config = await orThrow(callWithBody(() => api.GET("/app/config", { headers: headers({ locale: "en" }), ...requestInit() })));
  return { store_urls: config.store_urls, store_visible: config.store_visible };
}

async function cachedBetaOpen() {
  "use cache";
  cacheLife("content");
  cacheTag(CACHE_TAGS.config);
  const config = await orThrow(callWithBody(() => api.GET("/app/config", { headers: headers({ locale: "en" }), ...requestInit() })));
  return Boolean(config.beta_signup_open);
}

const source: DataSource = {
  captchaRequired: true,

  content: {
    plans: (locale) => settle(cachedPlans(locale)),
    faq: (locale) => settle(cachedFaq(locale)),
    legal: (locale, kind) => settle(cachedLegal(locale, kind)),
    stores: () => settle(cachedStores()),
  },

  blog: {
    pillars: (locale) => settle(cachedBlogPillars(locale)),
    articles: (locale, { pillar, cursor, limit }) => settle(cachedBlogArticles(locale, pillar, cursor, limit)),
    article: (locale, slug) => settle(cachedBlogArticle(locale, slug)),
    sitemap: () => settle(cachedBlogSitemap()),
  },

  blogSocial: {
    viewer: async (slug, ctx) => {
      const r = await callWithBody(() => api.GET("/blog/articles/{slug}", { params: { path: { slug } }, headers: authHeaders(ctx), ...requestInit() }));
      return r.ok ? { ok: true, data: { liked: r.data.liked, likes_count: r.data.likes_count } } : r;
    },
    comments: (slug, cursor, ctx) =>
      callWithBody(() =>
        api.GET("/blog/articles/{slug}/comments", {
          params: { path: { slug }, query: cursor ? { cursor } : {} },
          headers: viewerHeaders(ctx),
          ...requestInit(),
        }),
      ),
    replies: (id, ctx) =>
      callWithBody(() => api.GET("/blog/comments/{id}/replies", { params: { path: { id } }, headers: viewerHeaders(ctx), ...requestInit() })),
    likeArticle: (slug, liked, ctx) => {
      const init = { params: { path: { slug } }, headers: authHeaders(ctx), ...requestInit() };
      return callWithBody(() => (liked ? api.PUT("/blog/articles/{slug}/like", init) : api.DELETE("/blog/articles/{slug}/like", init)));
    },
    likeComment: (id, liked, ctx) => {
      const init = { params: { path: { id } }, headers: authHeaders(ctx), ...requestInit() };
      return callWithBody(() => (liked ? api.PUT("/blog/comments/{id}/like", init) : api.DELETE("/blog/comments/{id}/like", init)));
    },
    createComment: (slug, input, ctx) =>
      callWithBody(() =>
        api.POST("/blog/articles/{slug}/comments", { params: { path: { slug } }, body: input, headers: authHeaders(ctx), ...requestInit() }),
      ),
    editComment: (id, body, ctx) =>
      callWithBody(() => api.PATCH("/blog/comments/{id}", { params: { path: { id } }, body: { body }, headers: authHeaders(ctx), ...requestInit() })),
    deleteComment: (id, ctx) =>
      done(call(() => api.DELETE("/blog/comments/{id}", { params: { path: { id } }, headers: authHeaders(ctx), ...requestInit() }))),
    reportComment: (id, reason, ctx) =>
      done(
        call(() =>
          api.POST("/blog/comments/{id}/report", { params: { path: { id } }, body: { reason }, headers: authHeaders(ctx), ...requestInit() }),
        ),
      ),
  },

  beta: {
    open: () => settle(cachedBetaOpen()),
    signup: async (input, ctx) => {
      const r = await call(() =>
        api.POST("/beta/testers", {
          body: input,
          headers: headers(ctx),
          ...requestInit(),
        }),
      );
      return r.ok ? { ok: true, data: null } : r;
    },
    confirm: async (token, ctx) => {
      const r = await call(() =>
        api.POST("/beta/testers/confirm", {
          body: { token },
          headers: headers(ctx),
          ...requestInit(),
        }),
      );
      return r.ok ? { ok: true, data: null } : r;
    },
    unsubscribe: async (token, ctx) => {
      const r = await call(() =>
        api.POST("/beta/testers/unsubscribe", {
          body: { token },
          headers: headers(ctx),
          ...requestInit(),
        }),
      );
      return r.ok ? { ok: true, data: null } : r;
    },
  },

  referral: {
    check: (code, ctx) => callWithBody(() => api.POST("/referral/check", { body: { code }, headers: headers(ctx), ...requestInit() })),
  },

  support: {
    createTicket: (input, idempotencyKey, ctx) =>
      callWithBody(() =>
        api.POST("/support/tickets", {
          body: input,
          params: { header: { "Idempotency-Key": idempotencyKey } },
          headers: headers(ctx),
          ...requestInit(),
        }),
      ),
  },

  accountDeletion: {
    request: async (email, captcha, ctx) => {
      const r = await call(() => api.POST("/account-deletion", { body: { email, captcha }, headers: headers(ctx), ...requestInit() }));
      return r.ok ? { ok: true, data: null } : r;
    },
    confirm: async (token, ctx) => {
      const r = await call(() => api.POST("/account-deletion/confirm", { body: { token }, headers: headers(ctx), ...requestInit() }));
      return r.ok ? { ok: true, data: null } : r;
    },
  },

  auth: {
    login: (email, password, ctx) =>
      callWithBody(() =>
        api.POST("/auth/login", { body: { email, password, device: { platform: "web" } }, headers: headers(ctx), ...requestInit() }),
      ),
    social: (provider, idToken, nonce, ctx) =>
      callWithBody(() =>
        api.POST("/auth/social", {
          body: { provider, id_token: idToken, ...(nonce ? { nonce } : {}), device: { platform: "web" } },
          headers: headers(ctx),
          ...requestInit(),
        }),
      ),
    refresh: (refresh, ctx) =>
      callWithBody(() => api.POST("/auth/refresh", { body: { refresh }, headers: headers(ctx), ...requestInit() })),
    logout: async (ctx) => {
      const r = await call(() => api.POST("/auth/logout", { body: {}, headers: authHeaders(ctx), ...requestInit() }));
      return r.ok ? { ok: true, data: null } : r;
    },
    verifyEmail: async (token, ctx) => {
      const r = await call(() => api.POST("/auth/email/verify", { body: { token }, headers: headers(ctx), ...requestInit() }));
      return r.ok ? { ok: true, data: null } : r;
    },
    resetPassword: async (token, password, ctx) => {
      const r = await call(() => api.POST("/auth/password/reset", { body: { token, password }, headers: headers(ctx), ...requestInit() }));
      return r.ok ? { ok: true, data: null } : r;
    },
    unsubscribeMarketing: async (token, ctx) => {
      const r = await call(() => api.POST("/marketing/unsubscribe", { body: { token }, headers: headers(ctx), ...requestInit() }));
      return r.ok ? { ok: true, data: null } : r;
    },
  },

  billing: {
    subscription: (ctx) => callWithBody(() => api.GET("/me/subscription", { headers: authHeaders(ctx), ...requestInit() })),
    payments: (cursor, ctx) =>
      callWithBody(() =>
        api.GET("/me/payments", { params: { query: cursor ? { cursor } : {} }, headers: authHeaders(ctx), ...requestInit() }),
      ),
    checkout: (input, idempotencyKey, ctx) =>
      callWithBody(() =>
        api.POST("/me/billing/checkout", {
          body: input,
          params: { header: { "Idempotency-Key": idempotencyKey } },
          headers: authHeaders(ctx),
          ...requestInit(),
        }),
      ),
    promoCheck: (input, ctx) =>
      callWithBody(() => api.POST("/me/billing/promo-check", { body: input, headers: authHeaders(ctx), ...requestInit() })),
    portal: (returnUrl, ctx) =>
      callWithBody(() =>
        api.POST("/me/billing/portal", { body: { return_url: returnUrl }, headers: authHeaders(ctx), ...requestInit() }),
      ),
  },
};

export default source;
