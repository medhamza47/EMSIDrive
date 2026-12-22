"""Find exact, free-licensed photos for current motorcycle models."""
import importlib.util
import argparse
import json
import shutil
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "mobile/assets/vehicles/catalog.json"
PHOTO_DIR = ROOT / "mobile/assets/vehicles/motorcycles"
BASE = "https://raw.githubusercontent.com/vehiclesdb/vehiclesdb/main/catalog/motorcycle/"
HEADERS = {"User-Agent": "EMSIDrive recent motorcycle images/1.0"}
FALSE_MATCHES = {
    ("Kawasaki", "Ninja E-1"),  # The Commons result is a Ninja 650.
    ("MV Agusta", "Dragster R"),  # The Commons result depicts a different Dragster RR.
    ("Miku", "Super"),  # The Commons result is a photo of cosplayers.
    ("Kymco", "Agility +300"),  # The Commons result depicts the Agility 16 300 variant.
    ("Indian", "Roadmaster Limited"),  # Collage, not a single clear motorcycle photo.
    ("Indian", "Scout Bobber Limited"),
    ("Harley-Davidson", "Road Glide 3"),
    ("Cake", "Kalk&"),
    ("Triumph", "Bobber Tfc"),
    ("Harley-Davidson", "Revival"),
    ("Moto Guzzi", "Stelvio Duecento Tributo"),
    ("Moto Guzzi", "V100 Mandello S"),
    ("Ducati", "Panigale V4"),
    ("BMW", "R nineT Urban G/S"),
    ("Vespa", "Sei Giorni"),
    ("Triumph", "Tiger Xca"),
    ("Moto Guzzi", "V7 Stone"),
    ("KTM", "1090 Adventure"),
    ("Aprilia", "Shiver 900"),
    ("Ducati", "Monster 797"),
    ("KTM", "1290 Super Adventure R"),
    ("KTM", "1290 Super Duke GT"),
    ("BMW", "R1200RS"),
    ("Indian", "FTR1200"),
}


def get_json(path):
    req = urllib.request.Request(BASE + path, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=60) as response:
        return json.load(response)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--offset", type=int, default=0,
                        help="skip this many popular recent model records before searching")
    parser.add_argument("--limit", type=int, default=120,
                        help="maximum exact Commons searches")
    args = parser.parse_args()
    rows, makes = get_json("models.json"), get_json("makes.json")
    make_names = {make["id"]: make["name"] for make in makes}
    recent = [row for row in rows if
              (row.get("registration_years") or {}).get("first", 9999) >= 2015
              and (row.get("registration_years") or {}).get("last", 0) >= 2020]
    recent.sort(key=lambda row: (-row.get("popularity", {}).get("mass_decile", 0),
                                 -row.get("popularity", {}).get("global_decile", 0),
                                 row.get("name", "").casefold()))
    data = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    by_id = {model.get("motorcycleId"): model for model in data["models"]
             if model.get("type", "").upper() == "MOTO" and model.get("motorcycleId")}
    spec = importlib.util.spec_from_file_location(
        "vehicle_photo_finder", ROOT / "scripts/fill_vehicle_model_photos.py")
    finder = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(finder)
    finder.ASSET_DIR = PHOTO_DIR
    used = {image.get("commonsFile") for image in data["images"] if image.get("commonsFile")}

    # The Commons title explicitly dates this Orbit II image to 2011.
    removed_files = []
    for model in data["models"]:
        if model.get("type", "").upper() == "MOTO" and model.get("brand") == "SYM" \
                and model.get("model") == "Orbit II 50":
            for image in data["images"]:
                if image.get("type") == "MOTO" and image.get("model") == "Orbit II 50" \
                        and "2011" in image.get("commonsFile", ""):
                    removed_files.append(image.get("image"))
                    model.pop("image", None)
                    model.pop("imageStatus", None)
    data["images"] = [image for image in data["images"] if not (
        image.get("type") == "MOTO" and image.get("model") == "Orbit II 50"
        and "2011" in image.get("commonsFile", ""))]

    for model in data["models"]:
        if (model.get("brand"), model.get("model")) in FALSE_MATCHES:
            model.pop("image", None)
            model.pop("imageStatus", None)
    data["images"] = [image for image in data["images"] if
                       (image.get("brand"), image.get("model")) not in FALSE_MATCHES]

    searched = found = 0
    for row in recent[args.offset:]:
        target = by_id.get(row["id"])
        if not target or target.get("image"):
            continue
        brand = make_names.get(row.get("make_id"), row.get("make_id", "").title())
        model_name = row["name"].strip()
        if (brand, model_name) in FALSE_MATCHES:
            continue
        try:
            result = finder.find_image(brand, model_name, used)
        except Exception as error:
            print(f"Échec {brand} {model_name}: {error}", flush=True)
            result = None
        searched += 1
        if result:
            filename = f"moto-{finder.slug(brand)}-{finder.slug(model_name)}.jpg"
            relative = f"assets/vehicles/motorcycles/{filename}"
            result["image"].save(PHOTO_DIR / filename, format="JPEG", quality=85, optimize=True)
            target.update({"image": relative, "imageStatus": "photo_commons_libre"})
            data["images"].append({
                "brand": brand, "model": model_name, "type": "MOTO", "year": None,
                "author": result["author"], "license": result["license"],
                "licenseUrl": result["licenseUrl"], "sourcePage": result["sourcePage"],
                "commonsFile": result["title"], "image": relative,
            })
            used.add(result["title"])
            found += 1
        if searched % 10 == 0:
            save(data)
            print(f"{searched} recherches, {found} photos récentes ajoutées", flush=True)
        time.sleep(0.5)
        if searched >= args.limit:
            break

    for relative in removed_files:
        if relative:
            path = ROOT / "mobile" / relative
            if path.exists():
                path.unlink()
    # Keep the active app asset folder limited to photos used by the recent catalog.
    motos = [model for model in data["models"] if model.get("type", "").upper() == "MOTO"]
    referenced = {model.get("image") for model in motos if model.get("image")}
    archive = ROOT / "catalog/motorcycle_images_archive"
    archive.mkdir(parents=True, exist_ok=True)
    for path in PHOTO_DIR.iterdir():
        relative = f"assets/vehicles/motorcycles/{path.name}"
        if path.is_file() and relative not in referenced:
            shutil.move(str(path), str(archive / path.name))
    save(data)
    motos = [model for model in data["models"] if model.get("type", "").upper() == "MOTO"]
    print(f"Bilan: {len(motos)} modèles récents, {sum(bool(m.get('image')) for m in motos)} photos; "
          f"{searched} recherches, {found} photos trouvées.")


def save(data):
    motos = [model for model in data["models"] if model.get("type", "").upper() == "MOTO"]
    coverage = data.setdefault("photoCoverage", {})
    coverage["motorcycleModels"] = len(motos)
    coverage["motorcyclePhotos"] = sum(bool(model.get("image")) for model in motos)
    CATALOG_PATH.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
