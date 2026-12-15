#!/usr/bin/env python3
"""把頭目高清圖的去背重新做乾淨(離線工具,不隨遊戲出貨)。

為甚麼需要:`bosses_avalon`(紅龍、白龍、莫德雷德、稻草人隊長)原本的去背是糊的,
每一格周圍都留著一圈原畫背景的薄霧,放進戰場就像「從一張圖裡剪下來」。
`bosses_royal` 的去背本來就乾淨,不必處理。

做法(每一格各自處理,只改高清圖 `assets/illustrated/hd/sprites/`,原圖不動):
  1. 先用舊的去背把角色合成到素色底上,再交給動漫去背模型(ISNet anime)找出乾淨的輪廓;
  2. 模型只在「舊去背本來就有東西」的地方才算數,所以不會把原畫背景撿回來;
  3. 模型結果與舊去背差太多(交集比例 < 0.80)時,改用「把舊去背收緊」的保守做法;
  4. 噴火、冰晶、劍氣這幾處本來就該是柔邊,保留原本的透明度(SOFT_ZONES);
  5. 依新的輪廓重新估算邊緣顏色,把殘留的背景色從邊緣擠掉。

需要:
  pip install --target <dir> pymatting onnxruntime      # PYTHONPATH=<dir>
  ISNET_MODEL=<path>/isnet-anime.onnx                    # rembg 專案發佈的模型檔
用法:
  PYTHONPATH=<dir> ISNET_MODEL=<file> python3 tools/art/clean_boss_mattes.py
之後照常執行:godot --headless --path . --import;python3 tools/art/finish_hd_sprites.py;再 import 一次。
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
CATALOG = ROOT / "ui/illustrated/art_catalog.gd"
SHEETS = ["bosses_avalon"]
QUALITY = 94
BACKDROP = (0.36, 0.40, 0.46)
MODEL_SIZE = 1024
MODEL_PAD = 0.08
MIN_AGREEMENT = 0.80
# 保留原本柔邊的地方:(第幾列, 第幾欄) -> 格內比例的 x0, y0, x1, y1。
SOFT_ZONES = {
    ("bosses_avalon", 0, 3): (0.74, 0.30, 1.0, 0.80),   # 紅龍的火
    ("bosses_avalon", 1, 3): (0.72, 0.28, 1.0, 0.90),   # 白龍的冰晶
    ("bosses_avalon", 2, 3): (0.62, 0.05, 1.0, 0.50),   # 莫德雷德的劍氣
}

_session = None


def _cuts(sheet: str) -> list[list[int]]:
    """直接讀 art_catalog.gd 的 CAST_CUTS,兩邊永遠一致。"""
    text = CATALOG.read_text(encoding="utf-8")
    block = re.search(r'"%s": \[\n(.*?)\n\t\],' % re.escape(sheet), text, re.S)
    if block is None:
        sys.exit("CAST_CUTS has no entry for " + sheet)
    numbers = [int(v) for v in re.findall(r"-?\d+", block.group(1))]
    return [numbers[i:i + 5] for i in range(0, len(numbers), 5)]


def _smooth(lo: float, hi: float, value: np.ndarray) -> np.ndarray:
    t = np.clip((value - lo) / (hi - lo), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def _outline(rgb: np.ndarray) -> np.ndarray:
    """去背模型:rgb 是 0..1 的 HxWx3,傳回 0..1 的 HxW。"""
    global _session
    if _session is None:
        import onnxruntime as ort

        model = os.environ.get("ISNET_MODEL", "")
        if not Path(model).is_file():
            sys.exit("ISNET_MODEL must point at isnet-anime.onnx")
        options = ort.SessionOptions()
        options.intra_op_num_threads = int(os.environ.get("MATTE_THREADS", "4"))
        _session = ort.InferenceSession(model, options, providers=["CPUExecutionProvider"])
    height, width, _ = rgb.shape
    px, py = int(width * MODEL_PAD), int(height * MODEL_PAD)
    padded = np.pad((rgb * 255.0).astype(np.uint8), ((py, py), (px, px), (0, 0)), mode="edge")
    small = np.asarray(Image.fromarray(padded).resize((MODEL_SIZE, MODEL_SIZE), Image.LANCZOS)).astype(np.float32) / 255.0
    small = small / max(float(small.max()), 1e-6) - np.array([0.485, 0.456, 0.406], np.float32)
    feed = {_session.get_inputs()[0].name: small.transpose(2, 0, 1)[None]}
    mask = _session.run(None, feed)[0][0, 0]
    mask = (mask - mask.min()) / (mask.max() - mask.min() + 1e-6)
    full = Image.fromarray((mask * 255.0).astype(np.uint8)).resize((width + 2 * px, height + 2 * py), Image.LANCZOS)
    return np.asarray(full.crop((px, py, px + width, py + height))).astype(np.float32) / 255.0


def clean_cell(rgba: np.ndarray, soft_zone: tuple[float, float, float, float] | None) -> tuple[np.ndarray, float, bool]:
    """rgba: 0..1 的 HxWx4。傳回(新的 rgba, 與舊去背的吻合度, 是否採用模型)。"""
    from pymatting import estimate_foreground_ml

    rgb, old = rgba[..., :3], rgba[..., 3]
    flat = rgb * old[..., None] + np.array(BACKDROP, np.float32) * (1.0 - old[..., None])
    model = _outline(flat)
    both = float(((model > 0.5) & (old > 0.5)).sum())
    either = float(((model > 0.5) | (old > 0.5)).sum())
    agreement = both / max(either, 1.0)
    trusted = agreement >= MIN_AGREEMENT
    if trusted:
        alpha = _smooth(0.08, 0.92, model * _smooth(0.12, 0.45, old))
    else:
        alpha = _smooth(0.50, 0.90, old)
    if soft_zone is not None:
        x0, y0, x1, y1 = soft_zone
        height, width = old.shape
        rows, cols = np.mgrid[0:height, 0:width]
        u, v = cols / width, rows / height
        zone = _smooth(x0 - 0.04, x0 + 0.04, u) * (1.0 - _smooth(x1 - 0.001, x1 + 0.04, u)) \
            * _smooth(y0 - 0.04, y0 + 0.04, v) * (1.0 - _smooth(y1 - 0.04, y1 + 0.04, v))
        alpha = np.maximum(alpha, np.clip((old - 0.10) / 0.80, 0.0, 1.0) * zone)
    colour = estimate_foreground_ml(rgb.astype(np.float64), alpha.astype(np.float64))
    return np.dstack([np.clip(colour, 0.0, 1.0), alpha]).astype(np.float32), agreement, trusted


def main() -> int:
    for sheet in SHEETS:
        path = ROOT / "assets/illustrated/hd/sprites" / (sheet + ".webp")
        legacy = ROOT / "assets/illustrated" / (sheet + ".png")
        image = Image.open(path).convert("RGBA")
        grow = image.width // Image.open(legacy).width
        source = np.asarray(image).astype(np.float32) / 255.0
        result = np.zeros_like(source)
        for index, cut in enumerate(_cuts(sheet)):
            row, column = divmod(index, 4)
            x, y, w, h = (cut[0] * grow, cut[1] * grow, cut[2] * grow, cut[3] * grow)
            cell, agreement, trusted = clean_cell(source[y:y + h, x:x + w], SOFT_ZONES.get((sheet, row, column)))
            # 格子之間有重疊時,保留不透明度較高的那一邊。
            keep = cell[..., 3:] >= result[y:y + h, x:x + w, 3:]
            result[y:y + h, x:x + w] = np.where(keep, cell, result[y:y + h, x:x + w])
            print("%s row %d pose %d: agreement %.3f, %s" % (sheet, row, column, agreement, "model" if trusted else "tightened old matte"))
        out = Image.fromarray((result * 255.0 + 0.5).astype(np.uint8), "RGBA")
        tmp = path.with_suffix(".tmp.webp")
        out.save(tmp, "WEBP", quality=QUALITY, method=6, exact=False)
        tmp.rename(path)
        print("wrote %s (%d KB)" % (path.relative_to(ROOT), path.stat().st_size // 1024))
    return 0


if __name__ == "__main__":
    sys.exit(main())
