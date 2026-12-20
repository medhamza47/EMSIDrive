"""Include every make and model supplied by the worldwide motorcycle index."""
import json
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "mobile/assets/vehicles/catalog.json"
BASE = "https://raw.githubusercontent.com/vehiclesdb/vehiclesdb/main/catalog/motorcycle/"
HEADERS = {"User-Agent": "EMSIDrive motorcycle catalog integration/1.0"}


def get_json(name):
    request = urllib.request.Request(BASE + name, headers=HEADERS)
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.load(response)


def main():
    makes, source_models = get_json("makes.json"), get_json("models.json")
    names = {make["id"]: make["name"] for make in makes}
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    models = data.setdefault("models", [])
    existing_ids = {model.get("motorcycleId") for model in models if model.get("motorcycleId")}
    existing_names = {(model.get("brand", "").casefold(), model.get("model", "").casefold())
                      for model in models if model.get("type", "").upper() == "MOTO"}
    added = 0
    for row in source_models:
        make_id = row.get("make_id")
        brand = names.get(make_id, make_id.replace("_", " ").title())
        model_name = row.get("name", "").strip()
        if not brand or not model_name:
            continue
        key = (brand.casefold(), model_name.casefold())
        motorcycle_id = row.get("id")
        if motorcycle_id in existing_ids or key in existing_names:
            continue
        years = row.get("registration_years") or {}
        availability = ",".join(item.get("country", "") for item in row.get("availability", []))
        model = {
            "brand": brand,
            "model": model_name,
            "type": "MOTO",
            "motorcycleId": motorcycle_id,
            "modelIndexSource": "https://github.com/vehiclesdb/vehiclesdb",
            "modelIndexLicense": "CC BY 4.0",
            "modelIndexAvailability": availability,
            "registrationYears": years or None,
        }
        models.append(model)
        existing_ids.add(motorcycle_id)
        existing_names.add(key)
        added += 1

    motorcycles = [model for model in models if model.get("type", "").upper() == "MOTO"]
    photos = [model for model in motorcycles if model.get("image")]
    source = data.setdefault("motorcycleCatalogSource", {})
    source.update({
        "name": "VehiclesDB worldwide motorcycle catalog",
        "url": "https://github.com/vehiclesdb/vehiclesdb",
        "version": "2026.12.2",
        "license": "CC BY 4.0",
        "attribution": "Vehicle data by VehiclesDB (vehiclesdb.com)",
        "note": ("Tous les modèles publiés dans l’index mondial, toutes périodes confondues. "
                 "Les photos conservées dans l’application sont limitées aux correspondances "
                 "récentes vérifiées et aux modèles 50 cc marocains."),
    })
    coverage = data.setdefault("photoCoverage", {})
    coverage.update({
        "catalogModels": len(models),
        "photos": sum(bool(model.get("image")) for model in models),
        "modelsWithoutPhoto": sum(not model.get("image") for model in models),
        "motorcycleModels": len(motorcycles),
        "motorcyclePhotos": len(photos),
        "motorcycleModelsFromVehiclesDB": len(source_models),
    })
    CATALOG.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Entrées de source: {len(source_models)}; nouvelles entrées: {added}; "
          f"total app: {len(motorcycles)} motos, {len({m['brand'] for m in motorcycles})} marques, "
          f"{len(photos)} photos gardées.")


if __name__ == "__main__":
    main()
