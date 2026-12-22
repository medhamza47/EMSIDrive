"""Fetch free-licensed model photos from Wikimedia Commons for catalog gaps."""

from __future__ import annotations

import html
import json
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image
from io import BytesIO


ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "mobile/assets/vehicles/catalog.json"
ASSET_DIR = ROOT / "mobile/assets/vehicles/cars"
API = "https://commons.wikimedia.org/w/api.php"
HEADERS = {"User-Agent": "EMSIDrive vehicle image catalog (open data research)"}
CARMAX_HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 Chrome/131 Safari/537.36"
    )
}
BLOCKED_TERMS = re.compile(
    r"police|gendarmerie|ambulance|taxi|fire ?brigade|racing|race car|"
    r"interior|engine|dashboard|collection|line.?up|fleet|museum|toy car|"
    r"model car|scale model|lego|drawing|logo|poster|advertisement|"
    r"multiple cars|several cars|two cars|three cars|motorsport|race car|"
    r"rally|rallye|gt3|gt4|lms|cup car|competition|race track|circuit",
    re.IGNORECASE,
)
VARIANT_WORDS = {
    "berline", "sedan", "phev", "hev", "hybrid", "hybride", "electric",
    "electrique", "plug", "in", "suv", "passenger", "combi", "minibus",
    "van", "roadster", "coupe", "cabrio", "convertible", "portes",
    "serie", "série", "series", "new", "phev", "dm", "l",
}
ALLOWED_LICENSES = re.compile(
    r"^(CC0|Public domain|CC BY(?:-SA)?(?: 1\.[0-9]| 2\.[0-9]| 3\.[0-9]| 4\.0)?|"
    r"Creative Commons Attribution(?:-Share Alike)?|GNU Free Documentation License|"
    r"Free Art License|FAL)$",
    re.IGNORECASE,
)


def normalized(value: str) -> str:
    value = unicodedata.normalize("NFKD", value)
    value = "".join(ch for ch in value if not unicodedata.combining(ch))
    return re.sub(r"[^a-z0-9]+", " ", value.casefold()).strip()


def slug(value: str) -> str:
    return normalized(value).replace(" ", "-")


def strip_markup(value: str) -> str:
    return html.unescape(re.sub(r"<[^>]+>", "", value)).strip()


def request_json(params: dict[str, str]) -> dict:
    url = API + "?" + urllib.parse.urlencode(params)
    request = urllib.request.Request(url, headers=HEADERS)
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            if error.code not in (429, 500, 502, 503, 504) or attempt == 3:
                raise
            time.sleep(30 if error.code == 429 else 2 ** (attempt + 1))
    raise RuntimeError("Wikimedia Commons did not respond")


def model_tokens(brand: str, model: str) -> tuple[str, set[str]]:
    brand_key = normalized(brand)
    model_key = normalized(model)
    ignored = VARIANT_WORDS | {"the", "class", "edition"}
    tokens = {token for token in model_key.split() if token not in ignored}
    return brand_key, tokens


def find_image(brand: str, model: str, used_files: set[str]) -> dict | None:
    brand_key, model_tokens_set = model_tokens(brand, model)
    _, search_tokens = model_tokens(brand, model)
    searchable_model = " ".join(sorted(search_tokens)) or model
    search = f"filetype:bitmap {brand} {searchable_model}"
    if brand.casefold() == "mercedes-benz":
        search = f"filetype:bitmap Mercedes {searchable_model}"
    data = request_json(
        {
            "action": "query",
            "generator": "search",
            "gsrsearch": search,
            "gsrnamespace": "6",
            "gsrlimit": "15",
            "prop": "imageinfo",
            "iiprop": "url|extmetadata|mime",
            "iiurlwidth": "720",
            "format": "json",
        }
    )
    pages = list(data.get("query", {}).get("pages", {}).values())
    pages.sort(key=lambda page: page.get("index", 999))
    for page in pages:
        title = page.get("title", "")
        title_key = normalized(title.removeprefix("File:"))
        title_tokens = set(title_key.split())
        compact_title = title_key.replace(" ", "")
        info = (page.get("imageinfo") or [{}])[0]
        metadata = info.get("extmetadata", {})
        mime = info.get("mime", "")
        license_name = strip_markup(metadata.get("LicenseShortName", {}).get("value", ""))
        license_key = license_name.casefold().replace("-", " ")
        license_ok = bool(ALLOWED_LICENSES.match(license_name))
        if not license_ok and "public domain" not in license_key:
            continue
        if mime not in ("image/jpeg", "image/png", "image/webp"):
            continue
        if BLOCKED_TERMS.search(title):
            continue
        if title in used_files:
            continue
        if brand_key not in title_key:
            # Require every meaningful brand word, allowing punctuation changes.
            brand_words = set(brand_key.split())
            mercedes_alias = brand.casefold() == "mercedes-benz" and (
                "mercedes" in title_tokens
            )
            if not mercedes_alias and (
                not brand_words or not brand_words.issubset(title_tokens)
            ):
                continue
        if not model_tokens_set or not all(
            token in title_tokens or token in compact_title
            for token in model_tokens_set
        ):
            continue
        thumb_url = info.get("thumburl") or info.get("url")
        if not thumb_url:
            continue
        try:
            request = urllib.request.Request(thumb_url, headers=HEADERS)
            with urllib.request.urlopen(request, timeout=30) as response:
                raw = response.read()
            image = Image.open(BytesIO(raw)).convert("RGB")
            image.thumbnail((720, 480), Image.Resampling.LANCZOS)
            if image.width < 160 or image.height < 100:
                continue
        except Exception:
            continue
        artist = strip_markup(metadata.get("Artist", {}).get("value", ""))
        license_url = metadata.get("LicenseUrl", {}).get("value", "")
        source = "https://commons.wikimedia.org/wiki/" + urllib.parse.quote(
            title.replace(" ", "_"), safe=":()_,.-"
        )
        return {
            "title": title,
            "image": image,
            "author": artist or "Auteur Wikimedia Commons",
            "license": license_name,
            "licenseUrl": license_url,
            "sourcePage": source,
        }
    return None


