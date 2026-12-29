"""Cherche des photos libres sur Wikimedia Commons, garde les licences réutilisables, écrit les crédits."""

import json
import re
import sys
import time
import urllib.parse
import urllib.error
import urllib.request
from pathlib import Path

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
UA = {"User-Agent": "omeo-marketing-asset-fetch/1.0 (open source tooling)"}
OK = re.compile(r"^(cc0|public domain|pd|cc by(-sa)? [0-9.]+|cc-by(-sa)?-[0-9.]+)", re.I)

QUERIES = {
    "ndole": ["Ndolé", "Ndole Cameroon"],
    "eru": ["Eru Cameroon food", "Eru okok"],
    "koki": ["Koki Cameroon", "Koki beans"],
    "poulet_dg": ["Poulet DG"],
    "baton_manioc": ["Bâton de manioc", "Bobolo"],
    "plantain": ["fried plantain", "plantain Cameroon"],
    "sauce_arachide": ["peanut soup", "groundnut soup"],
    "achu": ["Achu sauce jaune", "Achu soup"],
    "mbongo": ["Mbongo tchobi"],
    "marche_legumes": ["vegetables market Cameroon", "marché Douala légumes"],
    "fruits": ["tropical fruits mango papaya", "ananas papaye"],
    "avocat": ["avocado salad"],
    "jus_gingembre": ["ginger juice", "jus de gingembre"],
    "eau": ["glass of water"],
    "mont_cameroun": ["Mount Cameroon"],
    "salade": ["fresh salad bowl"],
    "riz": ["jollof rice", "rice dish Cameroon"],
    "poisson_braise": ["grilled tilapia", "braised fish Africa"],
    "beignets": ["puff puff", "beignets haricots"],
    "papaye": ["papaya cut", "mango fruit sliced"],
    "epices": ["African spices market"],
    "course": ["running shoes road"],
    "douala": ["Douala skyline", "Yaoundé city"],
}


def get(url: str) -> bytes:
    for attempt in range(6):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            if e.code != 429:
                raise
            time.sleep(10 * (attempt + 1))
    raise RuntimeError("rate limited")


def search(q: str) -> list[dict]:
    params = {
        "action": "query", "format": "json", "generator": "search", "gsrsearch": f"{q} filetype:bitmap",
        "gsrnamespace": "6", "gsrlimit": "12", "prop": "imageinfo",
        "iiprop": "url|extmetadata|size|mime", "iiurlwidth": "1600",
    }
    for attempt in range(8):
        data = json.loads(get("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)))
        if "error" not in data:
            break
        time.sleep(15 * (attempt + 1))
    return list(data.get("query", {}).get("pages", {}).values())


def strip(html: str) -> str:
    return re.sub(r"<[^>]+>", "", html or "").strip()


credits_path = OUT / "credits.json"
credits = json.loads(credits_path.read_text(encoding="utf-8")) if credits_path.exists() else {}
for key, queries in QUERIES.items():
    if any(OUT.glob(f"{key}_*.jpg")):
        continue
    kept = 0
    seen = set()
    for q in queries:
        for page in search(q):
            info = (page.get("imageinfo") or [{}])[0]
            meta = info.get("extmetadata", {})
            lic = strip(meta.get("LicenseShortName", {}).get("value", ""))
            if not OK.match(lic) or info.get("mime") not in ("image/jpeg", "image/png"):
                continue
            if info.get("width", 0) < 900 or page["title"] in seen:
                continue
            seen.add(page["title"])
            kept += 1
            name = f"{key}_{kept}.jpg"
            (OUT / name).write_bytes(get(info["thumburl"]))
            credits[name] = {
                "title": page["title"],
                "author": strip(meta.get("Artist", {}).get("value", ""))[:120],
                "license": lic,
                "license_url": meta.get("LicenseUrl", {}).get("value", ""),
                "source": info.get("descriptionurl"),
                "description": strip(meta.get("ImageDescription", {}).get("value", ""))[:200],
            }
            time.sleep(2)
            if kept >= 4:
                break
        if kept >= 4:
            break
    print(key, kept, flush=True)
    credits_path.write_text(json.dumps(credits, ensure_ascii=False, indent=2), encoding="utf-8")

    credits_path.write_text(json.dumps(credits, ensure_ascii=False, indent=2), encoding="utf-8")
