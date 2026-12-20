"""Import individual models from the user's organized motorcycle list and find photos."""
from __future__ import annotations

import argparse
import importlib.util
import html
import json
import re
import time
import unicodedata
import urllib.parse
import urllib.request
from html.parser import HTMLParser
from io import BytesIO
from PIL import Image
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(r"C:\Users\alima\.gemini\antigravity\scratch\liste_motos.txt")
CATALOG_PATH = ROOT / "mobile/assets/vehicles/catalog.json"
PHOTO_DIR = ROOT / "mobile/assets/vehicles/motorcycles"
SOURCE_LABEL = "liste_motos.txt fournie par l’utilisateur"

BRAND_ALIASES = {
    "HONDA": "Honda", "YAMAHA": "Yamaha", "SUZUKI": "Suzuki", "KAWASAKI": "Kawasaki",
    "DUCATI": "Ducati", "APRILIA": "Aprilia", "MV AGUSTA": "MV Agusta",
    "MOTO GUZZI": "Moto Guzzi", "BENELLI": "Benelli", "BMW MOTORRAD": "BMW",
    "HARLEY-DAVIDSON": "Harley-Davidson", "INDIAN MOTORCYCLE": "Indian",
    "PIAGGIO / VESPA": "Piaggio", "BUELL / EBR": "Buell", "MZ / MUZ (HISTORIQUE)": "MZ",
    "GASGAS (GROUPE KTM)": "GasGas", "LAVERDA (HISTORIQUE)": "Laverda",
    "VICTORY (HISTORIQUE)": "Victory", "ARCH MOTORCYCLE": "Arch Motorcycle",
    "FB MONDIAL": "FB Mondial", "TM RACING": "TM Racing", "MOTO MORINI": "Moto Morini",
    "TRIUMPH": "Triumph", "KTM": "KTM", "SWM": "SWM", "GILERA": "Gilera",
    "CAGIVA": "Cagiva", "BIMOTA": "Bimota", "BETA": "Beta", "FANTIC": "Fantic",
    "BSA": "BSA", "CCM": "CCM", "HOREX": "Horex", "NORTON": "Norton",
}
CATEGORY_LABELS = {
    "sportives", "roadsters", "trails / adventure", "trails", "routières", "routieres",
    "custom / cruiser", "cub / mini-motos / scooters", "cross / enduro", "néo-rétro",
    "neo-rétro", "routières & 3 roues", "scooters", "custom", "cross", "enduro",
    "sportives & routières", "classiques", "cruiser", "heritage / cruiser", "heritage",
    "sport / néo-cruiser", "trail", "touring", "supermotard / enduro / cross",
}


def norm(value: str) -> str:
    value = unicodedata.normalize("NFKD", value)
    value = "".join(ch for ch in value if not unicodedata.combining(ch))
    return re.sub(r"[^a-z0-9]+", " ", value.casefold()).strip()


def split_top_level(value: str, separators: str = ",;|",) -> list[str]:
    result, current, depth = [], [], 0
    for char in value:
        if char == "(":
            depth += 1
        elif char == ")":
            depth = max(0, depth - 1)
        if depth == 0 and char in separators:
            part = "".join(current).strip()
            if part:
                result.append(part)
            current = []
        else:
            current.append(char)
    part = "".join(current).strip()
    if part:
        result.append(part)
    return result


def expand_item(text: str) -> list[str]:
    text = re.sub(r"\s+", " ", text).strip(" .;|\t")
    results: list[str] = []
    for token in split_top_level(text):
        token = token.strip()
        match = re.fullmatch(r"(.+?)\s*\(([^()]*)\)", token)
        if match:
            prefix, inner = match.group(1).strip(), match.group(2).strip()
            results.append(prefix)
            if re.search(r"\b(?:à|to)\b|roues|cc\+|plus gros|groupe|historique|moteur", inner, re.I):
                continue
            options = [part.strip() for part in re.split(r"[,/]", inner) if part.strip()]
            for option in options:
                if option.casefold() in {"sp 1", "sp 2"} and prefix.casefold().startswith("vtr"):
                    results.append(f"VTR1000 {option}")
                elif re.fullmatch(r"\d{2,4}[A-Za-z]{0,2}", option):
                    results.append(f"{prefix} {option}")
                else:
                    results.append(f"{prefix} {option}")
            continue

        slash_parts = [part.strip() for part in re.split(r"\s+/\s+", token) if part.strip()]
        if len(slash_parts) > 1:
            results.append(slash_parts[0])
            first = slash_parts[0]
            family = re.match(r"([A-Za-z]+)(?:\d+.*)?$", first.split()[-1])
            stem = family.group(1) if family else ""
            for part in slash_parts[1:]:
                if re.fullmatch(r"\d{2,4}[A-Za-z]{0,2}", part) and stem:
                    results.append(f"{stem}{part}")
                elif re.fullmatch(r"\d{2,4}[A-Za-z]{0,2}", part):
                    results.append(f"{first} {part}")
                elif re.fullmatch(r"(?:SP|SP-|GT|R|S|F)[ -]?\d+", part, re.I) and re.search(r"\d", first):
                    family_name = re.sub(r"\d.*$", "", first.split()[-1])
                    results.append(f"{family_name} {part}")
                else:
                    results.append(part)
            continue
        results.append(token)
    return [re.sub(r"\s+", " ", item).strip(" .") for item in results if item.strip()]