def fetch_catalog_image(model: dict) -> dict | None:
    """Fallback to the exact model page already recorded in the catalog."""
    source_page = model.get("sourcePage")
    if not source_page:
        return None
    request = urllib.request.Request(source_page, headers=CARMAX_HEADERS)
    with urllib.request.urlopen(request, timeout=30) as response:
        page = response.read().decode("utf-8", "replace")
    image_match = re.search(
        r'<meta\s+property="og:image"\s+content="([^"]+)"', page
    )
    alt_match = re.search(
        r'<meta\s+property="og:image:alt"\s+content="([^"]+)"', page
    )
    if not image_match:
        return None
    image_url = html.unescape(image_match.group(1))
    image_request = urllib.request.Request(image_url, headers=CARMAX_HEADERS)
    with urllib.request.urlopen(image_request, timeout=30) as response:
        image = Image.open(BytesIO(response.read())).convert("RGB")
    image.thumbnail((720, 480), Image.Resampling.LANCZOS)
    if image.width < 160 or image.height < 100:
        return None
    return {
        "title": html.unescape(alt_match.group(1)) if alt_match else "",
        "image": image,
        "author": "CarMax Maroc",
        "license": "Licence de réutilisation non précisée par la source",
        "licenseUrl": "",
        "sourcePage": source_page,
        "sourceType": "catalog_page",
    }


def main() -> int:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    used_files = {
        item.get("commonsFile")
        for item in catalog.get("images", [])
        if item.get("commonsFile")
    }
    gaps = [model for model in catalog["models"] if not model.get("image")]
    added = 0
    for index, model in enumerate(gaps, start=1):
        brand, name = model["brand"], model["model"]
        try:
            result = find_image(brand, name, used_files)
        except Exception as error:
            print(f"{index}/{len(gaps)} ERROR {brand} {name}: {error}", flush=True)
            result = None
        if result is None:
            try:
                result = fetch_catalog_image(model)
            except Exception as error:
                print(
                    f"{index}/{len(gaps)} SANS PHOTO {brand} {name}: {error}",
                    flush=True,
                )
                continue
        if result is None:
            print(f"{index}/{len(gaps)} SANS PHOTO {brand} {name}", flush=True)
            continue
        filename = f"{slug(brand)}-{slug(name)}.jpg"
        path = ASSET_DIR / filename
        result["image"].save(path, format="JPEG", quality=86, optimize=True)
        model["image"] = f"assets/vehicles/cars/{filename}"
        model["imageStatus"] = (
            "photo_catalogue_source_license_non_precisee"
            if result.get("sourceType") == "catalog_page"
            else "photo_commons_libre"
        )
        catalog["images"].append(
            {
                "brand": brand,
                "model": name,
                "year": None,
                "author": result["author"],
                "license": result["license"],
                "licenseUrl": result["licenseUrl"],
                "sourcePage": result["sourcePage"],
                **(
                    {"commonsFile": result["title"]}
                    if result.get("sourceType") != "catalog_page"
                    else {}
                ),
                "image": f"assets/vehicles/cars/{filename}",
                **(
                    {"sourceType": "CarMax model page"}
                    if result.get("sourceType") == "catalog_page"
                    else {}
                ),
            }
        )
        if result.get("sourceType") != "catalog_page":
            used_files.add(result["title"])
        added += 1
        print(f"{index}/{len(gaps)} OK {brand} {name}", flush=True)
        if added % 10 == 0:
            save_catalog(catalog)
        time.sleep(0.9)
    save_catalog(catalog)
    photo_count = sum(bool(model.get("image")) for model in catalog["models"])
    catalog["photoCoverage"] = {
        **catalog.get("photoCoverage", {}),
        "catalogModels": len(catalog["models"]),
        "photos": photo_count,
        "modelsWithoutPhoto": len(catalog["models"]) - photo_count,
    }
    save_catalog(catalog)
    print(f"Terminé : {photo_count}/{len(catalog['models'])} modèles avec photo.")
    return 0


def save_catalog(catalog: dict) -> None:
    catalog["imageSource"] = (
        "Wikimedia Commons free-licensed images when available; for models without "
        "a matching Commons photo, the image is from its CarMax Maroc model page. "
        "The CarMax reuse license is unspecified."
    )
    CATALOG_PATH.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    sys.exit(main())
