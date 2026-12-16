#!/usr/bin/env python3
"""順暢動作圖(flow):在既有的跑步、出招姿勢之間補上真正的中間畫格。

沒有重畫:中間畫格是用 RIFE(光流補幀)從相鄰兩張既有的高清姿勢算出來的。
顏色與輪廓分開補:顏色那一次先把角色的顏色往外延伸鋪滿整格(沒有背景可以混進來),
輪廓那一次補的是去背遮罩,所以不會出現去背色的殘邊。

產生的圖(每格 512×384,高清版;另存一張 1 倍底圖給沒有開高清圖時用):
  motion/flow_stride_<職業>      6×4 格:側面跑步 8 個姿勢 → 24 個相位(每兩個姿勢之間補 2 張)
  motion/flow_vertical_<職業>    4×4 格:正面、背面跑步各 4 拍 → 各 8 個相位
  motion/flow_diagonal_<角色>    5×2 格:斜向跑步 3 個姿勢 → 5 個(正面一列、背面一列)
  motion/flow_attack_<職業>      3×2 格:出手、補間、揮過、補間、收招、收招回到站立的補間

需要:
  - numpy、Pillow、scipy
  - rife-ncnn-vulkan(MIT,見 docs/licenses.md):
    https://github.com/nihui/rife-ncnn-vulkan/releases/download/20221029/rife-ncnn-vulkan-20221029-ubuntu.zip
    解壓後把資料夾路徑放進環境變數 RIFE_DIR。沒有顯示卡也能跑(-g -1 用 CPU)。
用法(在 repo 根目錄):
  RIFE_DIR=/path/to/rife-ncnn-vulkan-20221029-ubuntu python3 tools/art/build_motion_flow.py [名稱開頭...]
之後照 tools/art/finish_hd_sprites.py 的說明更新匯入設定與 docs/HD_ART_MANIFEST.json。
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
HD = ROOT / "assets/illustrated/hd/sprites/motion"
BASE = ROOT / "assets/illustrated/motion"
MODEL = "rife-v4.6"
QUALITY = 94
CELL = (512, 384)
ROLES = ["knight", "mage", "archer"]
CHARACTERS = ["golden_knight", "moon_sage", "forest_ranger", "shield_warden", "storm_weaver", "dawn_knight"]
# 補出來不夠乾淨的中間畫格(動作太大,光流對不上)改用較近的那張原姿勢。值是「第幾格」。
HOLD: dict[str, set[int]] = {
    "flow_attack_knight": {3},   # 揮過 → 收招:劍與弓步同時大幅移動
    "flow_attack_mage": {3},     # 揮過 → 收招:法杖由前伸變成斜握
}
# 側面跑步裡雙腿前後交錯的兩處(著地 → 收腿):上半身、披風、武器用補出來的畫格,
# 腿沿用較近那張原姿勢的腿(動畫常見的「身體一拍一、腿一拍三」)。值是前一個原姿勢的編號。
LEG_SWAP = {0, 4}
# 個別職業另外要沿用原姿勢腿部的地方(法師後腳往後蹬的那一下補出來會拖成一條)。
LEG_SWAP_EXTRA: dict[str, set[int]] = {"mage": {5}}
# 腰線(下襬)在高清格裡的高度,以及只看這一列以下來找靴子左右範圍(避開劍尖與尾巴)。
HIP_SIDE = 252
HIP_VERTICAL = 262
BOOT_ROW = 300
BOOT_ROW_VERTICAL = 322


def cells(name: str, columns: int, rows: int) -> list[Image.Image]:
    sheet = Image.open(HD / (name + ".webp")).convert("RGBA")
    if sheet.size != (CELL[0] * columns, CELL[1] * rows):
        raise SystemExit(f"{name}: {sheet.size} is not {columns}x{rows} cells of {CELL}")
    return [sheet.crop((c * CELL[0], r * CELL[1], (c + 1) * CELL[0], (r + 1) * CELL[1]))
            for r in range(rows) for c in range(columns)]


def _extend(cell: Image.Image) -> Image.Image:
    rgba = np.asarray(cell)
    solid = rgba[..., 3] > 200
    # 從輪廓線以內取色往外鋪:直接用邊緣那一圈墨線的話,外面會暈成一圈深色。
    core = ndimage.binary_erosion(solid, iterations=3)
    if not core.any():
        core = solid
    index = ndimage.distance_transform_edt(~core, return_distances=False, return_indices=True)
    rgb = np.where(solid[..., None], rgba[..., :3], rgba[..., :3][index[0], index[1]])
    soft = np.asarray(Image.fromarray(rgb).filter(ImageFilter.GaussianBlur(6)))
    far = np.clip((ndimage.distance_transform_edt(~solid) - 2) / 10, 0, 1)[..., None]
    return Image.fromarray((rgb * (1 - far) + soft * far + 0.5).astype(np.uint8))


def _matte(cell: Image.Image) -> Image.Image:
    alpha = cell.getchannel("A")
    return Image.merge("RGB", [alpha, alpha, alpha])


def _rife(first: Image.Image, second: Image.Image, step: float, folder: str, tag: str) -> Image.Image:
    rife = os.environ.get("RIFE_DIR", "")
    if not rife:
        raise SystemExit("set RIFE_DIR to the unpacked rife-ncnn-vulkan folder")
    first.save(f"{folder}/{tag}0.png")
    second.save(f"{folder}/{tag}1.png")
    # -u:光流在一半解析度估算。跑步時雙腿交錯的位移很大,這樣腿才對得上。
    subprocess.run(["./rife-ncnn-vulkan", "-g", "-1", "-u", "-m", MODEL, "-s", f"{step:.4f}", "-0", f"{folder}/{tag}0.png",
        "-1", f"{folder}/{tag}1.png", "-o", f"{folder}/{tag}o.png"], cwd=rife, check=True,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return Image.open(f"{folder}/{tag}o.png").convert("RGB")


def tween(first: Image.Image, second: Image.Image, step: float = 0.5) -> Image.Image:
    with tempfile.TemporaryDirectory() as folder:
        colour = _rife(_extend(first), _extend(second), step, folder, "c")
        matte = np.asarray(_rife(_matte(first), _matte(second), step, folder, "m")).astype(np.float32).mean(axis=2) / 255
    # 兩張輪廓對不上的地方會留下半透明的灰:收緊,讓邊緣跟原姿勢一樣俐落。
    matte = np.clip((matte - 0.30) / 0.45, 0, 1)
    # 補出來的畫格比原姿勢略軟,輕輕銳化到相近的清晰度。
    colour = colour.filter(ImageFilter.UnsharpMask(radius=1.2, percent=60, threshold=2))
    return Image.fromarray(np.dstack([np.asarray(colour), (matte * 255 + 0.5).astype(np.uint8)]), "RGBA")


def _premultiplied(image: Image.Image) -> np.ndarray:
    rgba = np.asarray(image).astype(np.float32)
    return np.dstack([rgba[..., :3] * rgba[..., 3:4] / 255, rgba[..., 3]])


def legs_from(body: Image.Image, key: Image.Image, other: Image.Image, hip: int, boot_row: int) -> Image.Image:
    """腰線以下、靴子左右範圍以內改用 key 的畫;交界用一小段漸層接起來。"""
    solid = (np.asarray(key)[..., 3] > 128) | (np.asarray(other)[..., 3] > 128)
    columns = np.where(solid[boot_row:].any(axis=0))[0]
    if columns.size == 0:
        return body
    band, pad = 12.0, 18.0
    left, right = columns.min() - pad, columns.max() + pad
    yy, xx = np.mgrid[0:CELL[1], 0:CELL[0]].astype(np.float32)
    mask = (np.clip((yy - (hip - band)) / (2 * band), 0, 1) * np.clip((xx - left) / pad + 0.5, 0, 1)
        * np.clip((right - xx) / pad + 0.5, 0, 1))[..., None]
    mixed = _premultiplied(body) * (1 - mask) + _premultiplied(key) * mask
    alpha = np.maximum(mixed[..., 3:4], 1e-3) / 255
    return Image.fromarray(np.clip(np.dstack([mixed[..., :3] / alpha, mixed[..., 3]]) + 0.5, 0, 255).astype(np.uint8), "RGBA")


def _halve(sheet: Image.Image) -> Image.Image:
    rgba = np.asarray(sheet).astype(np.float32) / 255
    pre = Image.fromarray((np.dstack([rgba[..., :3] * rgba[..., 3:4], rgba[..., 3]]) * 255 + 0.5).astype(np.uint8), "RGBA")
    small = np.asarray(pre.resize((sheet.size[0] // 2, sheet.size[1] // 2), Image.LANCZOS)).astype(np.float32) / 255
    rgb = np.clip(small[..., :3] / np.maximum(small[..., 3:4], 1e-3), 0, 1)
    return Image.fromarray((np.dstack([rgb, small[..., 3]]) * 255 + 0.5).astype(np.uint8), "RGBA")


def save(name: str, frames: list[Image.Image], columns: int) -> None:
    rows = (len(frames) + columns - 1) // columns
    sheet = Image.new("RGBA", (CELL[0] * columns, CELL[1] * rows), (0, 0, 0, 0))
    for index, frame in enumerate(frames):
        sheet.paste(frame, ((index % columns) * CELL[0], (index // columns) * CELL[1]))
    sheet.save(HD / (name + ".webp"), "WEBP", quality=QUALITY, method=6, exact=False)
    _halve(sheet).save(BASE / (name + ".webp"), "WEBP", quality=QUALITY, method=6, exact=False)
    print(f"{name}: {len(frames)} cells", flush=True)


def _between(name: str, slot: int, first: Image.Image, second: Image.Image, step: float) -> Image.Image:
    if slot in HOLD.get(name, set()):
        return (first if step <= 0.5 else second).copy()
    return tween(first, second, step)


def stride(role: str) -> None:
    name = "flow_stride_" + role
    keys = cells("stride_" + role, 4, 2)
    frames: list[Image.Image] = []
    for index in range(8):
        following = keys[(index + 1) % 8]
        early = _between(name, len(frames) + 1, keys[index], following, 1 / 3)
        late = _between(name, len(frames) + 2, keys[index], following, 2 / 3)
        if index in LEG_SWAP | LEG_SWAP_EXTRA.get(role, set()):
            early = legs_from(early, keys[index], following, HIP_SIDE, BOOT_ROW)
            late = legs_from(late, following, keys[index], HIP_SIDE, BOOT_ROW)
        frames += [keys[index], early, late]
    save(name, frames, 6)


def vertical(role: str) -> None:
    name = "flow_vertical_" + role
    keys = cells("vertical_" + role, 4, 2)
    frames: list[Image.Image] = []
    for view in range(2):
        for beat in range(4):
            # 正面、背面每一拍都是換腳:腿一律沿用前一個原姿勢。
            first, second = keys[view * 4 + beat], keys[view * 4 + (beat + 1) % 4]
            frames.append(first)
            frames.append(legs_from(_between(name, len(frames), first, second, 0.5), first, second, HIP_VERTICAL, BOOT_ROW_VERTICAL))
    save(name, frames, 4)


def diagonal(character: str) -> None:
    name = "flow_diagonal_" + character
    keys = cells("diagonal_" + character, 6, 1)
    frames: list[Image.Image] = []
    for view in range(2):
        a, b, c = keys[view * 3:view * 3 + 3]
        frames.append(a)
        frames.append(_between(name, len(frames), a, b, 0.5))
        frames.append(b)
        frames.append(_between(name, len(frames), b, c, 0.5))
        frames.append(c)
    save(name, frames, 5)


def attack(role: str) -> None:
    name = "flow_attack_" + role
    keys = cells(role, 3, 3)
    frames: list[Image.Image] = []
    for first, second in [(6, 7), (7, 8), (8, 0)]:
        frames.append(keys[first])
        frames.append(_between(name, len(frames), keys[first], keys[second], 0.5))
    save(name, frames, 3)


def main(argv: list[str]) -> int:
    jobs: list[tuple[str, object, str]] = []
    for role in ROLES:
        jobs += [("flow_stride_" + role, stride, role), ("flow_vertical_" + role, vertical, role),
            ("flow_attack_" + role, attack, role)]
    for character in CHARACTERS:
        jobs.append(("flow_diagonal_" + character, diagonal, character))
    for name, build, who in jobs:
        if argv and not any(name.startswith(prefix) for prefix in argv):
            continue
        build(who)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
