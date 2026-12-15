#!/usr/bin/env python3
"""把戰鬥中的角色圖(assets/illustrated/motion/* 與兩張頭目圖)重建成 2 倍高清版。

輸出到 assets/illustrated/hd/sprites/<原路徑>.webp(WebP Q94),原圖完全不動。
遊戲在繪製時自動改用高清版(見 ui/illustrated/hd_art.gd 的 HdArt.sprite_sheet)。

做法:顏色用 Real-ESRGAN(x4plus,BSD-3-Clause)放大 4 倍再縮成 2 倍;
透明度(輪廓)用同一專案較快的 realesr-animevideov3-x2 直接放大 2 倍。
放大前先把顏色往透明處延伸,邊緣才不會出現暗邊。
每一格的位置與大小剛好是原圖的 2 倍,所以裝備掛點、腳底基準線全部沿用。

需要(都不放進 repo):
  pip install --target <資料夾> ncnn pillow numpy
  下載並解壓 https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.5.0/realesrgan-ncnn-vulkan-20220424-ubuntu.zip
用法:
  PYTHONPATH=<資料夾> REALESRGAN_MODELS=<解壓後的 models 資料夾> \
      python3 tools/art/upscale_sprites.py [名稱 ...]      # 不給名稱 = 全部
  加 --shard i/n 可以分成 n 份平行跑。
"""
from __future__ import annotations

import os
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/illustrated"
OUT = ROOT / "assets/illustrated/hd/sprites"
FACTOR = 2
MODEL = "realesrgan-x4plus"
MODEL_SCALE = 4
QUALITY = 94

HEROES = ["knight", "mage", "archer"]
CHARACTERS = ["golden_knight", "moon_sage", "forest_ranger", "dawn_knight", "shield_warden", "storm_weaver"]
MOTION: list[str] = (
    HEROES
    + [f"stride_{h}" for h in HEROES]
    + [f"vertical_{h}" for h in HEROES]
    + [f"settle_{h}" for h in HEROES]
    + ["reactions"]
    + [f"diagonal_{c}" for c in CHARACTERS]
    + [f"revive_{c}" for c in CHARACTERS]
    + [f"wake_{c}" for c in CHARACTERS]
    + ["diagonal_bulldog", "diagonal_scarecrow", "diagonal_scarecrow_archer"]
    + ["scarecrow_swing", "archer_draw", "bridge_knight", "round_table_strikes"]
)
## 頭目的圖比小兵大得多(畫面上約 64 單位高),原圖在手機上也會被放大,所以一併重建。
SHEETS: list[str] = ["motion/" + name for name in MOTION] + ["bosses_royal", "bosses_avalon"]

## 透明度(輪廓)用較快的模型:量測過邊緣寬度與 x4plus 相同(半透明像素數相差 3%),時間少一半。
## 最先完成的 6 張(knight、mage、archer、stride_knight、vertical_knight、vertical_mage)輪廓用的是 x4plus。
ALPHA_MODEL = "realesr-animevideov3-x2"
ALPHA_SCALE = 2

_nets: dict = {}


def _load_net(model: str):
    if model not in _nets:
        import ncnn

        models = Path(os.environ.get("REALESRGAN_MODELS", ""))
        if not (models / f"{model}.param").exists():
            sys.exit("REALESRGAN_MODELS must point at the folder holding %s.param/.bin" % model)
        net = ncnn.Net()
        net.opt.use_vulkan_compute = False
        net.opt.num_threads = int(os.environ.get("UPSCALE_THREADS", "4"))
        net.load_param(str(models / f"{model}.param"))
        net.load_model(str(models / f"{model}.bin"))
        _nets[model] = net
    return _nets[model]


