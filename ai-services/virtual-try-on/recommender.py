import json
import urllib.request
from typing import Optional, List
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

router = APIRouter()

with open("catalog.json", encoding="utf-8") as f:
    CATALOG = json.load(f)
BY_ID = {i["id"]: i for i in CATALOG}

NEUTRALS = {"black", "white", "grey", "beige", "navy", "denim"}

# Which categories complete the look for each chosen garment
NEEDS = {
    "top": ["bottom", "shoes"],
    "bottom": ["top", "shoes"],
    "dress": ["shoes"],
    "shoes": ["top", "bottom"],
}


def get_weather(lat, lon):
    url = (f"https://api.open-meteo.com/v1/forecast?latitude={lat}"
           f"&longitude={lon}&current=temperature_2m,precipitation")
    with urllib.request.urlopen(url, timeout=8) as r:
        cur = json.load(r)["current"]
    return {"temp": cur["temperature_2m"], "rain": cur["precipitation"] > 0.1}


def color_score(a, b):
    ca, cb = set(a["colors"]), set(b["colors"])
    if ca <= NEUTRALS or cb <= NEUTRALS:
        return 2   # a neutral goes with anything
    if ca & cb:
        return 1   # same colour family
    return -1      # two strong colours clash


def score(item, base, occasion, w):
    s, why = 0, []
    if occasion in item["occasions"]:
        s += 3
        why.append(f"suits the {occasion} occasion")
    cs = color_score(base, item)
    s += cs
    if cs == 2:
        why.append("neutral colour balances the look")
    elif cs == 1:
        why.append("same colour family")
    else:
        why.append("colours may clash")
    shared = set(base["styles"]) & set(item["styles"])
    if shared:
        s += len(shared)
        why.append("matching style: " + ", ".join(sorted(shared)))
    if w["temp"] >= 28:
        if item["warmth"] == 1:
            s += 2
            why.append("light and cool for hot weather")
        elif item["warmth"] == 3:
            s -= 3
    elif w["temp"] <= 20 and item["warmth"] >= 2:
        s += 2
        why.append("warm enough for cool weather")
    if w["rain"] and item["category"] in ("shoes", "outerwear"):
        if item["rain_ok"]:
            s += 2
            why.append("good in the rain")
        else:
            s -= 2
    return s, why


def match_tags(pieces):
    text = " ".join(r for p in pieces for r in p["reasons"])
    tags = []
    if "neutral colour" in text or "same colour" in text:
        tags.append("color")
    if "matching style" in text:
        tags.append("style")
    if "occasion" in text:
        tags.append("occasion")
    if "weather" in text or "rain" in text:
        tags.append("weather")
    return tags


@router.get("/recommend")
def recommend(garment_id: str, occasion: str = "casual",
              lat: float = 7.29, lon: float = 80.63,
              temp: Optional[float] = None, rain: Optional[bool] = None):
    base = BY_ID.get(garment_id)
    if not base:
        raise HTTPException(404, "Unknown garment_id")

    # Weather: manual values win, otherwise ask Open-Meteo (free, no key)
    try:
        w = get_weather(lat, lon)
    except Exception as e:
        print("WEATHER ERROR:", e)
        w = {"temp": 27.0, "rain": False}   # safe fallback
    if temp is not None:
        w["temp"] = temp
    if rain is not None:
        w["rain"] = rain

    # Slots to fill; any other category falls back to top + bottom + shoes
    slots = list(NEEDS.get(
        base["category"],
        [c for c in ("top", "bottom", "shoes") if c != base["category"]]))
    if w["temp"] <= 20 or w["rain"]:
        if base["category"] != "outerwear":
            slots.append("outerwear")

    outfit = []
    ranked_by_cat = {}
    for cat in slots:
        ranked = []
        for item in CATALOG:
            if item["category"] != cat or item["id"] == base["id"]:
                continue
            s, why = score(item, base, occasion, w)
            ranked.append({"item": item, "score": s, "reasons": why})
        ranked.sort(key=lambda r: r["score"], reverse=True)
        ranked_by_cat[cat] = ranked
        if ranked:
            outfit.append({"category": cat, **ranked[0]})

    # Up to 3 complete combos: 1st choice of every slot, then 2nd, then 3rd
    combos = []
    for i in range(3):
        pieces = []
        for cat in slots:
            r = ranked_by_cat.get(cat, [])
            if i < len(r):
                pieces.append({"category": cat, **r[i]})
        if pieces and len(pieces) == len([c for c in slots if ranked_by_cat.get(c)]):
            combos.append({
                "title": " + ".join(p["item"]["name"] for p in pieces),
                "matches": match_tags(pieces),
                "pieces": pieces,
            })

    print(f"RECOMMEND: {base['name']} | {occasion} | {w} -> {len(combos)} combos")
    return {"base": base, "occasion": occasion, "weather": w,
            "outfit": outfit, "combos": combos}


# ---------- Recommendations from the app's own product list ----------
class ProductIn(BaseModel):
    id: str
    name: str
    category: str = "Shirt"
    gender: str = "Unisex"
    image_url: str = ""
    style: str = "Casual"
    fabric: str = "Cotton"
    colors: List[int] = []


