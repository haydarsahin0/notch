/**
 * NOTCH ($NTCH) — GitHub OAuth Verifier, 1-Time EIP-712 Claim Signer & Live README SVG Badge Worker
 * Deployed on Cloudflare Workers (0 TL free tier) at https://api.notchprotocol.org
 *
 * Endpoints:
 *   GET  /api/config                           -> Public config (GitHub Client ID, vault, verifier address)
 *   GET  /api/github/login                     -> Redirects user to GitHub OAuth authorize page
 *   POST /api/github/exchange                  -> Exchanges OAuth code, checks <1000 max stars & on-chain 1-time status
 *   POST /api/voucher                          -> Verifies eligibility on Base Mainnet & signs EIP-712 ClaimVoucher
 *   GET  /badge/:owner/:repo.svg[?stars=&theme=] -> Live archival SVG badge (light or dark)
 *
 * Required Cloudflare Worker Secrets (wrangler secret put):
 *   GITHUB_CLIENT_ID
 *   GITHUB_CLIENT_SECRET
 *   VERIFIER_PRIVATE_KEY      (fresh 0x... private key with 0 ETH; set via BuilderGiftVault.setVerifier)
 */

import { privateKeyToAccount } from "viem/accounts";

const MIN_STARS = 5;
const MAX_STARS = 100;
const MAX_AUTHOR_REPO_STARS = 1000;
const MIN_ACCOUNT_AGE_DAYS = 30;
const VOUCHER_TTL_SECONDS = 900;

const DEFAULT_VAULT = "0xa9af4c22e4ecdf6caee7be61aabd250c9d956314";
const DEFAULT_SITE_URL = "https://notchprotocol.org";
const BASE_RPCS = [
  "https://base-rpc.publicnode.com",
  "https://base.api.onfinality.io/public",
  "https://base.llamarpc.com",
];

// Verified keccak256 4-byte selectors for BuilderGiftVault.sol
const SEL_REPO_NOTCHED = "0x5a4a117f"; // repoNotched(uint256)
const SEL_USER_CLAIM_COUNT = "0xe828998b"; // userClaimCount(uint256)
const SEL_CLAIM = "0x988f13a5"; // claim(uint256,uint256,uint256,uint256,bytes)
const SEL_VERIFIER = "0x2b7ac3f3"; // verifier()
const SEL_OWNER = "0x8da5cb5b"; // owner()

// In-isolate guard against rapid double-click / multi-tab race for two different repos
const pendingUserClaims = new Map();

const CLAIM_TYPES = {
  ClaimVoucher: [
    { name: "recipient", type: "address" },
    { name: "githubUserId", type: "uint256" },
    { name: "repoId", type: "uint256" },
    { name: "stars", type: "uint256" },
    { name: "deadline", type: "uint256" },
  ],
};

function corsHeaders(corsOrigin) {
  return {
    "access-control-allow-origin": corsOrigin,
    "access-control-allow-methods": "GET, POST, OPTIONS",
    "access-control-allow-headers": "content-type, authorization",
    "access-control-max-age": "86400",
    vary: "Origin",
  };
}

function json(data, status = 200, corsOrigin = "*") {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      ...corsHeaders(corsOrigin),
    },
  });
}

function escapeXml(str) {
  return String(str).replace(/[<>&'"]/g, (c) => ({ "<": "&lt;", ">": "&gt;", "&": "&amp;", "'": "&apos;", '"': "&quot;" }[c]));
}

function padUint256(n) {
  return BigInt(n).toString(16).padStart(64, "0");
}

function encodeClaimCalldata(githubUserId, repoId, stars, deadline, signatureHex) {
  const sigClean = signatureHex.replace(/^0x/i, "").toLowerCase();
  const sigByteLen = sigClean.length / 2;
  const sigPadded = sigClean.padEnd(Math.ceil(sigClean.length / 64) * 64, "0");
  // Static slots: 4 uint256 + 1 dynamic bytes offset (5 * 32 = 160 = 0xa0)
  return (
    SEL_CLAIM +
    padUint256(githubUserId) +
    padUint256(repoId) +
    padUint256(stars) +
    padUint256(deadline) +
    padUint256(160) +
    padUint256(sigByteLen) +
    sigPadded
  );
}

async function baseRpcCall(method, params) {
  for (const rpc of BASE_RPCS) {
    try {
      const res = await fetch(rpc, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params }),
      });
      if (!res.ok) continue;
      const data = await res.json();
      if (!data.error && data.result !== undefined) return data.result;
    } catch (_) {}
  }
  throw new Error("Base Mainnet RPC unavailable");
}

