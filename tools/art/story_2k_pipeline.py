#!/usr/bin/env python3
"""
Turnkey Art Order 05 Pipeline for Golden Knight (DoggyKnight) 2K Storybook Panels.

Single Source of Truth: docs/collab/art_order_05_spec.json
Target Resolution:      1344 x 1008 (4:3), RGB WebP Q94 (method=6), mipmaps/generate=true
Style Anchor:           assets/illustrated/hd/story/ending_3.webp + assets/illustrated/story_1..6.png

Usage:
  # 1. Extract all legacy reference cells + style anchor for ChatGPT image-to-image / painterly 2K expansion
  python3 tools/art/story_2k_pipeline.py --extract-refs /tmp/ao05_refs [--wave wave1|wave2|wave3|all]

  # 2. Install raw generated 2K images (<panel_id>.png/.jpg/.webp) into assets/illustrated/hd/story/
  #    and atomically write .webp.import + update docs/HD_ART_MANIFEST.json
  python3 tools/art/story_2k_pipeline.py --install /tmp/ao05_generated [--wave wave1|wave2|wave3|all]

  # 3. Audit all installed HD story panels (dims, RGB, .import, SHA-256, manifest, painterly saturation harmony)
  python3 tools/art/story_2k_pipeline.py --audit [--require-wave wave1|wave2|wave3|all]

  # 4. Stitch live OpenGL BEFORE/AFTER PNG pairs side-by-side
  python3 tools/art/story_2k_pipeline.py --stitch --before /tmp/ao05_before --after /tmp/ao05_after --out docs/validation/art-order-05/wave1
"""

from __future__ import annotations

import argparse
import glob
import hashlib
import json
import os
import shutil
import sys
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw, ImageFont, ImageOps, ImageStat

ROOT = Path(__file__).resolve().parents[2]
SPEC_PATH = ROOT / "docs/collab/art_order_05_spec.json"
MANIFEST_PATH = ROOT / "docs/HD_ART_MANIFEST.json"
OUT_DIR = ROOT / "assets/illustrated/hd/story"

TARGET_W = 1344
TARGET_H = 1008
MIN_INPUT_W = 1024
MIN_INPUT_H = 768

IMPORT_TMPL = """[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://{rel}"

[params]

compress/mode=1
compress/high_quality=false
compress/lossy_quality=0.95
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=1
"""


def load_spec() -> dict[str, Any]:
    with SPEC_PATH.open("r", encoding="utf-8") as f:
        return json.load(f)


def filter_panels(spec: dict[str, Any], wave: str, include_shipped: bool = False) -> list[dict[str, Any]]:
    panels = spec["panels"]
    if not include_shipped:
        panels = [p for p in panels if p["status"] == "pending"]
    if wave != "all":
        panels = [p for p in panels if p["wave"] == wave]
    return panels


def crop_legacy_cell(panel: dict[str, Any]) -> Image.Image:
    src = ROOT / panel["legacy_source"]
    img = Image.open(src).convert("RGB")
    col = panel.get("grid_col")
    row = panel.get("grid_row")
    if col is None or row is None:
        return img
    cw = img.width / 4.0
    ch = img.height / 2.0
    box = (int(round(col * cw)), int(round(row * ch)), int(round((col + 1) * cw)), int(round((row + 1) * ch)))
    return img.crop(box)


def hsv_metrics(img: Image.Image) -> tuple[float, float, float]:
    """Return (mean_saturation_0_255, mean_value_0_255, value_stddev) for painterly harmony check."""
    hsv = img.convert("HSV")
    stat = ImageStat.Stat(hsv)
    return float(stat.mean[1]), float(stat.mean[2]), float(stat.stddev[2])


