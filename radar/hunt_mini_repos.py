#!/usr/bin/env python3
"""
hunt_mini_repos.py — 0 TL GitHub 5–100 star indie builder finder for STAMP ($STMP).

Finds active, original repositories built by individual developers with 5 to 100 stars
(pushed in the last 14 days), computes their exact 1 Star = 1 STMP gift allocation,
and generates warm, personal (non-spam) outreach notes.

Uses authenticated `gh` CLI (0 TL).
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "radar" / "out"

EXCLUDE = re.compile(
    r"\b("
    r"awesome|dotfiles|config|vimrc|nvim|neovim|homework|assignment|leetcode|"
    r"tutorial|course|bootcamp|test-repo|hello-world|demo-only|template|starter|"
    r"hack|crack|cheat|bypass|botnet|airdrop-bot|pumpfun"
    r")\b",
    re.IGNORECASE,
)


def gh_api(endpoint: str, params: dict[str, str] | None = None) -> dict:
    cmd = ["gh", "api", "-X", "GET", endpoint]
    if params:
        for k, v in params.items():
            cmd.extend(["-f", f"{k}={v}"])
    res = subprocess.run(cmd, capture_output=True, text=True, check=False)
    if res.returncode != 0:
        raise RuntimeError(f"gh api error: {res.stderr.strip()}")
    return json.loads(res.stdout)


def main() -> int:
    parser = argparse.ArgumentParser(description="Find active 5–100 star solo GitHub repos for STAMP ($STMP).")
    parser.add_argument("--min-stars", type=int, default=5)
    parser.add_argument("--max-stars", type=int, default=100)
    parser.add_argument("--pushed-days", type=int, default=14)
    parser.add_argument("--created-days", type=int, default=120)
    parser.add_argument("--limit", type=int, default=15)
    parser.add_argument("--topic", type=str, default="tool OR cli OR app OR studio")
    args = parser.parse_args()

    today = dt.date.today()
    pushed_after = (today - dt.timedelta(days=args.pushed_days)).isoformat()
    created_after = (today - dt.timedelta(days=args.created_days)).isoformat()

    q = (
        f"{args.topic} stars:{args.min_stars}..{args.max_stars} "
        f"created:>{created_after} pushed:>{pushed_after} "
        f"fork:false archived:false"
    )
    data = gh_api(
        "/search/repositories",
        {"q": q, "sort": "updated", "order": "desc", "per_page": "40"},
    )

    candidates = []
    seen_owners: set[str] = set()
    for repo in data.get("items", []):
        owner = repo.get("owner") or {}
        if owner.get("type") != "User":
            continue
        desc = (repo.get("description") or "").strip()
        if len(desc) < 18:
            continue
        if EXCLUDE.search(f"{repo['name']} {desc}"):
            continue
        login = owner["login"]
        if login in seen_owners:
            continue
        seen_owners.add(login)
        candidates.append(repo)
        if len(candidates) >= args.limit:
            break

    enriched = []
    for repo in candidates:
        login = repo["owner"]["login"]
        try:
            user = gh_api(f"/users/{login}")
        except RuntimeError:
            user = {}
        enriched.append((repo, user))

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_file = OUT_DIR / f"mini-builders-{today.isoformat()}.md"

    lines = [
        f"# STAMP ($STMP) — 5–100 Star Indie Builder Radar ({today.isoformat()})",
        "",
        f"- **Rule:** `1 ★ = 1 $STMP` | Filter: `{args.min_stars}..{args.max_stars} stars`, solo `User`, active in last {args.pushed_days} days.",
        f"- **Found:** {len(enriched)} builders | **Cost:** 0 TL (`gh api`)",
        "",
        "| # | Repo | Stars (= $STMP) | Lang | Repo ID | Builder Contact |",
        "|---|---|---|---|---|---|",
    ]

    for idx, (repo, user) in enumerate(enriched, 1):
        stars = repo["stargazers_count"]
        lang = repo.get("language") or "-"
        contacts = []
        if user.get("email"):
            contacts.append(user["email"])
        if user.get("twitter_username"):
            contacts.append(f"@{user['twitter_username']}")
        if user.get("blog"):
            contacts.append(user["blog"].strip())
        contact_str = " / ".join(contacts) if contacts else f"github.com/{user.get('login', '-')}"
        lines.append(
            f"| {idx} | [{repo['full_name']}]({repo['html_url']}) | **★{stars} → {stars} STMP** | {lang} | `{repo['id']}` | {contact_str} |"
        )

    lines.append("")
    lines.append("## Personal Outreach Drafts (Never PR-Spam — Send 1-on-1)")
    lines.append("")

    for idx, (repo, user) in enumerate(enriched, 1):
        name = (user.get("name") or user.get("login") or "there").split()[0]
        stars = repo["stargazers_count"]
        desc = (repo.get("description") or "").replace("\n", " ").strip()
        lines.extend(
            [
                f"### {idx}. {repo['full_name']} — {stars} STMP",
                f"- **What it is:** {desc}",
                f"- **GitHub User ID:** `{repo['owner']['id']}` | **Repo ID:** `{repo['id']}`",
                "```text",
                f"Hey {name},",
                "",
                f"Been following {repo['full_name']} — really like what you're building ({desc[:90]}).",
                "",
                f"We started STAMP ($STMP), a small open-source builder community on Base exclusively for early indie GitHub repos (5–100 stars). Every eligible repo gets 1 STMP per star (so {stars} STMP is reserved for {repo['name']}) — no sale, no catch, just a way for small builders to discover, test, and spotlight each other's repos via staking.",
                "",
                "If you'd like to claim your stamp and hang out with other indie devs:",
                "https://github.com/haydarsahin0/stamp",
                "",
                "Keep shipping!",
                "```",
                "",
            ]
        )

    out_file.write_text("\n".join(lines), encoding="utf-8")
    print(f"Written: {out_file}")
    print("\n".join(lines[: 10 + len(enriched)]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
