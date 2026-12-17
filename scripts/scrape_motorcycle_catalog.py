"""Expand the 49-50 cc motorcycle catalog from a public parts-fitment index.

The source lists engine/year variants. This script collapses those variants to
distinct model names, merges them into the offline app catalog, and looks for
matching freely licensed Wikimedia Commons photos.
"""

from __future__ import annotations

import importlib.util
import json
import re
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "mobile/assets/vehicles/catalog.json"
ASSET_DIR = ROOT / "mobile/assets/vehicles/motorcycles"
SOURCE_URL = (
    "https://www.motoricambi2000.com/src/categorie.php?"
    "getModelliList=1&smartCategoryFilter=1103"
)
USER_AGENT = "EMSIDrive catalog research (50cc motorcycle model index)"
EXTRA_MODELS = [("Yamaha", "Neo's 50"), ("Peugeot", "Trekker 50")]
BRAND_CASE = {
    "aprilia": "Aprilia", "benelli": "Benelli", "beta": "Beta",
    "cagiva": "Cagiva", "derbi": "Derbi", "garelli": "Garelli",
    "gilera": "Gilera", "honda": "Honda", "italjet": "Italjet",
    "keeway": "Keeway", "kymco": "Kymco", "malaguti": "Malaguti",
    "mbk": "MBK", "peugeot": "Peugeot", "piaggio": "Piaggio",
    "suzuki": "Suzuki", "vespa": "Vespa", "yamaha": "Yamaha",
}


def load_photo_finder():
    spec = importlib.util.spec_from_file_location(
        "vehicle_photo_finder", ROOT / "scripts/fill_vehicle_model_photos.py"
    )
    module = importlib.util.module_from_spec(spec)
    assert spec and spec.loader
    spec.loader.exec_module(module)
    module.ASSET_DIR = ASSET_DIR
    return module


def fetch_models() -> list[tuple[str, str]]:
    request = urllib.request.Request(SOURCE_URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=45) as response:
        rows = json.load(response)
    distinct = set()
    for row in rows:
        raw = row.get("name", "").strip()
        if not re.search(r"\b(?:49|50)\s*(?:cc|2t|4t|cm)\b", raw, re.I):
            continue
        brand_key, separator, rest = raw.partition(" ")
        if not separator or brand_key.casefold() not in BRAND_CASE:
            continue
        rest = re.sub(r"\([^)]*\)", " ", rest)
        rest = re.sub(r"\b(?:49|50)\s*(?:cc|2t|4t|cm)\b.*$", "", rest, flags=re.I)
        rest = re.sub(r"\b(?:euro|lc|carb\.).*$", "", rest, flags=re.I)
        rest = re.sub(r"\s+", " ", rest).strip(" -\t")
        if rest:
            distinct.add((BRAND_CASE[brand_key.casefold()], rest))
    distinct.update(EXTRA_MODELS)
    return sorted(distinct, key=lambda item: (item[0].casefold(), item[1].casefold()))


def main() -> None:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    models = catalog.setdefault("models", [])
    credits = catalog.setdefault("images", [])
    known = {
        (item.get("type", "VOITURE").upper(), item["brand"].casefold(), item["model"].casefold())
        for item in models
    }
    photo_finder = load_photo_finder()
    used_files = {
        item.get("commonsFile") for item in credits if item.get("commonsFile")
    }
    candidates = fetch_models()
    added = 0
    for brand, name in candidates:
        key = ("MOTO", brand.casefold(), name.casefold())
        if key in known:
            continue
        model = {
            "brand": brand,
            "model": name,
            "type": "MOTO",
            "displacementCc": 50,
            "modelIndexSource": SOURCE_URL,
        }
        try:
            photo = photo_finder.find_image(brand, name, used_files)
        except Exception as error:
            print(f"Photo indisponible {brand} {name}: {error}", flush=True)
            photo = None
        if photo:
            filename = (
                f"moto-{photo_finder.slug(brand)}-{photo_finder.slug(name)}.jpg"
            )
            relative = f"assets/vehicles/motorcycles/{filename}"
            photo["image"].save(ASSET_DIR / filename, format="JPEG", quality=85, optimize=True)
            model.update({"image": relative, "imageStatus": "photo_commons_libre"})
            credits.append({
                "brand": brand, "model": name, "type": "MOTO",
                "displacementCc": 50, "year": None,
                "author": photo["author"], "license": photo["license"],
                "licenseUrl": photo["licenseUrl"], "sourcePage": photo["sourcePage"],
                "commonsFile": photo["title"], "image": relative,
            })
            used_files.add(photo["title"])
        models.append(model)
        known.add(key)
        added += 1
        print(f"Ajouté {brand} {name}{' avec photo' if photo else ''}", flush=True)
        if added % 10 == 0:
            save(catalog)
        time.sleep(0.9)

    deduplicate_motorcycles(models, credits)
    apply_family_photo_fallbacks(models, credits)
    catalog["motorcycleCatalogSource"] = {
        "name": "Motoricambi2000 50 cc parts fitment index",
        "url": SOURCE_URL,
        "note": (
            "Les déclinaisons d'année et de moteur ont été regroupées par modèle. "
            "Catalogue mondial indicatif, non exhaustif de toute l'histoire des cyclomoteurs."
        ),
    }
    save(catalog)
    moto_models = [item for item in models if item.get("type", "").upper() == "MOTO"]
    catalog["photoCoverage"] = {
        **catalog.get("photoCoverage", {}),
        "catalogModels": len(models),
        "photos": sum(bool(item.get("image")) for item in models),
        "modelsWithoutPhoto": sum(not item.get("image") for item in models),
        "motorcycleModels": len(moto_models),
        "motorcyclePhotos": sum(bool(item.get("image")) for item in moto_models),
    }
    save(catalog)
    print(
        f"Terminé : {len(moto_models)} motos 49-50 cc, "
        f"{catalog['photoCoverage']['motorcyclePhotos']} photos disponibles."
    )


