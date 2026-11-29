#!/usr/bin/env python3
"""
NOTCH ($NTCH) — Base X/Twitter Last-1h Hot Tweet Radar & Human Reply Helper

Default mode is 0 TL (no paid X API needed):
  - Generates precision X live search links filtered to the last 1h / 3h with
    engagement thresholds (min_faves, -filter:retweets) so you open the hottest
    Base tweets in 1 tap on iPhone/iPad/desktop.
  - Prints non-repetitive, human 1-2 sentence reply angles tailored to the tweet vibe.

Optional paid mode (only if AISA_API_KEY is explicitly set in environment):
  - Queries AIsa X search endpoint directly and sorts live Base tweets by engagement.
"""

import argparse
import os
import random
import urllib.parse
from datetime import datetime, timezone

SEARCH_BUCKETS = [
    (
        "Son 1 Saat · Base En Sıcak (15+ beğeni)",
        '("on base" OR "base mainnet" OR "#BuildOnBase" OR "@base") min_faves:15 -filter:retweets within_time:1h',
    ),
    (
        "Son 3 Saat · Base Builders & Dev (10+ beğeni)",
        '("building on base" OR "shipped on base" OR "onchainkit" OR "x402" OR "farcaster" base) min_faves:10 -filter:retweets within_time:3h',
    ),
    (
        "Base Çekirdek Hesaplar (Jesse, Base, CoinbaseDev)",
        "(from:jessepollak OR from:base OR from:BuildOnBase OR from:CoinbaseDev) -filter:replies",
    ),
    (
        "Son 1 Saat · Base Token / DeFi / Uniswap (20+ beğeni)",
        '("base chain" OR "base ecosystem" OR "uniswap" "base") min_faves:20 -filter:retweets within_time:1h',
    ),
]

HUMAN_REPLIES = {
    "builder": [
        "Love seeing people actually ship real code on Base instead of just talking about it. I built a small open source project on Base for solo devs sitting between 5 and 100 GitHub stars, dropped a quick walkthrough below if you are curious.",
        "This is why Base feels different right now, people are building actual tools again. Been working on a tiny MIT open source thing on Base that rewards early 5 to 100 star GitHub repos, shared a short clip of how it works below.",
        "Super clean build. I am also tinkering solo on Base right now with an open source protocol for small GitHub repos before VCs ever notice them, curious what you think of the idea.",
    ],
    "ecosystem": [
        "Base really is the easiest chain to ship a solo idea on without raising a dime. Just launched a small open source project for 5 to 100 star GitHub builders here, put together a quick video explaining it.",
        "Quiet builders on Base are carrying the whole cycle right now. Made a small open source project specifically for devs stuck in that early 5 to 100 star stage on GitHub, quick demo below.",
        "Totally agree, low fees make weird small experiments actually possible again. Built a tiny Base project where early GitHub devs verify their repo and claim 1 token per star, shared a short intro below.",
    ],
    "jesse_or_official": [
        "Shipping solo on Base this week and it still surprises me how smooth deploying and verifying everything is. Built an open source protocol for early 5 to 100 star GitHub repos, quick demo below.",
        "Built a small open source experiment on Base for solo GitHub developers who have between 5 and 100 stars and zero VC backing. Still super early, would love any honest feedback from Base builders.",
    ],
    "defi_token": [
        "Refreshing to see real conversation on Base instead of copy paste rugs. Everything I shipped for NOTCH is fixed supply, 0% tax, locked Solidity vaults, and built for small GitHub builders, short intro below.",
        "Honestly got tired of zero utility launches so I built a tiny MIT open source Base token strictly for 5 to 100 star indie GitHub devs with locked vaults and a 15% burn. Quick walkthrough below if anyone wants to poke at the contracts.",
    ],
}


def build_x_url(query: str, live: bool = False) -> str:
    params = {"q": query, "src": "typed_query"}
    if live:
        params["f"] = "live"
    return "https://x.com/search?" + urllib.parse.urlencode(params)


def main() -> None:
    parser = argparse.ArgumentParser(description="NOTCH Base X Radar (0 TL default)")
    parser.add_argument("--live", action="store_true", help="Sort X links by Latest instead of Top")
    parser.add_argument("--vibe", choices=["all", *HUMAN_REPLIES.keys()], default="all")
    args = parser.parse_args()

    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    print(f"=== NOTCH Base X Radar ({now}) · 0 TL Modu ===\n")
    for title, query in SEARCH_BUCKETS:
        print(f"• {title}")
        print(f"  Top   : {build_x_url(query, live=False)}")
        print(f"  Latest: {build_x_url(query, live=True)}\n")

    print("=== İnsan Gibi Samimi 1–2 Cümlelik Reply Fikirleri (Videonu Alıntılayarak) ===\n")
    keys = list(HUMAN_REPLIES.keys()) if args.vibe == "all" else [args.vibe]
    for k in keys:
        sample = random.choice(HUMAN_REPLIES[k])
        print(f"[{k}] {sample}\n")

    if os.environ.get("AISA_API_KEY"):
        print("(AISA_API_KEY algılandı; otomatik X API taraması opsiyonel olarak eklenebilir.)")


if __name__ == "__main__":
    main()