def lines_to_models() -> list[tuple[str, str]]:
    lines = SOURCE.read_text(encoding="utf-8").splitlines()
    logical_entries: list[str] = []
    current = ""
    in_main_catalog = False
    for raw in lines:
        stripped = raw.strip()
        if "PARTIE 1" in stripped:
            in_main_catalog = True
            continue
        if "PARTIE 2" in stripped:
            if current:
                logical_entries.append(current)
            break
        if not in_main_catalog:
            continue
        if re.fullmatch(r"\[[^]]+\]", stripped) or stripped.startswith("==="):
            if current:
                logical_entries.append(current)
                current = ""
            logical_entries.append(stripped)
            continue
        bullet = re.match(r"^(?:-|\*)\s+(.+)$", stripped)
        if bullet:
            if current:
                logical_entries.append(current)
            current = bullet.group(1).strip()
        elif current and stripped:
            current += " " + stripped
        elif not stripped and current:
            logical_entries.append(current)
            current = ""
    if current:
        logical_entries.append(current)

    pairs: list[tuple[str, str]] = []
    current_brand: str | None = None
    for entry in logical_entries:
        heading = re.fullmatch(r"\[([^]]+)\]", entry)
        if heading:
            label = heading.group(1).upper()
            current_brand = BRAND_ALIASES.get(label, heading.group(1).title())
            continue
        if entry.startswith("==="):
            current_brand = None
            continue
        brand_value_pairs: list[tuple[str, str]] = []
        if current_brand:
            if current_brand.startswith("AUTRES MARQUES") or current_brand == "AUTRES":
                sub = re.match(r"^([^:]+):\s*(.*)$", entry)
                if not sub:
                    continue
                brand_text, values = sub.group(1).strip(), sub.group(2).strip()
                brand_text = re.sub(r"\s*\([^)]*\)$", "", brand_text).strip()
                brand = BRAND_ALIASES.get(brand_text.upper(), brand_text.title())
                if brand_text.casefold() == "scorpa":
                    brand_value_pairs.append(("Scorpa", values))
                    midual = re.search(r"\|\s*Midual:\s*(.*)$", values)
                    if midual:
                        brand_value_pairs.append(("Midual", midual.group(1)))
                        values = values[:midual.start()].strip()
                        brand_value_pairs[0] = ("Scorpa", values)
                else:
                    brand_value_pairs.append((brand, values))
            else:
                if ":" not in entry:
                    continue
                label, values = entry.split(":", 1)
                label = label.strip()
                if label.casefold() in CATEGORY_LABELS:
                    brand_value_pairs.append((current_brand, values.strip()))
                elif current_brand == "KTM" and label.casefold() in {"duke", "adventure"}:
                    for part in split_top_level(values):
                        for model in expand_item(part):
                            brand_value_pairs.append(("KTM", f"{label} {model}"))
                elif current_brand == "TRIUMPH" and label.casefold() in {"rocket iii / rocket 3"}:
                    brand_value_pairs.append(("Triumph", "Rocket III"))
                    brand_value_pairs.append(("Triumph", "Rocket 3"))
                else:
                    continue
        else:
            match = re.match(r"^([^:]+):\s*(.*)$", entry)
            if not match:
                continue
            brand_text, values = match.group(1).strip(), match.group(2).strip()
            if brand_text.casefold() in {"france", "espagne", "suède", "europe centrale / russie"}:
                continue
            if brand_text.casefold() == "bajaj / tvs / hero (inde)" or brand_text.casefold() == "bajaj / tvs / hero":
                for brand, expr in (("Bajaj", "Pulsar / Dominar 400"), ("TVS", "Apache"), ("Hero", "XPulse 200")):
                    brand_value_pairs.append((brand, expr))
            elif brand_text.casefold().startswith("piaggio / vespa"):
                brand_value_pairs.extend([("Vespa", "50, PX, Primavera, Sprint, GTS 125/300"),
                                          ("Piaggio", "MP3, Beverly, Liberty, Zip 50")])
            elif brand_text.casefold().startswith("kymco & sym"):
                brand_value_pairs.extend([("Kymco", "AK 550, Xciting, Downtown, Agility, CV3"),
                                          ("SYM", "Maxsym TL, Cruisym, Joymax, Jet")])
            else:
                brand_text = re.sub(r"\s*\([^)]*\)$", "", brand_text).strip()
                brand = BRAND_ALIASES.get(brand_text.upper(), brand_text.title())
                brand_value_pairs.append((brand, values))
        for brand, expression in brand_value_pairs:
            for model in expand_item(expression):
                if model and not model.casefold().startswith(("gammes ", "ex. ", "motos à moteur")):
                    pairs.append((brand, model))
    unique = []
    seen = set()
    for brand, model in pairs:
        key = (norm(brand), norm(model))
        if not key[0] or not key[1] or key in seen or len(model) > 90:
            continue
        seen.add(key)
        unique.append((brand, model))
    return unique