def cmd_extract_refs(out_root: Path, wave: str) -> int:
    spec = load_spec()
    panels = filter_panels(spec, wave, include_shipped=False)
    out_root.mkdir(parents=True, exist_ok=True)

    anchor_src = ROOT / spec["style_anchor"]
    anchor_dst = out_root / "_STYLE_ANCHOR_ending_3.png"
    Image.open(anchor_src).convert("RGB").save(anchor_dst, "PNG")

    by_wave: dict[str, list[dict[str, Any]]] = {}
    for p in panels:
        w = p["wave"]
        by_wave.setdefault(w, []).append(p)
        wdir = out_root / w
        wdir.mkdir(parents=True, exist_ok=True)
        cell = crop_legacy_cell(p)
        cell.save(wdir / f"{p['id']}_ref.png", "PNG")

    for w, items in by_wave.items():
        lines = [
            f"# Art Order 05 — {spec['waves'][w]['label']}",
            "",
            f"**Style Anchor:** `_STYLE_ANCHOR_ending_3.png` (1344x1008) + each panel's `<id>_ref.png`",
            "",
            f"**Global Style Canon:** {spec['style_canon']}",
            "",
        ]
        for p in items:
            lines.extend([
                f"## `{p['id']}` (Ch.{p['chapter']} · `{p['id']}_ref.png` -> `assets/illustrated/hd/story/{p['id']}.webp`)",
                f"- **Scene:** {p['summary_zh']}",
                f"- **Continuity Lock:** {p['continuity_lock']}",
                f"- **Prompt:** {p['prompt_guidance']} {spec['style_canon']}",
                "",
            ])
        (out_root / f"prompts_{w}.md").write_text("\n".join(lines), encoding="utf-8")

    print(f"Extracted {len(panels)} reference cells + style anchor into {out_root}")
    return 0


def find_staged_file(staging_dir: Path, panel_id: str) -> Path | None:
    exts = (".png", ".webp", ".jpg", ".jpeg")
    for ext in exts:
        exact = staging_dir / f"{panel_id}{ext}"
        if exact.is_file():
            return exact
    matches: list[Path] = []
    for ext in exts:
        matches.extend(Path(p) for p in glob.glob(str(staging_dir / "**" / f"{panel_id}{ext}"), recursive=True))
    return sorted(matches)[-1] if matches else None


