#!/usr/bin/env python3
"""立體受光圖:由既有的角色畫算出「身體的起伏」,讓遊戲裡的光能順著形狀打在角色身上。

每一張角色圖(assets/illustrated/<代號>.png|webp,有 2 倍高清版就用高清版)算出一張同版面的受光圖,
輸出到 assets/illustrated/hd/form/<代號>.webp:
  R、G = 表面朝向(0.5 為正對鏡頭;x 向右、y 向下)
  B    = 厚度(0 = 輪廓邊緣,1 = 身體中央)
畫本身完全不動,沒有重畫任何一筆;受光圖只是由輪廓與筆觸明暗推算出來的資料。

做法:輪廓往內算距離 -> 兩種半徑的圓弧鼓起(邊緣的圓潤 + 整個身體的份量)
     -> 加上筆觸的細節(深色墨線當成凹陷)-> 取斜率成為朝向。
只用 NumPy、SciPy、Pillow。

用法:
  PYTHONPATH=<含 scipy 的資料夾> python3 tools/art/build_form_light.py [代號 ...]
之後執行 godot --headless --path . --import,再執行本腳本加 --finish(設定匯入參數並記進高清清單),
最後再匯入一次。
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "assets/illustrated"
HD = ART / "hd/sprites"
OUT = ART / "hd/form"
MANIFEST = ROOT / "docs/HD_ART_MANIFEST.json"
BATCH = "planb_batch_6_v140_form_light"
QUALITY = 92

# 會出現在戰鬥裡的角色圖(motion/ 之下的另外自動列入)。
SHEETS = [
    "hero_sheet", "extra_cast", "party_sheet", "foes_meadow", "foes_magic", "foes_elements",
    "bosses_royal", "bosses_avalon",
    "bosses/crow_king", "bosses/moon_wolf", "bosses/jellyfish_queen", "bosses/azure_salamander",
]
# motion/ 之下不是角色的圖(特效、寶箱、物件)不需要受光圖。
SKIP = {"motion/effects", "motion/field_chests", "motion/objects"}

# 以「原圖解析度」的像素為單位。角色在原圖裡大約 150 至 400 像素高。
EDGE_RADIUS = 0.030      # 邊緣圓潤的半徑,佔角色格高度的比例
BODY_RADIUS = 0.130      # 身體份量的半徑
DETAIL = 0.30            # 筆觸細節的份量
STEEPNESS = 1.35         # 起伏轉成朝向時的放大


def ids() -> list[str]:
    found = list(SHEETS)
    for path in sorted((ART / "motion").iterdir()):
        if path.suffix in (".png", ".webp"):
            name = f"motion/{path.stem}"
            if name not in SKIP and name not in found:
                found.append(name)
    return found


def legacy_path(name: str) -> Path:
    for ext in (".webp", ".png"):
        path = ART / f"{name}{ext}"
        if path.exists():
            return path
    raise SystemExit(f"missing sheet: {name}")


def _dome(dist: np.ndarray, radius: float) -> np.ndarray:
    t = np.clip(dist / radius, 0.0, 1.0)
    return radius * np.sqrt(np.clip(1.0 - (1.0 - t) ** 2, 0.0, 1.0))


def _blur_inside(value: np.ndarray, weight: np.ndarray, sigma: float) -> np.ndarray:
    return ndi.gaussian_filter(value * weight, sigma) / np.maximum(ndi.gaussian_filter(weight, sigma), 1e-4)


def build(name: str) -> None:
    legacy = legacy_path(name)
    with Image.open(legacy) as im:
        size = im.size
    sharp = HD / f"{name}.webp"
    source = sharp if sharp.exists() else legacy
    image = Image.open(source).convert("RGBA")
    if image.size != size:
        image = image.resize(size, Image.BOX)
    rgba = np.asarray(image).astype(np.float32) / 255.0
    alpha = rgba[..., 3]
    solid = alpha > 0.5
    # 角色格的高度:用各個不相連的色塊的高度估計(取大塊的中位數),版面不同的圖也適用。
    labels, count = ndi.label(alpha > 0.2)
    heights = [float(s[0].stop - s[0].start) for s in ndi.find_objects(labels)
               if (s[0].stop - s[0].start) * (s[1].stop - s[1].start) > 900]
    tall = float(np.median(heights)) if heights else float(size[1]) * 0.25
    tall = float(np.clip(tall, 60.0, 420.0))

    dist = ndi.distance_transform_edt(solid).astype(np.float32)
    # 半透明的邊(光暈、羽毛)讓起伏從那裡就開始緩緩升起。
    dist = dist + np.clip(alpha, 0.0, 1.0) - 0.5
    dist = np.clip(dist, 0.0, None)
    edge_r = max(2.5, tall * EDGE_RADIUS)
    body_r = max(8.0, tall * BODY_RADIUS)
    height = 0.55 * _dome(dist, edge_r) + 0.75 * _dome(dist, body_r)

    light = rgba[..., 0] * 0.2126 + rgba[..., 1] * 0.7152 + rgba[..., 2] * 0.0722
    weight = np.clip(alpha, 0.0, 1.0)
    fine = _blur_inside(light, weight, max(0.8, tall * 0.004))
    broad = _blur_inside(light, weight, max(3.0, tall * 0.03))
    # 細節只加在身體裡面:貼著輪廓的墨線不該變成一圈凸起。
    inner = np.clip((dist - edge_r * 0.6) / (edge_r * 1.4), 0.0, 1.0)
    height = height + (fine - broad) * DETAIL * edge_r * 2.0 * inner
    height = ndi.gaussian_filter(height, max(0.7, tall * 0.004)) * weight

    gy, gx = np.gradient(height)
    nx = -gx * STEEPNESS
    ny = -gy * STEEPNESS
    scale = 1.0 / np.sqrt(nx * nx + ny * ny + 1.0)
    nx, ny = nx * scale, ny * scale
    inside = weight > 0.02
    thick = np.clip(dist / body_r, 0.0, 1.0)
    out = np.zeros(size[::-1] + (3,), np.float32)
    out[..., 0] = np.where(inside, nx * 0.5 + 0.5, 0.5)
    out[..., 1] = np.where(inside, ny * 0.5 + 0.5, 0.5)
    out[..., 2] = np.where(inside, thick, 0.0)
    target = OUT / f"{name}.webp"
    target.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray((np.clip(out, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8), "RGB").save(
        target, quality=QUALITY, method=6)
    print(name, size, f"cell~{tall:.0f}px", f"{target.stat().st_size / 1024:.0f} KB", flush=True)


PARAMS = {
    "compress/mode": "1",
    "compress/lossy_quality": "0.9",
    "mipmaps/generate": "true",
}


def finish() -> None:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import finish_hd_sprites as fin

    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    kept = [a for a in data["assets"] if a.get("batch") != BATCH]
    added = []
    for path in sorted(OUT.rglob("*.webp")):
        fin._set_params(Path(str(path) + ".import"), PARAMS)
        name = str(path.relative_to(OUT).with_suffix(""))
        legacy = legacy_path(name)
        with Image.open(path) as im, Image.open(legacy) as old:
            if im.size != old.size:
                raise SystemExit(f"{path}: {im.size} does not match {old.size}")
            size = im.size
        blob = path.read_bytes()
        added.append({
            "file": str(path.relative_to(ROOT)),
            "category": "form_light_map",
            "width": size[0],
            "height": size[1],
            "legacy_dimensions": f"{size[0]}x{size[1]}",
            "pixel_multiplier": 1.0,
            "bytes": len(blob),
            "sha256": hashlib.sha256(blob).hexdigest(),
            "batch": BATCH,
            "source": str(legacy.relative_to(ROOT)),
            "method": "surface direction + thickness derived from the existing painting's silhouette and brushwork "
                      "(tools/art/build_form_light.py); data for lighting, the painting itself is unchanged",
        })
    data["assets"] = kept + added
    data["total_assets"] = len(data["assets"])
    data["total_source_mib"] = round(sum(int(a["bytes"]) for a in data["assets"]) / 1048576.0, 2)
    data.setdefault("batch_status", {})["batch_6_v140_form_light"] = (
        f"delivered ({len(added)} form-light maps derived from the existing character sheets; no new illustration, "
        "see docs/validation/v140-form-light/README.md)"
    )
    MANIFEST.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"recorded {len(added)} form-light maps")


def main() -> None:
    args = sys.argv[1:]
    if args and args[0] == "--finish":
        finish()
        return
    for name in (args or ids()):
        build(name)


if __name__ == "__main__":
    main()