def photo_finder():
    spec = importlib.util.spec_from_file_location(
        "vehicle_photo_finder", ROOT / "scripts/fill_vehicle_model_photos.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.ASSET_DIR = PHOTO_DIR
    return module


class CommonsHTMLParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.results = []
        self.current = None
        self.capture_license = False
        self.license = ""
        self.image_url = ""

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = attrs.get("class", "").split()
        if tag == "li" and "mw-search-result" in classes:
            self.current = {}
        if self.current is not None:
            if tag == "a" and attrs.get("href", "").startswith("/wiki/File:"):
                self.current["url"] = "https://commons.wikimedia.org" + attrs["href"]
                self.current["title"] = attrs.get("title", "").removeprefix("File:")
            if tag == "img" and attrs.get("src"):
                self.current["thumb"] = attrs["src"].replace("120px-", "900px-").replace("250px-", "900px-")
        if "licensetpl_short" in classes:
            self.capture_license = True
        if tag == "meta" and attrs.get("property") == "og:image":
            self.image_url = attrs.get("content", "")

    def handle_data(self, data):
        if self.current is not None:
            self.current["text"] = self.current.get("text", "") + " " + data
        if self.capture_license:
            self.license += data

    def handle_endtag(self, tag):
        if tag == "span" and self.capture_license:
            self.capture_license = False
        if tag == "li" and self.current is not None:
            if self.current.get("title"):
                self.results.append(self.current)
            self.current = None


def find_commons_html_image(brand: str, model: str, used: set[str]) -> dict | None:
    """Find a model-titled Commons image through the server-rendered search page."""
    brand_norm, model_norm = norm(brand), norm(model)
    brand_tokens = set(brand_norm.split())
    model_tokens = set(model_norm.split())
    ignored = {"motorcycle", "motorcycles", "moto", "bike", "the", "and"}
    model_tokens -= ignored
    ordered_parts = model_norm.split()
    # Keep displacement / variant codes exact even on the family-name fallback.
    # This prevents an MT-15, for example, being assigned to the MT-07 model.
    required_numeric = {token for token in ordered_parts if re.search(r"\d", token)}
    category = re.sub(r"[^A-Za-z0-9]+", "_", f"{brand}_{model}").strip("_")
    queries = [("category", f"https://commons.wikimedia.org/wiki/Category:{category}", set(ordered_parts))]
    queries.extend(("search", f"{brand} {' '.join(ordered_parts[:end])}", set(ordered_parts[:end]))
                   for end in range(len(ordered_parts), 0, -1))
    for kind, query, active_tokens in queries:
        try:
            if kind == "category":
                request = urllib.request.Request(query, headers={"User-Agent": "Mozilla/5.0 EMSIDrive public photo catalog"})
                with urllib.request.urlopen(request, timeout=25) as response:
                    source_html = response.read().decode("utf-8", "replace")
                results = []
                for block in re.findall(r'<li class="gallerybox[^>]*>.*?</li>', source_html, re.S):
                    link = re.search(r'<a href="(/wiki/File:[^"]+)"[^>]*>', block)
                    thumb = re.search(r'<img[^>]+src="([^"]+)"', block)
                    if link:
                        title = urllib.parse.unquote(link.group(1).split("/wiki/File:", 1)[1]).replace("_", " ")
                        text = html.unescape(re.sub(r"<[^>]+>", " ", block))
                        results.append({"url": "https://commons.wikimedia.org" + link.group(1),
                                        "title": title, "thumb": html.unescape(thumb.group(1)).replace("250px-", "900px-") if thumb else "",
                                        "text": text})
            else:
                params = urllib.parse.urlencode({"title": "Special:Search", "search": query, "ns6": "1"})
                request = urllib.request.Request(
                    "https://commons.wikimedia.org/w/index.php?" + params,
                    headers={"User-Agent": "Mozilla/5.0 EMSIDrive public photo catalog"},
                )
                with urllib.request.urlopen(request, timeout=25) as response:
                    parser = CommonsHTMLParser()
                    parser.feed(response.read().decode("utf-8", "replace"))
                    results = parser.results
        except Exception as error:
            if kind == "category":
                continue
            print(f"Commons indisponible ({brand} {model}): {error}", flush=True)
            return None
        for item in results:
            title = item.get("title", "")
            title_norm = norm(title)
            evidence = norm(title + " " + item.get("text", ""))
            title_tokens = set(evidence.split())
            compact = evidence.replace(" ", "")
            if item.get("url") in used:
                continue
            if brand_tokens and not (brand_tokens <= title_tokens or
                                     " ".join(sorted(brand_tokens)) in title_norm):
                # Combined brands in the list can match either named marque.
                if not any(token in title_tokens for token in brand_tokens):
                    continue
            # Exact model title match first; for a numeric derivative, allow
            # the family photo only when the image title names that family.
            if not all(t in title_tokens or t in compact for t in active_tokens):
                continue
            title_compact = title_norm.replace(" ", "")
            if not all(t in title_compact for t in required_numeric):
                continue
            if re.search(r"logo|drawing|diagram|engine|cutaway|toy|model kit|poster|parts|wheel only", title, re.I):
                continue
            page_request = urllib.request.Request(item["url"], headers={"User-Agent": "Mozilla/5.0 EMSIDrive public photo catalog"})
            try:
                with urllib.request.urlopen(page_request, timeout=25) as response:
                    page_parser = CommonsHTMLParser()
                    page_parser.feed(response.read().decode("utf-8", "replace"))
            except Exception:
                continue
            license_text = page_parser.license.strip()
            if not re.fullmatch(r"(?:CC0|CC BY(?:-SA)?(?: 1\.0| 2\.0| 2\.5| 3\.0| 4\.0)?|Public domain|GFDL|GNU Free Documentation License|FAL|Free Art License)", license_text, re.I):
                continue
            url = page_parser.image_url or item.get("thumb")
            if not url:
                continue
            try:
                image_request = urllib.request.Request(
                    url, headers={"User-Agent": "EMSIDrive open vehicle photo catalog"})
                with urllib.request.urlopen(image_request, timeout=25) as response:
                    image = Image.open(BytesIO(response.read())).convert("RGB")
                image.thumbnail((900, 650), Image.Resampling.LANCZOS)
                if image.width < 180 or image.height < 120:
                    continue
            except Exception:
                continue
            lic_upper = license_text.upper()
            if lic_upper == "CC0":
                lic_url = "https://creativecommons.org/publicdomain/zero/1.0/"
            elif "GFDL" in lic_upper or "GNU FREE" in lic_upper:
                lic_url = "https://www.gnu.org/licenses/fdl-1.3.html"
            elif lic_upper in {"FAL", "FREE ART LICENSE"}:
                lic_url = "https://artlibre.org/licence/lal/en/"
            else:
                lic_slug = "by-sa" if "BY-SA" in lic_upper else "by"
                version = re.search(r"\d\.\d", license_text)
                lic_url = f"https://creativecommons.org/licenses/{lic_slug}/{version.group(0) if version else '4.0'}/"
            return {
                "title": title, "image": image,
                "author": "Attribution indiquée sur la page Wikimedia Commons",
                "license": license_text,
                "licenseUrl": lic_url,
                "sourcePage": item["url"],
            }
    return None


def save(data: dict) -> None:
    motorcycles = [m for m in data["models"] if m.get("type", "").upper() == "MOTO"]
    coverage = data.setdefault("photoCoverage", {})
    coverage.update({
        "catalogModels": len(data["models"]),
        "photos": sum(bool(m.get("image")) for m in data["models"]),
        "modelsWithoutPhoto": sum(not m.get("image") for m in data["models"]),
        "motorcycleModels": len(motorcycles),
        "motorcyclePhotos": sum(bool(m.get("image")) for m in motorcycles),
    })
    CATALOG_PATH.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--photo-limit", type=int, default=0,
                        help="maximum Commons photo searches; 0 means all missing listed models")
    parser.add_argument("--models-only", action="store_true",
                        help="add the models to the catalog and skip photo searches")
    args = parser.parse_args()
    pairs = lines_to_models()
    data = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    desired_keys = {(norm(brand), norm(model_name)) for brand, model_name in pairs}
    # Drop only the ad-hoc records from the earlier parser pass. Existing
    # VehiclesDB records have a motorcycleId and remain part of the catalog.
    before = len(data["models"])
    data["models"] = [
        model for model in data["models"]
        if not (model.get("userProvidedList") == SOURCE_LABEL
                and not model.get("motorcycleId")
                and (norm(model.get("brand", "")), norm(model.get("model", ""))) not in desired_keys)
    ]
    cleaned = before - len(data["models"])
    untagged = 0
    for model in data["models"]:
        key = (norm(model.get("brand", "")), norm(model.get("model", "")))
        if model.get("userProvidedList") == SOURCE_LABEL and key not in desired_keys:
            model.pop("userProvidedList", None)
            untagged += 1
    by_key = {(norm(model.get("brand", "")), norm(model.get("model", ""))): model
              for model in data["models"] if model.get("type", "").upper() == "MOTO"}
    requested = []
    added = 0
    for brand, model_name in pairs:
        key = (norm(brand), norm(model_name))
        existing = by_key.get(key)
        if existing:
            existing["userProvidedList"] = SOURCE_LABEL
            requested.append(existing)
            continue
        model = {
            "brand": brand,
            "model": model_name,
            "type": "MOTO",
            "userProvidedList": SOURCE_LABEL,
        }
        data["models"].append(model)
        by_key[key] = model
        requested.append(model)
        added += 1
    save(data)
    print(f"Entrées de la liste: {len(pairs)}; anciennes entrées temporaires retirées: {cleaned}; "
          f"marqueurs obsolètes retirés: {untagged}; nouvelles fiches: {added}; "
          f"modèles retenus pour photo: {sum(not m.get('image') for m in requested)}", flush=True)
    if args.models_only:
        return

    targets = [model for model in requested if not model.get("image")]
    if args.photo_limit > 0:
        targets = targets[:args.photo_limit]
    finder = photo_finder()
    used = {value for item in data.get("images", [])
            for value in (item.get("commonsFile"), item.get("sourcePage")) if value}
    searched = found = 0
    for model in targets:
        try:
            result = find_commons_html_image(model["brand"], model["model"], used)
        except Exception as error:
            print(f"Échec {model['brand']} {model['model']}: {error}", flush=True)
            result = None
        searched += 1
        if result:
            filename = f"moto-{finder.slug(model['brand'])}-{finder.slug(model['model'])}.jpg"
            relative = f"assets/vehicles/motorcycles/{filename}"
            result["image"].save(PHOTO_DIR / filename, format="JPEG", quality=85, optimize=True)
            model["image"] = relative
            model["imageStatus"] = "photo_openverse_cc"
            data["images"].append({
                "brand": model["brand"], "model": model["model"], "type": "MOTO", "year": None,
                "author": result["author"], "license": result["license"],
                "licenseUrl": result["licenseUrl"], "sourcePage": result["sourcePage"],
                "commonsFile": result["title"], "image": relative,
            })
            used.add(result["sourcePage"])
            found += 1
        if searched % 10 == 0:
            save(data)
            print(f"Photos: {searched}/{len(targets)} recherches, {found} trouvées", flush=True)
        time.sleep(0.5)
    save(data)
    missing = sum(not model.get("image") for model in requested)
    print(f"Terminé: {searched} recherches, {found} photos trouvées, "
          f"{missing} modèles de la liste sans photo libre correspondante.")


if __name__ == "__main__":
    main()