def _run(rgb: np.ndarray, alpha: np.ndarray, model: str = MODEL, s: int = MODEL_SCALE) -> np.ndarray:
    """rgb: float32 HxWx3, 0..1 -> (H*s)x(W*s)x3。alpha 全為 0 的區塊(空白)直接跳過。"""
    import ncnn

    net = _load_net(model)
    height, width, _ = rgb.shape
    out = np.zeros((height * s, width * s, 3), np.float32)
    tile, pad = 64, 10
    padded = np.pad(rgb, ((pad, pad), (pad, pad), (0, 0)), mode="reflect")
    seen = np.pad(alpha, ((pad, pad), (pad, pad)), mode="reflect")
    for y in range(0, height, tile):
        for x in range(0, width, tile):
            h = min(tile, height - y)
            w = min(tile, width - x)
            # 全透明的區塊不必算。
            if float(seen[y:y + h + 2 * pad, x:x + w + 2 * pad].max()) <= 0.0:
                continue
            block = np.ascontiguousarray(padded[y:y + h + 2 * pad, x:x + w + 2 * pad].transpose(2, 0, 1))
            ex = net.create_extractor()
            ex.input("data", ncnn.Mat(block))
            _, result = ex.extract("output")
            result = np.array(result).transpose(1, 2, 0)
            out[y * s:(y + h) * s, x * s:(x + w) * s] = result[pad * s:(pad + h) * s, pad * s:(pad + w) * s]
    return np.clip(out, 0.0, 1.0)


def _bleed(rgba: np.ndarray) -> np.ndarray:
    """把顏色往透明的地方延伸,模型才不會在邊緣畫出暗邊。"""
    rgb = rgba[..., :3]
    known = rgba[..., 3] > 0.02
    cur = rgb * known[..., None]
    for _ in range(24):
        colour = Image.fromarray((np.clip(cur, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.BoxBlur(2))
        weight = Image.fromarray((known * 255).astype(np.uint8)).filter(ImageFilter.BoxBlur(2))
        c = np.asarray(colour).astype(np.float32) / 255.0
        w = np.asarray(weight).astype(np.float32) / 255.0
        fill = (~known) & (w > 0.004)
        spread = np.where(fill[..., None], c / np.maximum(w[..., None], 1e-4), cur)
        cur = np.where(known[..., None], rgb, spread)
        known = known | fill
    return cur


def upscale(image: Image.Image) -> Image.Image:
    rgba = np.asarray(image.convert("RGBA")).astype(np.float32) / 255.0
    alpha = rgba[..., 3]
    colour = _run(_bleed(rgba), alpha)
    mask = _run(np.repeat(alpha[..., None], 3, axis=2), alpha, ALPHA_MODEL, ALPHA_SCALE).mean(axis=2)
    width, height = image.size
    size = (width * FACTOR, height * FACTOR)
    big = Image.fromarray((colour * 255.0 + 0.5).astype(np.uint8), "RGB").resize(size, Image.LANCZOS)
    edge = Image.fromarray((mask * 255.0 + 0.5).astype(np.uint8), "L")
    if edge.size != size:
        edge = edge.resize(size, Image.LANCZOS)
    big.putalpha(edge)
    return big


def source_path(name: str) -> Path:
    for ext in (".png", ".webp"):
        path = SRC / (name + ext)
        if path.exists():
            return path
    raise FileNotFoundError(name)


def main(argv: list[str]) -> int:
    names = [a for a in argv if not a.startswith("--")]
    shard = next((a for a in argv if a.startswith("--shard=")), "")
    todo = [n if (n in SHEETS or "/" in n) else "motion/" + n for n in names] or SHEETS
    if shard:
        index, count = (int(v) for v in shard.split("=", 1)[1].split("/"))
        todo = [n for i, n in enumerate(todo) if i % count == index]
    for name in todo:
        target = OUT / (name + ".webp")
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.exists() and "--force" not in argv:
            print("skip", name, flush=True)
            continue
        src = Image.open(source_path(name))
        result = upscale(src)
        tmp = target.with_suffix(".tmp.webp")
        result.save(tmp, "WEBP", quality=QUALITY, method=6, exact=False)
        tmp.rename(target)
        print("done", name, src.size, "->", result.size, target.stat().st_size // 1024, "KB", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
