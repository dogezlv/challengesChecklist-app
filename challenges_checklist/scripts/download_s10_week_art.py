"""Download Season X mission arts from Fortnite wiki mission pages.

Sources (wiki):
  Road Trip / Rumble Royale / Spray & Pray / Worlds Collide / Smash & Grab /
  Blockbuster / Boogie Down / Team Spirit / Storm Racers / Bullseye! Missions

Files: `<Name>_-_Missions_-_Fortnite.png` → public/seasons/s10/week_N.jpg
Colors live in app/lib/seasonXTheme.ts (SEASON_X_WEEK_COLORS).
"""
from __future__ import annotations

import json
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "public" / "seasons" / "s10"
API = "https://fortnite.fandom.com/api.php"
UA = (
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36"
)

# Prefer wide Banner files (1024×256) — match in-game BP strip.
WEEKS: dict[int, list[str]] = {
    1: [
        "Road_Trip_(Banner)_-_Missions_-_Fortnite.png",
        "Road_Trip_-_Missions_-_Fortnite.png",
    ],
    2: [
        "Rumble_Royale_(Banner)_-_Missions_-_Fortnite.png",
        "Rumble_Royale_-_Missions_-_Fortnite.png",
    ],
    3: [
        "Spray_&_Pray_(Banner)_-_Missions_-_Fortnite.png",
        "Spray_&_Pray_-_Missions_-_Fortnite.png",
    ],
    4: [
        "Worlds_Collide_(Banner)_-_Missions_-_Fortnite.png",
        "Worlds_Collide_-_Missions_-_Fortnite.png",
    ],
    5: [
        "Smash_&_Grab_(Banner)_-_Missions_-_Fortnite.png",
        "Smash_&_Grab_-_Missions_-_Fortnite.png",
    ],
    6: [
        "Blockbuster_(Banner)_-_Missions_-_Fortnite.png",
        "Blockbuster_-_Missions_-_Fortnite.png",
    ],
    7: [
        "Boogie_Down_(Banner)_-_Missions_-_Fortnite.png",
        "Boogie_Down_-_Missions_-_Fortnite.png",
    ],
    8: [
        "Team_Spirit_(Banner)_-_Missions_-_Fortnite.png",
        "Team_Spirit_-_Missions_-_Fortnite.png",
    ],
    9: [
        "Storm_Racers_(Banner)_-_Missions_-_Fortnite.png",
        "Storm_Racers_-_Missions_-_Fortnite.png",
    ],
    10: [
        "Bullseye!_(Banner)_-_Missions_-_Fortnite.png",
        "Bullseye!_-_Missions_-_Fortnite.png",
    ],
}


def resolve_url(title: str) -> str | None:
    qs = urllib.parse.urlencode(
        {
            "action": "query",
            "titles": f"File:{title}",
            "prop": "imageinfo",
            "iiprop": "url",
            "format": "json",
        }
    )
    req = urllib.request.Request(f"{API}?{qs}", headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30) as resp:
        data = json.loads(resp.read().decode())
    pages = data.get("query", {}).get("pages", {})
    for page in pages.values():
        infos = page.get("imageinfo") or []
        if infos and infos[0].get("url"):
            return infos[0]["url"]
    return None


def download(url: str, dest: Path) -> None:
    req = urllib.request.Request(
        url,
        headers={"User-Agent": UA, "Referer": "https://fortnite.fandom.com/"},
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        dest.write_bytes(resp.read())


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    force = "--force" in __import__("sys").argv
    for week, titles in WEEKS.items():
        dest = OUT / f"week_{week}.jpg"
        if not force and dest.exists() and dest.stat().st_size > 10_000:
            print(f"week {week}: keep existing")
            continue
        ok = False
        for title in titles:
            try:
                url = resolve_url(title)
            except Exception as e:
                print(f"week {week}: resolve fail {title}: {e}")
                continue
            if not url:
                print(f"week {week}: miss {title}")
                continue
            try:
                download(url, dest)
                print(f"week {week}: OK <- {title} ({dest.stat().st_size} bytes)")
                ok = True
                break
            except Exception as e:
                print(f"week {week}: download fail {title}: {e}")
        if not ok:
            print(f"week {week}: FAILED")


if __name__ == "__main__":
    main()
