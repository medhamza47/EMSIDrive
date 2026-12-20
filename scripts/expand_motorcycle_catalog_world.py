"""Merge the open VehiclesDB worldwide motorcycle model index into EMSIDrive.

Exact, freely licensed Commons photos are looked up only for a bounded number
of popular entries per run. The script is resumable and safe to rerun.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import re
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "mobile/assets/vehicles/catalog.json"
PHOTO_DIR = ROOT / "mobile/assets/vehicles/motorcycles"
LOGO_CATALOG = ROOT / "mobile/assets/vehicles/brands/logos.json"
BASE = "https://raw.githubusercontent.com/vehiclesdb/vehiclesdb/main/catalog/motorcycle/"
DATA_URL = "https://github.com/vehiclesdb/vehiclesdb"
CC_BY = "https://creativecommons.org/licenses/by/4.0/"
HEADERS = {"User-Agent": "EMSIDrive motorcycle catalog integration/1.0"}


def get_json(url: str):
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=60) as response:
        return json.load(response)


def photo_finder():
    spec = importlib.util.spec_from_file_location(
        "vehicle_photo_finder", ROOT / "scripts/fill_vehicle_model_photos.py"
    )
    module = importlib.util.module_from_spec(spec)
    assert spec and spec.loader
    spec.loader.exec_module(module)
    module.ASSET_DIR = PHOTO_DIR
    return module


def normalize(value: str) -> str:
    return re.sub(r"[^a-z0-9]+", "", value.casefold())


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--photo-limit", type=int, default=400,
                        help="maximum number of exact Commons photo searches this run")
    parser.add_argument("--all-photos", action="store_true",
                        help="search photos for every imported motorcycle (slow)")
    args = parser.parse_args()

    makes = get_json(BASE + "makes.json")
    source_models = get_json(BASE + "models.json")
    make_names = {entry["id"]: entry["name"] for entry in makes}
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    models = data.setdefault("models", [])
    images = data.setdefault("images", [])
    existing = {
        (item.get("brand", "").casefold(), item.get("model", "").casefold())
        for item in models if item.get("type", "VOITURE").upper() == "MOTO"
    }
    popular = sorted(
        source_models,
        key=lambda row: (
            -row.get("popularity", {}).get("mass_decile", 0),
            -row.get("popularity", {}).get("global_decile", 0),
            row.get("name", "").casefold(),
        ),
    )
    for row in popular:
        brand = make_names.get(row.get("make_id"), row.get("make_id", "").title())
        name = row.get("name", "").strip()
        key = (brand.casefold(), name.casefold())
        if not brand or not name or key in existing:
            continue
        availability = ",".join(a.get("country", "") for a in row.get("availability", []))
        item = {
            "brand": brand,
            "model": name,
            "type": "MOTO",
            "motorcycleId": row.get("id"),
            "modelIndexSource": DATA_URL,
            "modelIndexLicense": "CC BY 4.0",
            "modelIndexAvailability": availability,
        }
        models.append(item)
        existing.add(key)

    finder = photo_finder()
    used = {entry.get("commonsFile") for entry in images if entry.get("commonsFile")}
    photo_candidates = popular if args.all_photos else []
    if not args.all_photos:
        photo_candidates = popular[:max(0, args.photo_limit)]
    searched = 0
    added_photos = 0
    for row in photo_candidates:
        brand = make_names.get(row.get("make_id"), row.get("make_id", "").title())
        name = row.get("name", "").strip()
        target = next((m for m in models if m.get("type") == "MOTO"
                       and m.get("brand", "").casefold() == brand.casefold()
                       and m.get("model", "").casefold() == name.casefold()), None)
        if target is None or target.get("image"):
            continue
        try:
            found = finder.find_image(brand, name, used)
        except Exception as error:
            print(f"Recherche photo échouée {brand} {name}: {error}", flush=True)
            found = None
        searched += 1
        if found:
            filename = f"moto-{finder.slug(brand)}-{finder.slug(name)}.jpg"
            path = f"assets/vehicles/motorcycles/{filename}"
            found["image"].save(PHOTO_DIR / filename, format="JPEG", quality=85, optimize=True)
            target.update({"image": path, "imageStatus": "photo_commons_libre"})
            images.append({
                "brand": brand, "model": name, "type": "MOTO", "year": None,
                "author": found["author"], "license": found["license"],
                "licenseUrl": found["licenseUrl"], "sourcePage": found["sourcePage"],
                "commonsFile": found["title"], "image": path,
            })
            used.add(found["title"])
            added_photos += 1
        if searched % 10 == 0:
            print(f"Photos cherchées {searched}, trouvées {added_photos}", flush=True)
            save(data)
        time.sleep(1.0)

    logos = json.loads(LOGO_CATALOG.read_text(encoding="utf-8"))
    logo_by_brand = {normalize(x["brand"]): x for x in logos.get("logos", [])}
    for entry in makes:
        brand = entry["name"]
        candidate = logo_by_brand.get(normalize(brand))
        if candidate:
            continue
        # Link a logo from the car brand set only for an identical manufacturer name.
        alias = next((v for k, v in logo_by_brand.items()
                     if k and (k in normalize(brand) or normalize(brand) in k)), None)
        if alias:
            logos.setdefault("motorcycleLogos", []).append({
                "brand": brand, "image": alias["image"],
                "sourcePage": alias.get("sourcePage", ""),
                "note": "Logo du constructeur partagé avec le catalogue automobile.",
            })
    logos["motorcycleBrandSource"] = DATA_URL
    LOGO_CATALOG.write_text(json.dumps(logos, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    all_motos = [m for m in models if m.get("type", "").upper() == "MOTO"]
    data["motorcycleCatalogSource"] = {
        "name": "VehiclesDB worldwide motorcycle catalog",
        "url": DATA_URL,
        "version": "2026.12.2",
        "license": "CC BY 4.0",
        "attribution": "Vehicle data by VehiclesDB (vehiclesdb.com)",
        "note": "Modèles recensés dans des registres et catalogues d'homologation de plusieurs pays.",
    }
    data["photoCoverage"] = {
        **data.get("photoCoverage", {}),
        "catalogModels": len(models),
        "photos": sum(bool(m.get("image")) for m in models),
        "modelsWithoutPhoto": sum(not m.get("image") for m in models),
        "motorcycleModels": len(all_motos),
        "motorcyclePhotos": sum(bool(m.get("image")) for m in all_motos),
        "motorcycleModelsFromVehiclesDB": len(source_models),
        "motorcyclePhotosFoundThisRun": added_photos,
    }
    save(data)
    print(f"Catalogue motos: {len(all_motos)} modèles, "
          f"{data['photoCoverage']['motorcyclePhotos']} avec photo; "
          f"{added_photos} photos ajoutées, {searched} recherches faites.")


def save(data: dict) -> None:
    CATALOG.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