async function simulateBaseClaim(from, to, data) {
  let lastNetErr = null;
  for (const rpc of BASE_RPCS) {
    try {
      const res = await fetch(rpc, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          jsonrpc: "2.0",
          id: 1,
          method: "eth_call",
          params: [{ from, to, data }, "latest"],
        }),
      });
      if (!res.ok) continue;
      const out = await res.json();
      if (out.error) {
        return { ok: false, reason: out.error.message || "On-chain claim simulation reverted" };
      }
      return { ok: true };
    } catch (err) {
      lastNetErr = err;
    }
  }
  throw lastNetErr || new Error("Base Mainnet RPC unavailable during claim simulation");
}

async function getOnChainAddress(vaultAddr, selector) {
  const res = await baseRpcCall("eth_call", [{ to: vaultAddr, data: selector }, "latest"]);
  if (!res || res.length < 42) return null;
  return ("0x" + res.slice(-40)).toLowerCase();
}

async function getUserClaimCount(vaultAddr, githubUserId) {
  const res = await baseRpcCall("eth_call", [
    { to: vaultAddr, data: SEL_USER_CLAIM_COUNT + padUint256(githubUserId) },
    "latest",
  ]);
  return Number(BigInt(res || "0x0"));
}

async function isRepoNotched(vaultAddr, repoId) {
  const res = await baseRpcCall("eth_call", [
    { to: vaultAddr, data: SEL_REPO_NOTCHED + padUint256(repoId) },
    "latest",
  ]);
  return BigInt(res || "0x0") !== 0n;
}

function renderNotchBadgeSvg(starsLabel, theme = "light") {
  const dark = theme === "dark";
  const s = escapeXml(String(starsLabel));
  const isNum = /^\d+$/.test(s);
  const subVal = isNum ? `${s} $NTCH` : "$NTCH";

  const frameBg = dark ? "#141311" : "#F3EDE2";
  const frameStroke = dark ? "#38342E" : "#D6CCBC";
  const monoFill = dark ? "#F3EDE2" : "#191512";
  const textMain = dark ? "#191512" : "#F3EDE2";
  const textMuted = dark ? "#685E54" : "#B8B0A4";
  const accent = dark ? "#C92F26" : "#B3261E";
  const starAccent = dark ? "#C92F26" : "#E0473D";

  const bigSize = s.length >= 3 ? 40 : 48;
  const subSize = subVal.length >= 9 ? 16 : 18;

  return `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="104" height="104" viewBox="28 28 200 200" role="img" aria-label="NOTCH ★${s} · ${subVal}">
  <rect x="30" y="30" width="196" height="196" rx="14" fill="${frameBg}" stroke="${frameStroke}" stroke-width="3"/>
  <path d="M52 52 H204 V104 L168 128 L204 152 V170 H170 V204 H52 Z" fill="${monoFill}"/>
  <rect x="178" y="178" width="26" height="26" fill="${accent}"/>
  <text x="112" y="88" fill="${textMuted}" font-family="ui-monospace,SFMono-Regular,Menlo,Consolas,monospace" font-size="14" font-weight="800" text-anchor="middle" letter-spacing="3">NOTCH</text>
  <text x="110" y="142" font-family="-apple-system,BlinkMacSystemFont,'Segoe UI',Helvetica,Arial,sans-serif" font-size="${bigSize}" font-weight="900" text-anchor="middle" letter-spacing="-1.5">${isNum ? `<tspan fill="${starAccent}">★</tspan><tspan fill="${textMain}">${s}</tspan>` : `<tspan fill="${textMain}">${s}</tspan>`}</text>
  <text x="112" y="176" fill="${textMain}" font-family="ui-monospace,SFMono-Regular,Menlo,Consolas,monospace" font-size="${subSize}" font-weight="800" text-anchor="middle" letter-spacing="0.6">${subVal}</text>
</svg>`;
}

