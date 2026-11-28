/**
 * STAMP ($STMP) — GitHub OAuth & EIP-712 Claim Voucher Worker (Cloudflare Workers, 0 TL free tier)
 *
 * Verifies:
 *  1. Caller authenticated with GitHub OAuth
 *  2. Target repo belongs to that GitHub user (owner.id === user.id)
 *  3. Repo is public, non-fork, non-archived, and has 5 <= stargazers_count <= 100
 *  4. Account age >= 30 days (basic anti-sybil)
 *
 * Then returns an EIP-712 signed voucher ready for StarClaim.claim() on Base Mainnet (8453).
 *
 * Required Cloudflare Secrets (`wrangler secret put ...`):
 *   GITHUB_CLIENT_ID
 *   GITHUB_CLIENT_SECRET
 *   VERIFIER_PRIVATE_KEY   (matches `StarClaim.verifier()` on Base)
 *   STAR_CLAIM_ADDRESS     (deployed StarClaim contract address)
 *   CHAIN_ID               ("8453" for Base Mainnet, "84532" for Base Sepolia)
 */

import { privateKeyToAccount } from "viem/accounts";

const MIN_STARS = 5;
const MAX_STARS = 100;
const MIN_ACCOUNT_AGE_DAYS = 30;
const VOUCHER_TTL_SECONDS = 900; // 15 minutes

const CLAIM_TYPES = {
  ClaimVoucher: [
    { name: "recipient", type: "address" },
    { name: "githubUserId", type: "uint256" },
    { name: "repoId", type: "uint256" },
    { name: "stars", type: "uint256" },
    { name: "deadline", type: "uint256" },
  ],
};

function json(data, status = 200, corsOrigin = "*") {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "access-control-allow-origin": corsOrigin,
      "access-control-allow-methods": "GET, POST, OPTIONS",
      "access-control-allow-headers": "content-type, authorization",
    },
  });
}

async function githubFetch(path, accessToken) {
  const res = await fetch(`https://api.github.com${path}`, {
    headers: {
      Authorization: `Bearer ${accessToken}`,
      Accept: "application/vnd.github+json",
      "User-Agent": "stamp-protocol-verifier/1.0",
    },
  });
  if (!res.ok) {
    throw new Error(`GitHub API ${path} returned ${res.status}`);
  }
  return res.json();
}

export default {
  async fetch(request, env) {
    const corsOrigin = env.CORS_ORIGIN || "*";
    if (request.method === "OPTIONS") {
      return json({ ok: true }, 204, corsOrigin);
    }

    const url = new URL(request.url);

    // 1. Exchange GitHub OAuth code for token
    if (url.pathname === "/api/github/exchange" && request.method === "POST") {
      const { code } = await request.json();
      if (!code) return json({ error: "Missing OAuth code" }, 400, corsOrigin);

      const tokenRes = await fetch("https://github.com/login/oauth/access_token", {
        method: "POST",
        headers: {
          "content-type": "application/json",
          accept: "application/json",
        },
        body: JSON.stringify({
          client_id: env.GITHUB_CLIENT_ID,
          client_secret: env.GITHUB_CLIENT_SECRET,
          code,
        }),
      });
      const tokenData = await tokenRes.json();
      if (!tokenData.access_token) {
        return json({ error: "GitHub OAuth failed" }, 401, corsOrigin);
      }

      const user = await githubFetch("/user", tokenData.access_token);
      const repos = await githubFetch("/user/repos?type=owner&per_page=100&sort=updated", tokenData.access_token);

      const eligibleRepos = repos
        .filter(
          (r) =>
            !r.private &&
            !r.fork &&
            !r.archived &&
            r.stargazers_count >= MIN_STARS &&
            r.stargazers_count <= MAX_STARS
        )
        .map((r) => ({
          id: r.id,
          full_name: r.full_name,
          description: r.description,
          stars: r.stargazers_count,
          allocation_stmp: r.stargazers_count,
          html_url: r.html_url,
        }));

      return json(
        {
          access_token: tokenData.access_token,
          user: { id: user.id, login: user.login, avatar_url: user.avatar_url },
          eligibleRepos,
        },
        200,
        corsOrigin
      );
    }

    // 2. Verify repo ownership & sign EIP-712 claim voucher
    if (url.pathname === "/api/voucher" && request.method === "POST") {
      const auth = request.headers.get("authorization") || "";
      const accessToken = auth.replace(/^Bearer\s+/i, "").trim();
      if (!accessToken) return json({ error: "Missing GitHub access token" }, 401, corsOrigin);

      const { recipient, repoFullName } = await request.json();
      if (!recipient || !/^0x[a-fA-F0-9]{40}$/.test(recipient)) {
        return json({ error: "Invalid EVM recipient address" }, 400, corsOrigin);
      }
      if (!repoFullName || !/^[^/]+\/[^/]+$/.test(repoFullName)) {
        return json({ error: "Invalid repoFullName (expected owner/repo)" }, 400, corsOrigin);
      }

      const [user, repo] = await Promise.all([
        githubFetch("/user", accessToken),
        githubFetch(`/repos/${repoFullName}`, accessToken),
      ]);

      const ageDays = (Date.now() - Date.parse(user.created_at)) / 86_400_000;
      if (ageDays < MIN_ACCOUNT_AGE_DAYS) {
        return json({ error: `GitHub account must be at least ${MIN_ACCOUNT_AGE_DAYS} days old` }, 403, corsOrigin);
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

      const deadline = BigInt(Math.floor(Date.now() / 1000) + VOUCHER_TTL_SECONDS);
      const chainId = Number(env.CHAIN_ID || "8453");
      const account = privateKeyToAccount(env.VERIFIER_PRIVATE_KEY);

      const message = {
        recipient,
        githubUserId: BigInt(user.id),
        repoId: BigInt(repo.id),
        stars: BigInt(repo.stargazers_count),
        deadline,
      };

      const signature = await account.signTypedData({
        domain: {
          name: "STAMP StarClaim",
          version: "1",
          chainId,
          verifyingContract: env.STAR_CLAIM_ADDRESS,
        },
        types: CLAIM_TYPES,
        primaryType: "ClaimVoucher",
        message,
      });

      return json(
        {
          chainId,
          starClaimAddress: env.STAR_CLAIM_ADDRESS,
          voucher: {
            recipient,
            githubUserId: user.id,
            repoId: repo.id,
            repoFullName: repo.full_name,
            stars: repo.stargazers_count,
            amountStmp: repo.stargazers_count,
            deadline: Number(deadline),
            signature,
          },
        },
        200,
        corsOrigin
      );
    }

    return json({ name: "STAMP ($STMP) Verifier API", rule: "1 Star = 1 STMP (5–100 stars)" }, 200, corsOrigin);
  },
};
