"""Add free-licensed 50 cc scooter photos and entries to the vehicle catalog.

Images are retrieved from Wikimedia Commons only after checking the file page's
license metadata. The catalog keeps attribution and source links for each file.
"""

from __future__ import annotations

import html
import json
import re
import time
import urllib.error
import urllib.parse
import urllib.request
from io import BytesIO
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "mobile/assets/vehicles/catalog.json"
ASSET_DIR = ROOT / "mobile/assets/vehicles/motorcycles"
API = "https://commons.wikimedia.org/w/api.php"
HEADERS = {"User-Agent": "EMSIDrive vehicle image catalog (Wikimedia Commons attribution)"}

# A practical shortlist of 50 cc scooters that are listed on the Moroccan
# market. It is not a claim of official Marrakech registration rankings.
MODELS = [
    ("Kymco", "Agility 50", "Kymco Agility 50 2T R16+.jpg"),
    ("Kymco", "Carry 50", "Kymco Agility III Carry 50 2027.jpg"),
    (
        "Kymco",
        "City 50",
        "Kymco Agility City 50 Arto Alanenp\u00e4\u00e4.JPG",
    ),
    ("Kymco", "Like 50", "Kymco Like 50.JPG"),
    ("Kymco", "Super 8 50", "Kymco Super 8 50 4T.jpg"),
    ("Peugeot", "Kisbee 50", "Peugeot Kisbee 50 RS.jpg"),
    ("Aprilia", "SR 50", "Aprilia SR 50cc Stealth.jpg"),
    ("Aprilia", "SX 50", "2008 Aprilia SX50.jpg"),
    (
        "Aprilia",
        "RX 50",
        "2017-09-14 (134) Aprilia RX 50 at Bahnhof Loosdorf, Austria.jpg",
    ),
    ("Aprilia", "RS 50", "Aprilia RS-50.jpg"),
    ("Piaggio", "Liberty 50", "Piaggio Liberty 50 in Atripalda (AV).jpg"),
    ("Piaggio", "NRG Power 50", "Piaggio Nrg Power Dt 2006.JPG"),
    ("Piaggio", "Zip 50", "Piaggio Zip 50cc.jpg"),
    ("Piaggio", "Typhoon 50", "Piaggio Typhoon 50.jpg"),
    ("SYM", "Fiddle 50", "SYM Fiddle 50 01.jpg"),
    ("SYM", "Jet 14 50", "SYM Jet 14 Evo 125 2025.jpg"),
    (
        "SYM",
        "Orbit II 50",
        "Paris - Salon de la moto 2011 - SYM - Orbit II 50 2T - 001.jpg",
    ),
    ("SYM", "Symphony 50", "SYM Symphony.jpg"),
    ("Vespa", "Primavera 50", "Vespa Primavera 50 4T 4V seitlich.jpg"),
    ("Vespa", "Sprint 50", "Piaggio Vespa Sprint 125.jpg"),
    ("Yamaha", "PW 50", "Yamaha pw50.jpg"),
    ("Yamaha", "Aerox 50", "Yamaha Aerox 50.jpg"),
]


def strip_html(value: str) -> str:
    return html.unescape(re.sub(r"<[^>]*>", "", value)).strip()


def request_json(params: dict[str, str]) -> dict:
    url = API + "?" + urllib.parse.urlencode(params)
    request = urllib.request.Request(url, headers=HEADERS)
    for attempt in range(5):
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            if error.code != 429 or attempt == 4:
                raise
            time.sleep(3 * (attempt + 1))


def fetch_commons_image(title: str) -> tuple[Image.Image, dict[str, str]]:
    data = request_json(
        {
            "action": "query",
            "titles": f"File:{title}",
            "prop": "imageinfo",
            "iiprop": "url|extmetadata|mime",
            "iiurlwidth": "720",
            "format": "json",
        }
    )
    page = next(iter(data["query"]["pages"].values()))
    info = (page.get("imageinfo") or [{}])[0]
    metadata = info.get("extmetadata", {})
    license_name = strip_html(metadata.get("LicenseShortName", {}).get("value", ""))
    if not info.get("thumburl") or not (
        license_name.startswith("CC BY") or license_name.casefold() == "public domain"
    ):
        raise RuntimeError(f"No acceptable freely licensed image for {title}: {license_name}")
    request = urllib.request.Request(info["thumburl"], headers=HEADERS)
    with urllib.request.urlopen(request, timeout=30) as response:
        image = Image.open(BytesIO(response.read())).convert("RGB")
    image.thumbnail((720, 480), Image.Resampling.LANCZOS)
    source_page = info.get("descriptionurl", "")
    if not source_page:
        raise RuntimeError(f"Missing Commons source page for {title}")
    return image, {
        "author": strip_html(metadata.get("Artist", {}).get("value", "")),
        "license": license_name,
        "licenseUrl": metadata.get("LicenseUrl", {}).get("value", ""),
        "sourcePage": source_page,
    }


