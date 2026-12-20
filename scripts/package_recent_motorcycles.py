"""Package current motorcycle photos with model and license metadata."""
import csv
import io
import json
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "mobile/assets/vehicles/catalog.json"
OUT = ROOT / "catalog/EMSIDrive_catalogue_motos_mondial.zip"


def main():
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    models = [model for model in data["models"] if model.get("type", "").upper() == "MOTO"]
    photos = [model for model in models if model.get("image")]
    moto_images = [image for image in data["images"] if image.get("type") == "MOTO"]
    by_key = {(image.get("brand", "").casefold(), image.get("model", "").casefold()): image
              for image in moto_images}
    readme = (
        "EMSIDrive — motos récentes\n\n"
        f"Catalogue filtré : {len(models)} modèles et {len({m['brand'] for m in models})} marques.\n"
        f"Photos libres vérifiées incluses : {len(photos)}.\n"
        "Les modèles sans photo restent dans la liste des modèles, sans image inventée.\n"
        "La sélection de modèles suit les années d’immatriculation indiquées dans VehiclesDB.\n"
        "Voir credits.csv pour les auteurs, licences et liens de chaque image.\n"
        "Données modèles VehiclesDB, licence CC BY 4.0.\n"
    )
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(OUT, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=8) as archive:
        archive.writestr("README.txt", readme)
        model_csv = io.StringIO(newline="")
        writer = csv.writer(model_csv)
        writer.writerow(["Marque", "Modèle", "ID VehiclesDB", "Disponibilité", "Présence Marrakech", "Sources locales", "Photo incluse"])
        for model in models:
            writer.writerow([model.get("brand", ""), model.get("model", ""),
                             model.get("motorcycleId", ""),
                             model.get("modelIndexAvailability", ""),
                             "oui" if model.get("marrakechListed") or model.get("marrakechSources") else "",
                             " | ".join(model.get("marrakechSources", [])),
                             "oui" if model.get("image") else "non"])
        archive.writestr("motorcycles.csv", model_csv.getvalue().encode("utf-8-sig"))
        credits_csv = io.StringIO(newline="")
        writer = csv.writer(credits_csv)
        writer.writerow(["Marque", "Modèle", "Fichier", "Auteur", "Licence", "Lien licence", "Source"])
        for model in photos:
            image = by_key.get((model["brand"].casefold(), model["model"].casefold()), {})
            filename = Path(model["image"]).name
            archive.write(ROOT / "mobile" / model["image"], f"photos/{filename}")
            writer.writerow([model["brand"], model["model"], filename,
                             image.get("author", ""), image.get("license", ""),
                             image.get("licenseUrl", ""), image.get("sourcePage", "")])
        archive.writestr("credits.csv", credits_csv.getvalue().encode("utf-8-sig"))
    print(f"{OUT} — {len(models)} modèles, {len(photos)} photos")


if __name__ == "__main__":
    main()
