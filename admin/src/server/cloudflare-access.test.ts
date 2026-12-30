import { beforeAll, beforeEach, describe, expect, it } from "vitest";

import { resetAccessKeys, verifyAccessToken } from "./cloudflare-access";

const config = { teamDomain: "omeo.cloudflareaccess.com", audience: "a".repeat(64) };
const NOW = Date.UTC(2026, 11, 30, 12);
let privateKey: CryptoKey;
let publicJwk: JsonWebKey;

function b64url(bytes: Uint8Array | string): string {
  const raw = typeof bytes === "string" ? new TextEncoder().encode(bytes) : bytes;
  return btoa(String.fromCharCode(...raw))
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

async function sign(payload: Record<string, unknown>, kid = "k1", key = privateKey): Promise<string> {
  const head = `${b64url(JSON.stringify({ alg: "RS256", kid }))}.${b64url(JSON.stringify(payload))}`;
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(head));
  return `${head}.${b64url(new Uint8Array(signature))}`;
}

const valid = () => ({
  aud: [config.audience],
  iss: `https://${config.teamDomain}`,
  exp: NOW / 1000 + 600,
  email: "equipe@example.com",
});

let fetched = 0;
const fetchKeys = async () => {
  fetched++;
  return { keys: [{ ...publicJwk, kid: "k1" }] };
};

beforeAll(async () => {
  const pair = await crypto.subtle.generateKey(
    { name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" },
    true,
    ["sign", "verify"],
  );
  privateKey = pair.privateKey;
  publicJwk = await crypto.subtle.exportKey("jwk", pair.publicKey);
});

beforeEach(() => {
  resetAccessKeys();
  fetched = 0;
});

describe("verifyAccessToken", () => {
  it("accepte un jeton signé, destiné à l'application et en cours de validité", async () => {
    expect(await verifyAccessToken(await sign(valid()), config, { fetchKeys, now: NOW })).toBe(true);
  });

  it("refuse l'absence de jeton ou un jeton mal formé", async () => {
    for (const token of [null, "", "abc", "a.b.c"]) {
      expect(await verifyAccessToken(token, config, { fetchKeys, now: NOW })).toBe(false);
    }
  });

  it("refuse une autre application, un autre émetteur ou un jeton expiré", async () => {
    for (const change of [
      { aud: ["b".repeat(64)] },
      { iss: "https://pirate.cloudflareaccess.com" },
      { exp: NOW / 1000 - 120 },
    ]) {
      const token = await sign({ ...valid(), ...change });
      expect(await verifyAccessToken(token, config, { fetchKeys, now: NOW })).toBe(false);
    }
  });

  it("refuse une signature d'une autre clé ou un contenu modifié", async () => {
    const other = await crypto.subtle.generateKey(
      { name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" },
      true,
      ["sign"],
    );
    expect(await verifyAccessToken(await sign(valid(), "k1", other.privateKey), config, { fetchKeys, now: NOW })).toBe(
      false,
    );
    const [h, , s] = (await sign(valid())).split(".");
    const forged = `${h}.${b64url(JSON.stringify({ ...valid(), email: "pirate@example.com" }))}.${s}`;
    expect(await verifyAccessToken(forged, config, { fetchKeys, now: NOW })).toBe(false);
  });

  it("garde les clés en cache et limite les rechargements sur kid inconnu", async () => {
    await verifyAccessToken(await sign(valid()), config, { fetchKeys, now: NOW });
    await verifyAccessToken(await sign(valid()), config, { fetchKeys, now: NOW + 1000 });
    for (let i = 0; i < 5; i++) {
      await verifyAccessToken(await sign(valid(), `inconnu-${i}`), config, { fetchKeys, now: NOW + 2000 });
    }
    expect(fetched).toBe(1);
  });

  it("refuse quand les clés sont injoignables", async () => {
    const down = async () => Promise.reject(new Error("réseau"));
    expect(await verifyAccessToken(await sign(valid()), config, { fetchKeys: down, now: NOW })).toBe(false);
  });
});