def main() -> None:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    models = catalog.setdefault("models", [])
    images = catalog.setdefault("images", [])
    existing = {
        (item.get("type", "VOITURE").upper(), item["brand"].casefold(), item["model"].casefold())
        for item in models
    }

    for brand, model, commons_file in MODELS:
        key = ("MOTO", brand.casefold(), model.casefold())
        if key in existing:
            print(f"Already catalogued: {brand} {model}")
            continue
        time.sleep(1.5)
        image, attribution = fetch_commons_image(commons_file)
        filename = f"moto-{brand}-{model}.jpg".lower().replace(" ", "-")
        relative_path = f"assets/vehicles/motorcycles/{filename}"
        image.save(ASSET_DIR / filename, format="JPEG", quality=84, optimize=True)
        models.append(
            {
                "brand": brand,
                "model": model,
                "type": "MOTO",
                "displacementCc": 50,
                "image": relative_path,
                "imageStatus": "photo_commons_libre",
                **(
                    {
                        "photoNote": (
                            "Image illustrative de la version 125 cc ; aucune photo "
                            "libre de la version 50 cc n'a été trouvée."
                        )
                    }
                    if brand == "SYM" and model == "Jet 14 50"
                    else {}
                ),
                **(
                    {
                        "photoNote": (
                            "Image illustrative de la version 125 cc du même modèle."
                        )
                    }
                    if brand == "Vespa" and model == "Sprint 50"
                    else {}
                ),
            }
        )
        images.append(
            {
                "brand": brand,
                "model": model,
                "type": "MOTO",
                "displacementCc": 50,
                "year": None,
                "author": attribution["author"],
                "license": attribution["license"],
                "licenseUrl": attribution["licenseUrl"],
                "sourcePage": attribution["sourcePage"],
                "commonsFile": f"File:{commons_file}",
                "image": relative_path,
                "imageChanges": "Redimensionnée à 720 px maximum et recompressée en JPEG.",
                **(
                    {
                        "imageNote": (
                            "Illustration d'une version 125 cc ; aucune photo libre "
                            "de la version 50 cc n'a été trouvée."
                        )
                    }
                    if brand == "SYM" and model == "Jet 14 50"
                    else {}
                ),
                **(
                    {
                        "imageNote": (
                            "Illustration d'une version 125 cc du même modèle."
                        )
                    }
                    if brand == "Vespa" and model == "Sprint 50"
                    else {}
                ),
            }
        )
        existing.add(key)
        print(f"Added {brand} {model} ({attribution['license']})")

    catalog["motorcycleMarket"] = {
        "region": "Maroc (sélection utile pour Marrakech)",
        "year": 2026,
        "note": (
            "Les 19 modèles 49–50 cc référencés dans le catalogue marocain "
            "AutoSpot, complétés par des modèles souvent listés d'occasion. "
            "Aucun classement public des immatriculations par modèle à Marrakech "
            "n'a été trouvé."
        ),
        "marketSources": [
            "https://autospot.ma/fr/moto/cylindree/50cc",
            "https://www.leparking-moto.ma/moto-occasion/50cc.html",
            "https://www.leparking-moto.ma/moto-occasion/scooters-50cc.html",
            "https://motopark.ma/collections/gamme-49cc",
        ],
        "imageSource": "Wikimedia Commons; licenses and attribution are stored per image.",
    }
    photos = sum(bool(item.get("image")) for item in models)
    catalog["photoCoverage"] = {
        **catalog.get("photoCoverage", {}),
        "catalogModels": len(models),
        "photos": photos,
        "modelsWithoutPhoto": len(models) - photos,
    }
    CATALOG_PATH.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
