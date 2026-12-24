"""Build the lightweight picture book from verified production room names and atlas regions."""
import json
import shutil
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "assets/illustrated"
TEMPLATE = ROOT / "export/web/chapters/index.html"


def build_journal(site, index_path):
    target = site / "chapters"
    target.mkdir()
    data = json.loads(index_path.read_text())
    if len(data) != 6 or any(len(chapter["rooms"]) != 6 for chapter in data):
        raise ValueError("Chapter journal requires the six complete campaign chapters.")
    sheets = {}
    figures = {}

    def write_crop(region, name, limit):
        sheet = region["sheet"]
        if sheet not in sheets:
            path = (ART / sheet).resolve()
            if (Path(sheet).is_absolute() or ".." in Path(sheet).parts
                    or not path.is_relative_to(ART.resolve()) or path.suffix not in (".webp", ".png")):
                raise ValueError(f"Invalid journal atlas: {sheet}")
            sheets[sheet] = Image.open(path)
        image = sheets[sheet]
        box = region["box"]
        width, height = box[2] - box[0], box[3] - box[1]
        if min(width, height) <= 0 or min(box) < 0 or box[2] > image.width or box[3] > image.height:
            raise ValueError(f"Crop outside the production painting: {name}")
        scale = min(1, limit / width)
        crop = image.resize((round(width * scale), round(height * scale)), Image.Resampling.LANCZOS, box=tuple(box))
        crop.save(target / name, quality=86, method=5)

    with Image.open(ART / "journal/chapter_seals.webp") as seals:
        for i, chapter in enumerate(data):
            x, y = (i % 3) * 192, (i // 3) * 192
            seals.crop((x, y, x + 192, y + 192)).save(target / f"seal-{i+1}.webp", quality=92)
            for j, room in enumerate(chapter["rooms"], 1):
                write_crop(room.pop("world"), f"room-{i+1}-{j}.webp", 310)
                names = []
                for region in room["figures"]:
                    key = (region["sheet"], tuple(region["box"]))
                    if key not in figures:
                        name = f"foe-{len(figures)+1}.webp"
                        write_crop(region, name, 100)
                        figures[key] = name
                    names.append(figures[key])
                room["figures"] = names
    for image in sheets.values():
        image.close()
    payload = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    (target / "index.html").write_text(TEMPLATE.read_text().replace("__PACKED_CHAPTERS__", payload))
    shutil.copy2(TEMPLATE.with_name("spell-replay.js"), target)
    for spell in ("mirrors", "moon"):
        for ext in (".mp4", ".webp"):
            shutil.copy2(TEMPLATE.with_name(spell + ext), target)