async function githubFetch(path, accessToken) {
  const headers = {
    Accept: "application/vnd.github+json",
    "User-Agent": "notch-protocol-verifier/2.0",
  };
  if (accessToken) headers.Authorization = `Bearer ${accessToken}`;
  const res = await fetch(`https://api.github.com${path}`, { headers });
  if (!res.ok) throw new Error(`GitHub API ${path} returned ${res.status}`);
  return res.json();
}

async function fetchAllOwnedRepos(accessToken) {
  const all = [];
  for (let page = 1; page <= 3; page++) {
    const batch = await githubFetch(`/user/repos?type=owner&per_page=100&sort=updated&page=${page}`, accessToken);
    if (!Array.isArray(batch) || batch.length === 0) break;
    all.push(...batch);
    if (batch.length < 100) break;
  }
  return all;
}

export default {
  async fetch(request, env) {
    const reqOrigin = request.headers.get("origin") || "";
    const allowedOrigins = new Set([
      (env.CORS_ORIGIN || DEFAULT_SITE_URL).replace(/\/$/, ""),
      "https://notchprotocol.org",
      "https://www.notchprotocol.org",
    ]);
    const corsOrigin = allowedOrigins.has(reqOrigin)
      ? reqOrigin
      : (env.CORS_ORIGIN || "*");

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders(corsOrigin) });
    }

    const url = new URL(request.url);
    const vaultAddress = (env.BUILDER_GIFT_VAULT_ADDRESS || DEFAULT_VAULT).toLowerCase();
    const siteUrl = (env.SITE_URL || DEFAULT_SITE_URL).replace(/\/$/, "");
    const chainId = Number(env.CHAIN_ID || "8453");

    // 0. Live GitHub README SVG Badge: /badge/:owner/:repo.svg[?stars=38&theme=dark|light]
    const badgeMatch = url.pathname.match(/^\/badge\/([^/]+)\/([^/]+?)(?:\.svg)?$/);
    if (badgeMatch && request.method === "GET") {
      const [, owner, repo] = badgeMatch;
      const theme = url.searchParams.get("theme") === "dark" ? "dark" : "light";
      let stars = url.searchParams.get("stars");
      if (!stars || !/^\d{1,3}$/.test(stars)) {
        try {
          const data = await githubFetch(`/repos/${owner}/${repo}`, env.GITHUB_PUBLIC_TOKEN);
          stars = String(data.stargazers_count ?? 5);
        } catch {
          stars = "EARLY";
        }
      }
      return new Response(renderNotchBadgeSvg(stars, theme), {
        status: 200,
        headers: {
          "content-type": "image/svg+xml; charset=utf-8",
          "cache-control": "public, max-age=1800",
          "access-control-allow-origin": "*",
        },
      });
    }

    const ghClientId = (env.GITHUB_CLIENT_ID || "").trim();
    const ghClientSecret = (env.GITHUB_CLIENT_SECRET || "").trim();
    const rawVerifierPk = (env.VERIFIER_PRIVATE_KEY || "").trim();
    const verifierPk = rawVerifierPk ? (rawVerifierPk.startsWith("0x") ? rawVerifierPk : `0x${rawVerifierPk}`) : "";

    // 1. Public Config & Health (includes live on-chain verifier match check)
    if (url.pathname === "/api/config" && request.method === "GET") {
      let verifierAddress = null;
      let verifierStatus = "missing_VERIFIER_PRIVATE_KEY_secret";
      if (verifierPk) {
        if (!/^0x[0-9a-fA-F]{64}$/.test(verifierPk)) {
          verifierStatus = `invalid_key_length_${verifierPk.length}_expected_66`;
        } else {
          try {
            verifierAddress = privateKeyToAccount(verifierPk).address;
            verifierStatus = "ok";
          } catch (err) {
            verifierStatus = `signer_error_${err?.name || "unknown"}`;
          }
        }
      }
      let onChainVerifier = null;
      try {
        onChainVerifier = await getOnChainAddress(vaultAddress, SEL_VERIFIER);
      } catch (_) {}
      const verifierMatchesOnChain = Boolean(
        verifierAddress && onChainVerifier && verifierAddress.toLowerCase() === onChainVerifier.toLowerCase()
      );
      return json(
        {
          ready: Boolean(ghClientId && ghClientSecret && verifierAddress && (onChainVerifier ? verifierMatchesOnChain : true)),
          githubClientId: ghClientId || null,
          vaultAddress,
          verifierAddress,
          onChainVerifier,
          verifierMatchesOnChain,
          verifierStatus,
          chainId,
          rules: {
            minStars: MIN_STARS,
            maxStars: MAX_STARS,
            maxAuthorRepoStars: MAX_AUTHOR_REPO_STARS,
            oneTimePerGithubUser: true,
            minAccountAgeDays: MIN_ACCOUNT_AGE_DAYS,
          },
        },
        200,
        corsOrigin
      );
    }

    // 2. GitHub OAuth Login Redirect
    if (url.pathname === "/api/github/login" && request.method === "GET") {
      if (!ghClientId) {
        return json({ error: "GITHUB_CLIENT_ID is not configured on Worker" }, 503, corsOrigin);
      }
      const redirectUri = `${siteUrl}/`;
      const state = crypto.randomUUID();
      const ghAuth = new URL("https://github.com/login/oauth/authorize");
      ghAuth.searchParams.set("client_id", ghClientId);
      ghAuth.searchParams.set("redirect_uri", redirectUri);
      ghAuth.searchParams.set("scope", "read:user");
      ghAuth.searchParams.set("state", state);
      return Response.redirect(ghAuth.toString(), 302);
    }

    // 3. Exchange GitHub OAuth code -> return user, account checks & eligible 5–100★ repos
    if (url.pathname === "/api/github/exchange" && request.method === "POST") {
      try {
        const { code } = await request.json();
        if (!code) return json({ error: "Missing OAuth code" }, 400, corsOrigin);

        const tokenRes = await fetch("https://github.com/login/oauth/access_token", {
          method: "POST",
          headers: { "content-type": "application/json", accept: "application/json" },
          body: JSON.stringify({
            client_id: ghClientId,
            client_secret: ghClientSecret,
            code,
            redirect_uri: `${siteUrl}/`,
          }),
        });
        const tokenData = await tokenRes.json();
        if (!tokenData.access_token) {
          return json({ error: tokenData.error_description || "GitHub OAuth failed" }, 401, corsOrigin);
        }

        const [user, repos] = await Promise.all([
          githubFetch("/user", tokenData.access_token),
          fetchAllOwnedRepos(tokenData.access_token),
        ]);

        const nonForks = repos.filter((r) => !r.private && !r.fork);
        const maxAuthorStars = nonForks.reduce((mx, r) => Math.max(mx, r.stargazers_count || 0), 0);
        const ageDays = Math.floor((Date.now() - Date.parse(user.created_at)) / 86_400_000);
        const userClaims = await getUserClaimCount(vaultAddress, user.id);

        const candidates = nonForks.filter(
          (r) => !r.archived && r.stargazers_count >= MIN_STARS && r.stargazers_count <= MAX_STARS
        );

        const eligibleRepos = await Promise.all(
          candidates.map(async (r) => ({
            id: r.id,
            full_name: r.full_name,
            description: r.description || "",
            stars: r.stargazers_count,
            allocation_ntch: r.stargazers_count,
            html_url: r.html_url,
            already_notched: await isRepoNotched(vaultAddress, r.id),
            badge_markdown: `[![Notched at ★${r.stargazers_count}](${url.origin}/badge/${r.full_name}.svg?stars=${r.stargazers_count})](https://notchprotocol.org)`,
          }))
        );

        return json(
          {
            access_token: tokenData.access_token,
            user: {
              id: user.id,
              login: user.login,
              avatar_url: user.avatar_url,
              accountAgeDays: ageDays,
              maxAuthorStars,
              userClaimCount: userClaims,
            },
            checks: {
              ageOk: ageDays >= MIN_ACCOUNT_AGE_DAYS,
              under1000MaxStars: maxAuthorStars < MAX_AUTHOR_REPO_STARS,
              oneTimeAvailable: userClaims === 0,
            },
            eligibleRepos,
          },
          200,
          corsOrigin
        );
      } catch (err) {
        return json({ error: err.message || "OAuth exchange error" }, 500, corsOrigin);
      }
    }

    // 4. Verify ownership, strict 1-time rule, <1000 max stars, EIP-712 sign & live EVM eth_call simulate
    if (url.pathname === "/api/voucher" && request.method === "POST") {
      try {
        const auth = request.headers.get("authorization") || "";
        const accessToken = auth.replace(/^Bearer\s+/i, "").trim();
        if (!accessToken) return json({ error: "Missing GitHub access token" }, 401, corsOrigin);

        const { recipient, repoFullName } = await request.json();
        if (!recipient || !/^0x[a-fA-F0-9]{40}$/.test(recipient)) {
          return json({ error: "Invalid Base wallet address (expected 0x...)" }, 400, corsOrigin);
        }
        if (!repoFullName || !/^[^/]+\/[^/]+$/.test(repoFullName)) {
          return json({ error: "Invalid repoFullName (expected owner/repo)" }, 400, corsOrigin);
        }

        const [user, allRepos, repo] = await Promise.all([
          githubFetch("/user", accessToken),
          fetchAllOwnedRepos(accessToken),
          githubFetch(`/repos/${repoFullName}`, accessToken),
        ]);

        const ageDays = (Date.now() - Date.parse(user.created_at)) / 86_400_000;
        if (ageDays < MIN_ACCOUNT_AGE_DAYS) {
          return json({ error: `GitHub account must be at least ${MIN_ACCOUNT_AGE_DAYS} days old` }, 403, corsOrigin);
        }

        const maxAuthorStars = allRepos
          .filter((r) => !r.private && !r.fork)
          .reduce((mx, r) => Math.max(mx, r.stargazers_count || 0), 0);
        if (maxAuthorStars >= MAX_AUTHOR_REPO_STARS) {
          return json(
            { error: `NOTCH is reserved for early indie builders with no repository above ${MAX_AUTHOR_REPO_STARS} stars (found ${maxAuthorStars}★)` },
            403,
            corsOrigin
          );
        }

        if (repo.owner?.id !== user.id) {
          return json({ error: "You must be the direct owner of this repository" }, 403, corsOrigin);
        }
        if (repo.private || repo.fork || repo.archived) {
          return json({ error: "Repository must be public, original (non-fork), and active" }, 403, corsOrigin);
        }
        if (repo.stargazers_count < MIN_STARS || repo.stargazers_count > MAX_STARS) {
          return json(
            { error: `Repository stars (${repo.stargazers_count}) must be between ${MIN_STARS} and ${MAX_STARS}` },
            403,
            corsOrigin
          );
        }

        // Strict 1-time per GitHub user AND 1-time per repo checked live on Base Mainnet
        const [userClaims, notched, vaultOwner, onChainVerifier] = await Promise.all([
          getUserClaimCount(vaultAddress, user.id),
          isRepoNotched(vaultAddress, repo.id),
          getOnChainAddress(vaultAddress, SEL_OWNER),
          getOnChainAddress(vaultAddress, SEL_VERIFIER),
        ]);
        if (userClaims > 0) {
          return json({ error: "This GitHub account has already claimed its one-time NOTCH allocation" }, 409, corsOrigin);
        }
        if (notched) {
          return json({ error: "This repository has already been notched on Base Mainnet" }, 409, corsOrigin);
        }

        const nowSec = Math.floor(Date.now() / 1000);
        const pending = pendingUserClaims.get(user.id);
        if (pending && pending.expiresAt > nowSec && pending.repoId !== repo.id) {
          return json(
            { error: "A one-time claim voucher is already active for another repository on this GitHub account. Wait for it to expire or complete that claim." },
            409,
            corsOrigin
          );
        }

        if (!verifierPk) {
          return json({ error: "VERIFIER_PRIVATE_KEY is not configured yet" }, 503, corsOrigin);
        }

        const account = privateKeyToAccount(verifierPk);
        const recipientLower = recipient.toLowerCase();
        if (
          (vaultOwner && recipientLower === vaultOwner) ||
          recipientLower === account.address.toLowerCase() ||
          (onChainVerifier && recipientLower === onChainVerifier)
        ) {
          return json(
            { error: "The protocol founder or verifier wallet cannot self-claim from BuilderGiftVault (enforced on-chain)." },
            403,
            corsOrigin
          );
        }

        if (onChainVerifier && account.address.toLowerCase() !== onChainVerifier) {
          return json(
            { error: "Worker verifier key does not match BuilderGiftVault.verifier() on Base Mainnet." },
            503,
            corsOrigin
          );
        }

        const deadline = BigInt(nowSec + VOUCHER_TTL_SECONDS);

        const signature = await account.signTypedData({
          domain: {
            name: "NOTCH BuilderGiftVault",
            version: "1",
            chainId,
            verifyingContract: vaultAddress,
          },
          types: CLAIM_TYPES,
          primaryType: "ClaimVoucher",
          message: {
            recipient,
            githubUserId: BigInt(user.id),
            repoId: BigInt(repo.id),
            stars: BigInt(repo.stargazers_count),
            deadline,
          },
        });

        const calldata = encodeClaimCalldata(user.id, repo.id, repo.stargazers_count, deadline, signature);

        // Pre-flight Base Mainnet EVM simulation: proves signature, recipient, bounds & vault balance will succeed!
        const sim = await simulateBaseClaim(recipient, vaultAddress, calldata);
        if (!sim.ok) {
          return json(
            { error: `On-chain claim check rejected: ${sim.reason}` },
            409,
            corsOrigin
          );
        }

        pendingUserClaims.set(user.id, { repoId: repo.id, expiresAt: nowSec + VOUCHER_TTL_SECONDS });

        return json(
          {
            chainId,
            builderGiftVaultAddress: vaultAddress,
            calldata,
            simulatedOnBase: true,
            voucher: {
              recipient,
              githubUserId: user.id,
              repoId: repo.id,
              repoFullName: repo.full_name,
              stars: repo.stargazers_count,
              amountNtch: repo.stargazers_count,
              deadline: Number(deadline),
              signature,
            },
            badgeMarkdown: `[![Notched at ★${repo.stargazers_count}](${url.origin}/badge/${repo.full_name}.svg?stars=${repo.stargazers_count})](https://notchprotocol.org)`,
          },
          200,
          corsOrigin
        );
      } catch (err) {
        return json({ error: err.message || "Voucher signing failed" }, 500, corsOrigin);
      }
    }

    return json(
      {
        name: "NOTCH ($NTCH) Verifier & Badge API",
        site: siteUrl,
        vault: vaultAddress,
        rule: "1 Star = 1 NTCH (5–100 stars · <1000 max author stars · 1 claim per GitHub account)",
      },
      200,
      corsOrigin
    );
  },
};
