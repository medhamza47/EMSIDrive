"""Remove known wrong/dated photo matches from the current motorcycle catalog."""
import json
import shutil
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "mobile/assets/vehicles/catalog.json"
PHOTO_DIR = ROOT / "mobile/assets/vehicles/motorcycles"
FALSE_MATCHES = {
    ("Kawasaki", "Ninja E-1"),
    ("MV Agusta", "Dragster R"),
    ("Miku", "Super"),
    ("Kymco", "Agility +300"),
    ("Indian", "Roadmaster Limited"),  # Collage, not a single clear motorcycle photo.
    ("Indian", "Scout Bobber Limited"),
    ("Harley-Davidson", "Road Glide 3"),
    ("Indian", "Roadmaster Dark Horse"),
    ("Kymco", "Agility 50"),  # The only photo found is explicitly the older 2T version.
    ("Indian", "Challenger Dark Horse"),  # Composite image.
    ("Indian", "Challenger Limited"),  # The image shows a different Challenger trim in a composite.
    ("Morbidelli", "T352X"),  # Composite showroom image.
    ("KTM", "1390 Super Adventure R"),  # Multiple motorcycles in the frame.
    ("Yamaha", "Xtz"),  # XTZ 660 image is an older generation.
    ("Zero Motorcycles", "DSR"),  # The available photo is dated 2018.
    ("Triumph", "Speed Triple S"),  # Discontinued S trim, not a current model image.
    ("Cake", "Kalk&"),  # The available photo is for an older product line.
    ("Triumph", "Bobber Tfc"),  # Limited 2019-era trim.
    ("Harley-Davidson", "Revival"),  # Older limited model.
    ("Moto Guzzi", "Stelvio Duecento Tributo"),  # Close-up, not a full motorcycle photo.
    ("Moto Guzzi", "V100 Mandello S"),  # Rider's-eye close-up, not a full motorcycle photo.
    ("Ducati", "Panigale V4"),  # Photo shows an earlier generation.
    ("BMW", "R nineT Urban G/S"),  # Older generation.
    ("Vespa", "Sei Giorni"),  # Older limited edition.
    ("Triumph", "Tiger Xca"),  # Older discontinued trim.
    ("Moto Guzzi", "V7 Stone"),  # Close-up only, without the full motorcycle.
    ("KTM", "1090 Adventure"),  # Older discontinued generation.
    ("Aprilia", "Shiver 900"),  # Discontinued model.
    ("Ducati", "Monster 797"),  # Older discontinued model.
    ("KTM", "1290 Super Adventure R"),  # Previous generation, replaced by the newer 1390 range.
    ("KTM", "1290 Super Duke GT"),  # Older generation.
    ("BMW", "R1200RS"),  # Replaced by the newer R1250/R1300 generations.
    ("Indian", "FTR1200"),  # Older discontinued model.
}
REMOVE_FROM_CATALOG = {("Morgan", "3 Wheeler")}
KEEP_50CC = {
    ("kymco", "agility 50"), ("peugeot", "kisbee 50"), ("piaggio", "zip 50"),
    ("sym", "orbit ii 50"), ("sym", "symphony 50"), ("yamaha", "aerox 50"),
}


def main():
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    request = urllib.request.Request(
        "https://raw.githubusercontent.com/vehiclesdb/vehiclesdb/main/catalog/motorcycle/models.json",
        headers={"User-Agent": "EMSIDrive motorcycle catalog cleanup"},
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        source_models = json.load(response)
    source_by_id = {item["id"]: item for item in source_models}
    dated_files = set()
    for model in data["models"]:
        if (model.get("brand"), model.get("model")) in FALSE_MATCHES:
            model.pop("image", None)
            model.pop("imageStatus", None)
        if model.get("brand") == "SYM" and model.get("model") == "Orbit II 50":
            model.pop("image", None)
            model.pop("imageStatus", None)
    removed_models = [model for model in data["models"] if
                      (model.get("brand"), model.get("model")) in REMOVE_FROM_CATALOG]
    for model in removed_models:
        if model.get("image"):
            dated_files.add(model["image"])
    data["models"] = [model for model in data["models"] if
                       (model.get("brand"), model.get("model")) not in REMOVE_FROM_CATALOG]
    # Retain worldwide model names, while keeping app photos recent and verified.
    for model in data["models"]:
        if model.get("type", "").upper() != "MOTO" or not model.get("image"):
            continue
        source_model = source_by_id.get(model.get("motorcycleId"))
        years = (source_model or {}).get("registration_years") or {}
        keep_recent = years.get("first", 9999) >= 2015 and years.get("last", 0) >= 2020
        key = (model.get("brand", "").casefold(), model.get("model", "").casefold())
        if not keep_recent and key not in KEEP_50CC \
                and not (model.get("marrakechListed") or model.get("marrakechSources")):
            dated_files.add(model["image"])
            model.pop("image", None)
            model.pop("imageStatus", None)
    for image in data["images"]:
        if (image.get("brand"), image.get("model")) in FALSE_MATCHES:
            dated_files.add(image.get("image"))
        if image.get("brand") == "SYM" and image.get("model") == "Orbit II 50" \
                and "2011" in image.get("commonsFile", ""):
            dated_files.add(image.get("image"))
    data["images"] = [image for image in data["images"] if
                       (image.get("brand"), image.get("model")) not in FALSE_MATCHES
                       and (image.get("brand"), image.get("model")) not in REMOVE_FROM_CATALOG
                       and ((image.get("type", "").upper() != "MOTO")
                            or (next((m.get("image") for m in data["models"]
                                      if m.get("type", "").upper() == "MOTO"
                                      and m.get("brand", "").casefold() == image.get("brand", "").casefold()
                                      and m.get("model", "").casefold() == image.get("model", "").casefold()), None)
                                is not None))
                       and not (image.get("brand") == "SYM" and image.get("model") == "Orbit II 50"
                                and "2011" in image.get("commonsFile", ""))]
    motos = [model for model in data["models"] if model.get("type", "").upper() == "MOTO"]
    referenced = {model.get("image") for model in motos if model.get("image")}
    archive = ROOT / "catalog/motorcycle_images_archive"
    archive.mkdir(parents=True, exist_ok=True)
    for path in PHOTO_DIR.iterdir():
        relative = f"assets/vehicles/motorcycles/{path.name}"
        if path.is_file() and relative not in referenced:
            shutil.move(str(path), str(archive / path.name))
    for relative in dated_files:
        if relative:
            path = ROOT / "mobile" / relative
            if path.exists():
                path.unlink()
    coverage = data.setdefault("photoCoverage", {})
    coverage["catalogModels"] = len(data["models"])
    coverage["photos"] = sum(bool(model.get("image")) for model in data["models"])
    coverage["modelsWithoutPhoto"] = sum(not model.get("image") for model in data["models"])
    coverage["motorcycleModels"] = len(motos)
    coverage["motorcyclePhotos"] = sum(bool(model.get("image")) for model in motos)
    data.setdefault("motorcycleCatalogSource", {})["note"] = (
        "Tous les modèles présents dans l’index mondial sont listés, toutes périodes confondues. "
        "Les photos de l’application sont limitées aux correspondances récentes vérifiées, "
        "avec six références de scooters 50 cc marocains."
    )
    CATALOG.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(motos)} motos, {coverage['motorcyclePhotos']} photos conservées. "
          f"Images inutilisées archivées hors des assets de l'application.")


if __name__ == "__main__":
    main()
