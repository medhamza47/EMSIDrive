"""Limit the motorcycle app catalog to recent models and core Moroccan 50 cc models."""
import json
import urllib.request
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "mobile/assets/vehicles/catalog.json"
SOURCE = "https://raw.githubusercontent.com/vehiclesdb/vehiclesdb/main/catalog/motorcycle/models.json"
KEEP_50CC = {
    ("kymco", "agility 50"),
    ("peugeot", "kisbee 50"),
    ("piaggio", "zip 50"),
    ("sym", "orbit ii 50"),
    ("sym", "symphony 50"),
    ("yamaha", "aerox 50"),
}


def main():
    request = urllib.request.Request(SOURCE, headers={"User-Agent": "EMSIDrive catalog update"})
    with urllib.request.urlopen(request, timeout=60) as response:
        source_models = json.load(response)
    by_id = {row["id"]: row for row in source_models}
    recent_ids = {
        row["id"] for row in source_models
        if (
            (row.get("registration_years") or {}).get("first", 9999) >= 2015
            and (row.get("registration_years") or {}).get("last", 0) >= 2020
        )
    }
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    kept, removed = [], []
    for model in catalog["models"]:
        if model.get("type", "VOITURE").upper() != "MOTO":
            kept.append(model)
            continue
        key = (model.get("brand", "").casefold(), model.get("model", "").casefold())
        motorcycle_id = model.get("motorcycleId")
        if motorcycle_id:
            if motorcycle_id not in recent_ids:
                removed.append(model)
                continue
            source = by_id[motorcycle_id]
            model["registrationYears"] = source.get("registration_years")
            model["modelIndexAvailability"] = ",".join(
                item.get("country", "") for item in source.get("availability", [])
            )
            kept.append(model)
        elif key in KEEP_50CC:
            kept.append(model)
        else:
            removed.append(model)

    keep_keys = {
        (m["brand"].casefold(), m["model"].casefold())
        for m in kept if m.get("type", "").upper() == "MOTO"
    }
    catalog["models"] = kept
    catalog["images"] = [
        item for item in catalog.get("images", [])
        if item.get("type", "VOITURE").upper() != "MOTO"
        or (item.get("brand", "").casefold(), item.get("model", "").casefold()) in keep_keys
    ]
    motos = [m for m in kept if m.get("type", "").upper() == "MOTO"]
    coverage = catalog.setdefault("photoCoverage", {})
    coverage.update({
        "catalogModels": len(kept),
        "photos": sum(bool(m.get("image")) for m in kept),
        "modelsWithoutPhoto": sum(not m.get("image") for m in kept),
        "motorcycleModels": len(motos),
        "motorcyclePhotos": sum(bool(m.get("image")) for m in motos),
    })
    catalog.setdefault("motorcycleCatalogSource", {}).update({
        "recentModelsSinceYear": 2015,
        "recentEvidenceThroughYear": 2020,
        "note": "Entrées de l’index dont les années d’immatriculation commencent en 2015 ou après et se prolongent au moins jusqu’en 2020, complétées par six scooters 50 cc référencés au Maroc.",
    })
    CATALOG.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(
        f"Motos conservées: {len(motos)} ({coverage['motorcyclePhotos']} photos). "
        f"Anciennes entrées retirées: {len(removed)}. "
        f"Génération 2015+ active depuis 2020: {len(recent_ids)} modèles avant dédoublonnage. "
        f"Photos retirées: {Counter(m.get('imageStatus', 'sans photo') for m in removed)}"
    )


if __name__ == "__main__":
    main()