def deduplicate_motorcycles(models: list[dict], credits: list[dict]) -> None:
    """Merge entries that differ only by a redundant trailing '50'."""
    groups: dict[tuple[str, str], list[dict]] = {}
    for model in models:
        if model.get("type", "").upper() != "MOTO":
            continue
        family = re.sub(r"\s+50$", "", model["model"], flags=re.I).strip().casefold()
        groups.setdefault((model["brand"].casefold(), family), []).append(model)
    for entries in groups.values():
        if len(entries) < 2:
            continue
        canonical = next(
            (entry for entry in entries if not re.search(r"\s+50$", entry["model"], re.I)),
            entries[0],
        )
        donor = next((entry for entry in entries if entry.get("image")), None)
        if not canonical.get("image") and donor:
            canonical["image"] = donor["image"]
            canonical["imageStatus"] = donor.get("imageStatus", "photo_commons_libre")
        removed_names = {entry["model"] for entry in entries if entry is not canonical}
        models[:] = [entry for entry in models if entry not in entries or entry is canonical]
        if donor and not any(
            item.get("type", "VOITURE").upper() == "MOTO"
            and item.get("brand", "").casefold() == canonical["brand"].casefold()
            and item.get("model", "").casefold() == canonical["model"].casefold()
            for item in credits
        ):
            credit = next(
                (
                    item for item in credits
                    if item.get("type", "VOITURE").upper() == "MOTO"
                    and item.get("brand", "").casefold() == donor["brand"].casefold()
                    and item.get("model", "").casefold() == donor["model"].casefold()
                ),
                None,
            )
            if credit:
                credits.append({**credit, "model": canonical["model"]})
        credits[:] = [
            item for item in credits
            if not (
                item.get("type", "VOITURE").upper() == "MOTO"
                and item.get("brand", "").casefold() == canonical["brand"].casefold()
                and item.get("model", "").casefold() in {name.casefold() for name in removed_names}
            )
        ]


def apply_family_photo_fallbacks(models: list[dict], credits: list[dict]) -> None:
    """Reuse a related 50 cc family photo with explicit attribution and notice."""
    motos = [item for item in models if item.get("type", "").upper() == "MOTO"]
    by_brand: dict[str, list[dict]] = {}
    for model in motos:
        if model.get("image"):
            by_brand.setdefault(model["brand"].casefold(), []).append(model)
    for model in motos:
        if model.get("image"):
            continue
        parts = model["model"].casefold().split()
        if not parts:
            continue
        family = parts[0]
        related = [
            candidate for candidate in by_brand.get(model["brand"].casefold(), [])
            if candidate["model"].casefold().split()[0] == family
        ]
        # Super 8 and Super 9 are unrelated designs despite sharing a first word.
        if family == "super" and len(parts) > 1 and parts[1].isdigit():
            related = [
                candidate for candidate in related
                if candidate["model"].casefold().split()[1:2] == parts[1:2]
            ]
        if not related:
            continue
        donor = related[0]
        model["image"] = donor["image"]
        model["imageStatus"] = "photo_famille_illustrative"
        notice = f"Photo illustrative d'un modèle de la famille {donor['model']} ; la version exacte peut différer."
        source = next(
            (
                item for item in credits
                if item.get("type", "VOITURE").upper() == "MOTO"
                and item.get("brand", "").casefold() == donor["brand"].casefold()
                and item.get("model", "").casefold() == donor["model"].casefold()
            ),
            None,
        )
        if source:
            credits.append({
                **source,
                "model": model["model"],
                "image": model["image"],
                "imageNote": notice,
            })
        model["photoNote"] = notice


def save(catalog: dict) -> None:
    CATALOG_PATH.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )


if __name__ == "__main__":
    main()
