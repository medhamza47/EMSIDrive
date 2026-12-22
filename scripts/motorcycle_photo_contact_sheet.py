"""Create a temporary contact sheet for reviewing active motorcycle photos."""
import json
from pathlib import Path
from PIL import Image, ImageDraw

root = Path(__file__).resolve().parents[1]
data = json.loads((root / "mobile/assets/vehicles/catalog.json").read_text(encoding="utf-8"))
models = [m for m in data["models"] if m.get("type", "").upper() == "MOTO" and m.get("image")]
thumb_w, thumb_h, label_h, cols = 250, 170, 42, 3
rows = (len(models) + cols - 1) // cols
sheet = Image.new("RGB", (cols * thumb_w, rows * (thumb_h + label_h)), "white")
draw = ImageDraw.Draw(sheet)
for index, model in enumerate(models):
    image_path = root / "mobile" / model["image"]
    image = Image.open(image_path).convert("RGB")
    image.thumbnail((thumb_w - 12, thumb_h - 12))
    x, y = (index % cols) * thumb_w, (index // cols) * (thumb_h + label_h)
    sheet.paste(image, (x + (thumb_w - image.width) // 2, y + (thumb_h - image.height) // 2))
    draw.text((x + 5, y + thumb_h + 2), f"{model['brand']} {model['model']}", fill="black")
out = root / "catalog/motorcycle_photo_review.jpg"
out.parent.mkdir(parents=True, exist_ok=True)
sheet.save(out, quality=85)
print(out)
