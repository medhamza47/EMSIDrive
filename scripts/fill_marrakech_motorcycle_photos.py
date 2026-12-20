"""Find libre licensed exact model photos for Marrakech dealer catalog additions."""
import importlib.util
import json
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "mobile/assets/vehicles/catalog.json"
PHOTO_DIR = ROOT / "mobile/assets/vehicles/motorcycles"


def main():
    data = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    spec = importlib.util.spec_from_file_location(
        "vehicle_photo_finder", ROOT / "scripts/fill_vehicle_model_photos.py")
    finder = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(finder)
    finder.ASSET_DIR = PHOTO_DIR
    used = {image.get("commonsFile") for image in data["images"] if image.get("commonsFile")}
    candidates = [model for model in data["models"] if
                  model.get("type", "").upper() == "MOTO"
                  and (model.get("marrakechListed") or model.get("marrakechSources"))
                  and not model.get("image")]
    found = 0
    for index, model in enumerate(candidates, 1):
        try:
            result = finder.find_image(model["brand"], model["model"], used)
        except Exception as error:
            print(f"Erreur {model['brand']} {model['model']}: {error}", flush=True)
            result = None
        if result:
            filename = f"moto-{finder.slug(model['brand'])}-{finder.slug(model['model'])}.jpg"
            relative = f"assets/vehicles/motorcycles/{filename}"
            result["image"].save(PHOTO_DIR / filename, format="JPEG", quality=85, optimize=True)
            model["image"] = relative
            model["imageStatus"] = "photo_commons_libre"
            data["images"].append({
                "brand": model["brand"], "model": model["model"], "type": "MOTO",
                "year": None, "author": result["author"], "license": result["license"],
                "licenseUrl": result["licenseUrl"], "sourcePage": result["sourcePage"],
                "commonsFile": result["title"], "image": relative,
            })
            used.add(result["title"])
            found += 1
        if index % 10 == 0:
            save(data)
            print(f"{index}/{len(candidates)} modèles locaux recherchés, {found} photos ajoutées", flush=True)
        time.sleep(0.5)
    save(data)
    print(f"Photos locales ajoutées: {found}/{len(candidates)} modèles cherchés")


def save(data):
    models = data["models"]
    motos = [model for model in models if model.get("type", "").upper() == "MOTO"]
    coverage = data.setdefault("photoCoverage", {})
    coverage.update({
        "catalogModels": len(models),
        "photos": sum(bool(model.get("image")) for model in models),
        "modelsWithoutPhoto": sum(not model.get("image") for model in models),
        "motorcycleModels": len(motos),
        "motorcyclePhotos": sum(bool(model.get("image")) for model in motos),
    })
    CATALOG_PATH.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