class ProductsRequest(BaseModel):
    base_id: str
    occasion: str = "casual"
    products: List[ProductIn]
    temp: Optional[float] = None
    rain: Optional[bool] = None
    lat: float = 7.29
    lon: float = 80.63


# FIXED: now understands the category names used by the current catalogue
# (Tops, Bottoms, Dresses) as well as the older ones (Shirt, Trouser, Jacket).
CATEGORY_MAP = {
    "shirt": "top", "tops": "top", "top": "top",
    "trouser": "bottom", "trousers": "bottom", "bottoms": "bottom",
    "bottom": "bottom", "jeans": "bottom",
    "jacket": "outerwear", "outerwear": "outerwear",
    "dress": "dress", "dresses": "dress",
    "kids wear": "top",
}

# FIXED: now understands the style names used by the current catalogue
# (Casual, Office, Party, Formal) as well as the older "... Wear" names.
OCCASION_MAP = {
    "casual": ["casual"],
    "formal": ["formal", "office"],
    "office": ["office", "formal"],
    "office wear": ["office", "formal"],
    "party": ["party"],
    "party wear": ["party"],
}

WARMTH_MAP = {"linen": 1, "cotton": 2, "denim": 2}
NEEDS_P = {"top": ["bottom"], "bottom": ["top"],
           "dress": ["outerwear"], "outerwear": ["top", "bottom"]}
PALETTE = {
    "black": (0, 0, 0), "white": (255, 255, 255), "grey": (128, 128, 128),
    "beige": (240, 230, 211), "navy": (26, 50, 100), "red": (200, 30, 30),
    "green": (40, 140, 60), "blue": (40, 90, 200), "yellow": (230, 200, 40),
    "brown": (120, 80, 40), "pink": (230, 140, 170),
    "purple": (120, 50, 150), "orange": (230, 120, 30),
}


def color_name(v):
    rgb = ((v >> 16) & 255, (v >> 8) & 255, v & 255)
    return min(PALETTE, key=lambda n: sum((a - b) ** 2
                                          for a, b in zip(rgb, PALETTE[n])))


def to_internal(p):
    style = p.style.lower()
    return {
        "id": p.id,
        "name": p.name,
        "category": CATEGORY_MAP.get(p.category.lower(), "top"),
        "colors": sorted({color_name(v) for v in p.colors} or {"black"}),
        "styles": [style.replace(" wear", "")],
        "occasions": OCCASION_MAP.get(style, ["casual"]),
        "warmth": WARMTH_MAP.get(p.fabric.lower(), 2),
        "rain_ok": False,
        "image_url": p.image_url,
    }


def compatible(a, b):
    a, b = a.lower(), b.lower()
    return a == b or "unisex" in (a, b)


@router.post("/recommend-products")
def recommend_products(req: ProductsRequest):
    base_p = next((p for p in req.products if p.id == req.base_id), None)
    if base_p is None:
        raise HTTPException(404, "Unknown base_id")
    base = to_internal(base_p)

    others = [p for p in req.products if p.id != base_p.id
              and (p.category.lower() != "kids wear"
                   or base_p.category.lower() == "kids wear")]
    pool = [to_internal(p) for p in others
            if compatible(base_p.gender, p.gender)]
    print("POOL:", len(pool), "of", len(others), "| base:",
          base["category"], base_p.gender)

    try:
        w = get_weather(req.lat, req.lon)
    except Exception as e:
        print("WEATHER ERROR:", e)
        w = {"temp": 27.0, "rain": False}
    if req.temp is not None:
        w["temp"] = req.temp
    if req.rain is not None:
        w["rain"] = req.rain

    slots = list(NEEDS_P.get(base["category"], ["top", "bottom"]))
    if (w["temp"] <= 20 or w["rain"]) and "outerwear" not in slots \
            and base["category"] != "outerwear":
        slots.append("outerwear")

    # If nothing of the right gender fits any slot, ignore gender
    if not any(i["category"] in slots for i in pool):
        pool = [to_internal(p) for p in others]

    ranked_by_cat = {}
    for cat in slots:
        ranked = []
        for item in pool:
            if item["category"] != cat:
                continue
            s, why = score(item, base, req.occasion, w)
            ranked.append({"item": item, "score": s, "reasons": why})
        ranked.sort(key=lambda r: r["score"], reverse=True)
        ranked_by_cat[cat] = ranked

    combos = []
    for i in range(3):
        pieces = []
        for cat in slots:
            r = ranked_by_cat.get(cat, [])
            if i < len(r):
                pieces.append({"category": cat, **r[i]})
        if pieces and len(pieces) == len([c for c in slots if ranked_by_cat.get(c)]):
            combos.append({
                "title": " + ".join(p["item"]["name"] for p in pieces),
                "matches": match_tags(pieces),
                "image_url": next((p["item"]["image_url"] for p in pieces
                                   if p["item"]["image_url"]), ""),
                "product_ids": [p["item"]["id"] for p in pieces],
                "pieces": pieces,
            })

    print(f"RECOMMEND-PRODUCTS: {base['name']} | {req.occasion} | {w} "
          f"-> {len(combos)} combos")
    return {"occasion": req.occasion, "weather": w, "combos": combos}