"""Add models in publicly listed motorcycle catalogs with Marrakech presence."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "mobile/assets/vehicles/catalog.json"

# Public model lists of dealers/manufacturers whose sources confirm Marrakech presence.
LOCAL_CATALOGS = {
    "CFMOTO": {
        "url": "https://cfmoto.ma/modeles/motocycle/trail",
        "models": [
            "1000 MT-X", "550MT", "450 MT", "800 MT ES", "800 MT-X", "800 MT Explore",
            "700 MT", "250 Dual", "250 CL-C", "700 CL-X Adventure", "450 CL-C",
            "300 CL-X", "700 CL-X Sport", "700 CL-X Heritage", "450 CL-C Bobber",
            "250 NK", "675 NK", "800NK Sport", "125NK", "650NK", "450 NK", "300NK",
            "675 SRR", "300SR", "250 SR", "450SR-S", "450SR", "150 Aura",
        ],
    },
    "KOVE": {
        "url": "https://kovemoto.ma/concession-kove-marrakech/",
        "models": [
            "800X Rally", "800X Pro", "800X Touring", "625X Pro", "625X Max", "510X",
            "450 Rally", "MX450 Cross R", "MX250", "250R", "250RR", "350R", "350RR",
            "NK 321R", "625V Lancer",
        ],
    },
    "Suzuki": {
        "url": "https://suzuki-moto.ma/adresse/",
        "models": [
            "GSX S1000GX", "V-Strom 1050DE", "V-Strom 1050XT", "V-Strom 800DE",
            "V-Strom 650XT", "Hayabusa", "GSX-S1000GT", "GSX-R1000", "GSX-R750",
            "GSX-R600", "Katana", "GSX-S1000", "GSX-8S", "SV 650X", "SV650",
            "Burgman 400", "DR-Z125", "DR-Z400SM", "DR650SE", "DR-Z50",
        ],
    },
    "MOTARD": {
        "url": "https://motopark.ma/collections/motos",
        "models": [
            "SuperCUB 49cc V8", "SuperCUB 49cc V4s", "CR50 49cc", "XDV 200", "VMAX 200",
            "VMAX 300", "Scooter 49cc Panamera", "Victoria 125", "Victoria 300", "Fifty 49cc",
            "SuperCUB 49cc V10", "SuperCUB 49cc V6", "SuperCUB 49cc V4", "XDV 300", "Cuxi 49cc",
        ],
    },
    "SYM": {
        "url": "https://www.cherkomotos.ma/motos",
        "models": [
            "NHT 200", "NHT 300", "Husky ADV 200", "JET 14", "Joyride 300", "Symphony ST 50 New",
            "ORBIT DX 50", "Maxsym TL508", "ADX TG 400",
        ],
    },
    "QJMotor": {
        "url": "https://www.cherkomotos.ma/boutique?cat=MOTO&categoryId=2",
        "models": ["Reale 150"],
    },
    "TAILG": {
        "url": "https://www.cherkomotos.ma/boutique?cat=MOTO&categoryId=3",
        "models": ["D90", "D90 Plus", "D3000", "D100", "Nova", "Star", "Vega"],
    },
}

OTHER_MARRAKECH_MARKS = {
    "Loncin": "https://skbt.ma/",
    "Italo": "https://skbt.ma/nos-marques/",
    "Rymco": "https://skbt.ma/nos-marques/",
    "Cimatti": "https://skbt.ma/nos-marques/",
    "Italika": "https://skbt.ma/nos-marques/",
    "SUM": "https://skbt.ma/nos-marques/",
    "VOLT": "https://skbt.ma/nos-marques/",
    "Kymco": "https://www.kerix.net/fr/annuaire-entreprise/culture-moto",
    "Longjia": "https://www.kerix.net/fr/annuaire-entreprise/culture-moto",
    "Zontes": "https://www.kerix.net/fr/annuaire-entreprise/culture-moto",
}


def main():
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    models = data["models"]
    existing = {(model.get("brand", "").casefold(), model.get("model", "").casefold())
                for model in models if model.get("type", "").upper() == "MOTO"}
    added = []
    source_rows = []
    for brand, catalog in LOCAL_CATALOGS.items():
        source_rows.append({"brand": brand, "url": catalog["url"], "scope": "présence commerciale documentée à Marrakech"})
        for model_name in catalog["models"]:
            key = (brand.casefold(), model_name.casefold())
            if key in existing:
                # Add local evidence to a matching worldwide record without changing its photo.
                record = next((item for item in models if item.get("type", "").upper() == "MOTO"
                               and item.get("brand", "").casefold() == key[0]
                               and item.get("model", "").casefold() == key[1]), None)
                if record:
                    record.setdefault("marrakechSources", []).append(catalog["url"])
                continue
            item = {
                "brand": brand,
                "model": model_name,
                "type": "MOTO",
                "marrakechListed": True,
                "marrakechSources": [catalog["url"]],
            }
            models.append(item)
            existing.add(key)
            added.append(item)
    for brand, url in OTHER_MARRAKECH_MARKS.items():
        source_rows.append({"brand": brand, "url": url,
                            "scope": "marque proposée par un distributeur ou revendeur de Marrakech"})
    data["marrakechMotorcycleSources"] = source_rows
    motos = [item for item in models if item.get("type", "").upper() == "MOTO"]
    data["photoCoverage"]["catalogModels"] = len(models)
    data["photoCoverage"]["photos"] = sum(bool(item.get("image")) for item in models)
    data["photoCoverage"]["modelsWithoutPhoto"] = sum(not item.get("image") for item in models)
    data["photoCoverage"]["motorcycleModels"] = len(motos)
    data["photoCoverage"]["motorcyclePhotos"] = sum(bool(item.get("image")) for item in motos)
    data.setdefault("motorcycleCatalogSource", {})["localScope"] = (
        "Modèles repérés dans les catalogues publics de vendeurs/distributeurs ayant une présence à Marrakech. "
        "Les listes ne garantissent pas le stock du jour."
    )
    CATALOG.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Modèles ajoutés: {len(added)}; marques locales sources: {len(LOCAL_CATALOGS) + len(OTHER_MARRAKECH_MARKS)}; "
          f"catalogue total: {len(motos)} motos, {len({m['brand'] for m in motos})} marques.")


if __name__ == "__main__":
    main()
