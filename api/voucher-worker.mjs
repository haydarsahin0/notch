/**
 * NOTCH ($NTCH) — GitHub OAuth Verifier, EIP-712 Voucher Signer & Live README SVG Badge Worker
 * (Cloudflare Workers, 0 TL free tier)
 *
 * Endpoints:
 *   GET  /badge/:owner/:repo.svg[?stars=38]  -> Live archival-ledger GitHub README SVG badge
 *   POST /api/github/exchange                -> GitHub OAuth code exchange + eligible 5–100★ repos
 *   POST /api/voucher                        -> EIP-712 ClaimVoucher signature for BuilderGiftVault
 */

import { privateKeyToAccount } from "viem/accounts";

const MIN_STARS = 5;
const MAX_STARS = 100;
const MIN_ACCOUNT_AGE_DAYS = 30;
const VOUCHER_TTL_SECONDS = 900;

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

function escapeXml(str) {
  return String(str).replace(/[<>&'"]/g, (c) => ({ "<": "&lt;", ">": "&gt;", "&": "&amp;", "'": "&apos;", '"': "&quot;" }[c]));
}

function renderNotchBadgeSvg(starsLabel) {
  const rightText = `NOTCHED AT ★${escapeXml(starsLabel)} · ${escapeXml(starsLabel)} $NTCH`;
  const rightWidth = Math.max(176, rightText.length * 7.2 + 22);
  const leftWidth = 74;
  const totalWidth = Math.round(leftWidth + rightWidth);

  return `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="${totalWidth}" height="28" viewBox="0 0 ${totalWidth} 28" role="img" aria-label="NOTCH ${rightText}">
  <rect x="1" y="1" width="${totalWidth - 2}" height="26" fill="#F3EDE2" stroke="#191512" stroke-width="2"/>
  <rect x="1" y="1" width="${leftWidth}" height="26" fill="#191512"/>
  <polygon points="${leftWidth},10 ${leftWidth + 5},14 ${leftWidth},18" fill="#B3261E"/>
  <text x="${leftWidth / 2}" y="18" fill="#F3EDE2" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="11" font-weight="800" text-anchor="middle" letter-spacing="1.2">NOTCH</text>
  <text x="${leftWidth + rightWidth / 2 + 2}" y="18" fill="#B3261E" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="11" font-weight="800" text-anchor="middle" letter-spacing="0.5">${rightText}</text>
</svg>`;
}

async function githubFetch(path, accessToken) {
  const headers = {
    Accept: "application/vnd.github+json",
    "User-Agent": "notch-protocol-verifier/1.0",
  };
  if (accessToken) headers.Authorization = `Bearer ${accessToken}`;
  const res = await fetch(`https://api.github.com${path}`, { headers });
  if (!res.ok) throw new Error(`GitHub API ${path} returned ${res.status}`);
  return res.json();
}

export default {
  async fetch(request, env) {
    const corsOrigin = env.CORS_ORIGIN || "*";
    if (request.method === "OPTIONS") return json({ ok: true }, 204, corsOrigin);

    const url = new URL(request.url);

    // 0. Live GitHub README SVG Badge: /badge/:owner/:repo.svg[?stars=38]
    const badgeMatch = url.pathname.match(/^\/badge\/([^/]+)\/([^/]+?)(?:\.svg)?$/);
    if (badgeMatch && request.method === "GET") {
      const [, owner, repo] = badgeMatch;
      let stars = url.searchParams.get("stars");
      if (!stars || !/^\d{1,3}$/.test(stars)) {
        try {
          const data = await githubFetch(`/repos/${owner}/${repo}`, env.GITHUB_PUBLIC_TOKEN);
          stars = String(data.stargazers_count ?? 5);
        } catch {
          stars = "EARLY";
        }
      }
      return new Response(renderNotchBadgeSvg(stars), {
        status: 200,
        headers: {
          "content-type": "image/svg+xml; charset=utf-8",
          "cache-control": "public, max-age=1800",
          "access-control-allow-origin": "*",
        },
      });
    }

    // 1. Exchange GitHub OAuth code
    if (url.pathname === "/api/github/exchange" && request.method === "POST") {
      const { code } = await request.json();
      if (!code) return json({ error: "Missing OAuth code" }, 400, corsOrigin);

      const tokenRes = await fetch("https://github.com/login/oauth/access_token", {
        method: "POST",
        headers: { "content-type": "application/json", accept: "application/json" },
        body: JSON.stringify({
          client_id: env.GITHUB_CLIENT_ID,
          client_secret: env.GITHUB_CLIENT_SECRET,
          code,
        }),
      });
      const tokenData = await tokenRes.json();
      if (!tokenData.access_token) return json({ error: "GitHub OAuth failed" }, 401, corsOrigin);

      const user = await githubFetch("/user", tokenData.access_token);
      const repos = await githubFetch("/user/repos?type=owner&per_page=100&sort=updated", tokenData.access_token);

      const eligibleRepos = repos
        .filter((r) => !r.private && !r.fork && !r.archived && r.stargazers_count >= MIN_STARS && r.stargazers_count <= MAX_STARS)
        .map((r) => ({
          id: r.id,
          full_name: r.full_name,
          description: r.description,
          stars: r.stargazers_count,
          allocation_ntch: r.stargazers_count,
          html_url: r.html_url,
          badge_markdown: `[![Notched at ★${r.stargazers_count}](${url.origin}/badge/${r.full_name}.svg?stars=${r.stargazers_count})](https://github.com/haydarsahin0/notch)`,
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

    // 2. Verify repo ownership & sign EIP-712 ClaimVoucher for BuilderGiftVault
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

      const signature = await account.signTypedData({
        domain: {
          name: "NOTCH BuilderGiftVault",
          version: "1",
          chainId,
          verifyingContract: env.BUILDER_GIFT_VAULT_ADDRESS,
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

      return json(
        {
          chainId,
          builderGiftVaultAddress: env.BUILDER_GIFT_VAULT_ADDRESS,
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
          badgeMarkdown: `[![Notched at ★${repo.stargazers_count}](${url.origin}/badge/${repo.full_name}.svg?stars=${repo.stargazers_count})](https://github.com/haydarsahin0/notch)`,
        },
        200,
        corsOrigin
      );
    }

    return json({ name: "NOTCH ($NTCH) Verifier & Badge API", rule: "1 Star = 1 NTCH (5–100 stars)" }, 200, corsOrigin);
  },
};