def cmd_install(staging_dir: Path, wave: str, force_overwrite_ending3: bool = False) -> int:
    spec = load_spec()
    panels = filter_panels(spec, wave, include_shipped=force_overwrite_ending3)
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    with MANIFEST_PATH.open("r", encoding="utf-8") as f:
        manifest = json.load(f)

    by_file: dict[str, dict[str, Any]] = {a["file"]: a for a in manifest["assets"]}
    installed = 0
    warnings = 0

    for p in panels:
        pid = p["id"]
        if pid == "ending_3" and not force_overwrite_ending3:
            continue
        src = find_staged_file(staging_dir, pid)
        if src is None:
            continue

        raw = Image.open(src).convert("RGB")
        if raw.width < MIN_INPUT_W or raw.height < MIN_INPUT_H:
            print(f"[ERROR] {pid}: input {raw.size} is below minimum {MIN_INPUT_W}x{MIN_INPUT_H} ({src})", file=sys.stderr)
            return 1

        fitted = ImageOps.fit(raw, (TARGET_W, TARGET_H), method=Image.Resampling.LANCZOS, centering=(0.5, 0.5))
        rel = f"assets/illustrated/hd/story/{pid}.webp"
        dst = ROOT / rel
        fitted.save(dst, "WEBP", quality=94, method=6)

        data = dst.read_bytes()
        sha = hashlib.sha256(data).hexdigest()
        (ROOT / (rel + ".import")).write_text(IMPORT_TMPL.format(rel=rel), encoding="utf-8")

        legacy_cell = crop_legacy_cell(p)
        legacy_dims = f"{legacy_cell.width}x{legacy_cell.height}"
        mult = round((TARGET_W * TARGET_H) / float(legacy_cell.width * legacy_cell.height), 2)

        sat_new, val_new, std_new = hsv_metrics(fitted)
        sat_ref, val_ref, std_ref = hsv_metrics(legacy_cell)
        sat_ratio = sat_new / max(sat_ref, 1.0)
        flag = ""
        if sat_ratio < 0.75:
            warnings += 1
            flag = f" [STYLE WARN: saturation {sat_new:.1f} vs legacy {sat_ref:.1f} ({sat_ratio:.2f}x) — check for washed-out watercolor drift!]"

        batch_id = spec["waves"][p["wave"]]["batch_id"] if p["wave"] in spec["waves"] else "planb_batch_1_v130"
        entry = {
            "file": rel,
            "category": "story",
            "width": TARGET_W,
            "height": TARGET_H,
            "legacy_dimensions": legacy_dims,
            "pixel_multiplier": mult,
            "bytes": len(data),
            "sha256": sha,
            "batch": batch_id,
        }
        if rel in by_file:
            idx = manifest["assets"].index(by_file[rel])
            manifest["assets"][idx] = entry
        else:
            manifest["assets"].append(entry)
        by_file[rel] = entry
        installed += 1
        print(f"Installed {rel}: {len(data)/1024:.1f} KiB sha={sha[:12]} sat={sat_new:.1f}/{sat_ref:.1f}{flag}")

    if installed == 0:
        print(f"[ERROR] No matching panel files found in {staging_dir} for wave={wave}", file=sys.stderr)
        return 1

    total_bytes = sum(int(a["bytes"]) for a in manifest["assets"])
    total_mib = round(total_bytes / (1024 * 1024), 2)
    manifest["total_assets"] = len(manifest["assets"])
    manifest["total_hd_bytes"] = total_bytes
    manifest["total_hd_mib"] = total_mib
    manifest["total_source_mib"] = total_mib

    story_done = sum(1 for p in spec["panels"] if (OUT_DIR / f"{p['id']}.webp").is_file())
    for wk, wmeta in spec["waves"].items():
        w_panels = [p for p in spec["panels"] if p["wave"] == wk]
        w_done = sum(1 for p in w_panels if (OUT_DIR / f"{p['id']}.webp").is_file())
        if w_done == len(w_panels):
            manifest["batch_status"][wmeta["batch_id"]] = f"delivered ({wmeta['label']})"
        elif w_done > 0:
            manifest["batch_status"][wmeta["batch_id"]] = f"in_progress ({w_done}/{len(w_panels)} panels installed)"
    manifest["batch_status"]["batch_4_story_2k_canon"] = (
        f"delivered ({story_done}/{len(spec['panels'])} = 100% storybook panels 2K)"
        if story_done == len(spec["panels"])
        else f"in_progress ({story_done}/{len(spec['panels'])} storybook panels 2K)"
    )

    with MANIFEST_PATH.open("w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
        f.write("\n")

    print(f"Installed {installed} panels | Story 2K: {story_done}/{len(spec['panels'])} | Manifest: {manifest['total_assets']} assets / {total_mib} MiB | Style warnings: {warnings}")
    return 0


def cmd_audit(require_wave: str | None) -> int:
    spec = load_spec()
    with MANIFEST_PATH.open("r", encoding="utf-8") as f:
        manifest = json.load(f)

    by_file = {a["file"]: a for a in manifest["assets"]}
    anchor_img = Image.open(ROOT / spec["style_anchor"]).convert("RGB")
    anchor_sat, anchor_val, anchor_std = hsv_metrics(anchor_img)
    print(f"Style anchor ({spec['style_anchor']}): size={anchor_img.size} sat={anchor_sat:.1f} val={anchor_val:.1f} contrast_std={anchor_std:.1f}")

    errors: list[str] = []
    warnings: list[str] = []
    present = 0

    for p in spec["panels"]:
        pid = p["id"]
        rel = f"assets/illustrated/hd/story/{pid}.webp"
        fp = ROOT / rel
        must_exist = (
            p["status"] == "shipped"
            or require_wave == "all"
            or (require_wave is not None and p["wave"] == require_wave)
        )
        if not fp.is_file():
            if must_exist:
                errors.append(f"MISSING required panel: {rel} ({p['wave']})")
            continue
        present += 1

        img = Image.open(fp)
        if img.size != (TARGET_W, TARGET_H):
            errors.append(f"{rel}: expected {TARGET_W}x{TARGET_H}, got {img.size}")
        if img.mode not in ("RGB",):
            errors.append(f"{rel}: expected RGB (opaque), got {img.mode}")

        imp = ROOT / (rel + ".import")
        if not imp.is_file():
            errors.append(f"MISSING .import: {rel}.import")
        else:
            imp_txt = imp.read_text(encoding="utf-8")
            if "mipmaps/generate=true" not in imp_txt or "compress/mode=1" not in imp_txt:
                errors.append(f"{rel}.import must enable compress/mode=1 and mipmaps/generate=true")

        entry = by_file.get(rel)
        if entry is None:
            errors.append(f"{rel}: missing from docs/HD_ART_MANIFEST.json")
        else:
            raw_bytes = fp.read_bytes()
            sha = hashlib.sha256(raw_bytes).hexdigest()
            if entry.get("sha256") != sha:
                errors.append(f"{rel}: SHA-256 mismatch vs HD_ART_MANIFEST.json")
            if int(entry.get("bytes", -1)) != len(raw_bytes):
                errors.append(f"{rel}: byte length mismatch vs HD_ART_MANIFEST.json")

        legacy_cell = crop_legacy_cell(p)
        sat_new, val_new, std_new = hsv_metrics(img)
        sat_ref, val_ref, std_ref = hsv_metrics(legacy_cell)
        if sat_new / max(sat_ref, 1.0) < 0.75:
            warnings.append(f"{rel}: low saturation ({sat_new:.1f} vs legacy {sat_ref:.1f}) — verify painterly richness")
        if std_new < 38.0:
            warnings.append(f"{rel}: low tonal contrast (std={std_new:.1f}) — verify lighting depth")

    print(f"Story 2K Coverage: {present}/{len(spec['panels'])} panels installed")
    for w in warnings:
        print(f"  [WARN] {w}")
    for e in errors:
        print(f"  [FAIL] {e}", file=sys.stderr)
    if errors:
        print(f"AUDIT FAILED ({len(errors)} errors, {len(warnings)} warnings)", file=sys.stderr)
        return 1
    print(f"AUDIT PASS ({present}/{len(spec['panels'])} verified, {len(warnings)} style warnings)")
    return 0


def cmd_stitch(before_dir: Path, after_dir: Path, out_dir: Path) -> int:
    out_dir.mkdir(parents=True, exist_ok=True)
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 17)
    except Exception:
        font = ImageFont.load_default()

    before_files = sorted(p for p in before_dir.glob("*.png"))
    stitched = 0
    for bf in before_files:
        af = after_dir / bf.name
        if not af.is_file():
            continue
        img_b = Image.open(bf).convert("RGB")
        img_a = Image.open(af).convert("RGB")
        w, h = img_b.size
        header, gap = 44, 12
        canvas = Image.new("RGB", (w * 2 + gap, h + header), (18, 20, 28))
        draw = ImageDraw.Draw(canvas)
        draw.rectangle([0, 0, w, header], fill=(55, 34, 34))
        draw.rectangle([w + gap, 0, w * 2 + gap, header], fill=(24, 58, 42))
        label = bf.stem
        draw.text((14, 12), "BEFORE (Legacy 443x443)", fill=(255, 224, 210), font=font)
        draw.text((w + gap + 14, 12), f"AFTER (2K Canon — {label})", fill=(224, 255, 232), font=font)
        canvas.paste(img_b, (0, header))
        canvas.paste(img_a, (w + gap, header))
        dst = out_dir / f"compare_{bf.name}"
        canvas.save(dst, "PNG", optimize=True)
        stitched += 1
        print(f"Stitched {dst} ({canvas.size[0]}x{canvas.size[1]})")

    if stitched == 0:
        print(f"[ERROR] No matching PNG pairs found between {before_dir} and {after_dir}", file=sys.stderr)
        return 1
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="Art Order 05 — 2K Storybook Pipeline for Golden Knight")
    ap.add_argument("--extract-refs", type=Path, help="Extract legacy cells + style anchor + prompts to directory")
    ap.add_argument("--install", type=Path, help="Install generated raw 2K images from directory")
    ap.add_argument("--audit", action="store_true", help="Verify installed HD story panels & painterly harmony")
    ap.add_argument("--stitch", action="store_true", help="Stitch BEFORE/AFTER OpenGL PNG pairs")
    ap.add_argument("--wave", default="all", choices=["wave1", "wave2", "wave3", "all"], help="Target wave filter")
    ap.add_argument("--require-wave", default=None, choices=["wave1", "wave2", "wave3", "all"], help="Fail audit if any panel in wave is missing")
    ap.add_argument("--before", type=Path, help="BEFORE PNG folder for --stitch")
    ap.add_argument("--after", type=Path, help="AFTER PNG folder for --stitch")
    ap.add_argument("--out", type=Path, help="Output folder for --stitch")
    args = ap.parse_args()

    if args.extract_refs:
        return cmd_extract_refs(args.extract_refs, args.wave)
    if args.install:
        return cmd_install(args.install, args.wave)
    if args.audit:
        return cmd_audit(args.require_wave)
    if args.stitch:
        if not (args.before and args.after and args.out):
            ap.error("--stitch requires --before, --after, and --out")
        return cmd_stitch(args.before, args.after, args.out)
    ap.print_help()
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
