#!/usr/bin/env python3
"""Package matched native frames as labelled stills, plus exact warning/trace evidence."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

ROLES = {'knight': ('騎士', '王者之劍'), 'mage': ('法師', '星落術'), 'archer': ('弓箭手', '疾風箭陣')}
STAGES = [('ready', '施放前'), ('onset', '起手'), ('charge', '蓄力'), ('strike', '釋放'), ('follow', '釋放後'), ('settle', '收勢'), ('clear', '結束')]
PAPER = '#0f2424'
INK = '#f2e4c5'
SOFT = '#b5c4b7'
ACCENT = '#e3be7b'
FRAME = (360, 640)
GAP = 14
TOP = 89
BOTTOM = 43
PAIR_SIZE = (2 * FRAME[0] + 3 * GAP, TOP + FRAME[1] + BOTTOM)


def photo(path):
    with Image.open(path) as img:
        if img.size != FRAME:
            raise ValueError(f'{path} has size {img.size}, expected {FRAME}')
        return img.convert('RGB')


def font(project, name, size):
    return ImageFont.truetype(str(project / 'assets' / 'fonts' / (name + '.otf')), size)


def panel_art(left, right, role, label, tick, faces):
    canvas = Image.new('RGB', PAIR_SIZE, PAPER)
    draw = ImageDraw.Draw(canvas)
    title, normal, small = faces
    klass, skill = ROLES[role]
    draw.text((GAP, 9), klass + '  ·  ' + skill, font=title, fill=INK)
    draw.text((PAIR_SIZE[0] - GAP, 18), '《黃金騎士》   遊戲定格', font=normal, fill=ACCENT, anchor='rt')
    for i, (state, screen) in enumerate([('改版前', left), ('改版後', right)]):
        x = GAP + i * (FRAME[0] + GAP)
        draw.line((x, 54, x + FRAME[0] - 1, 54), fill='#45605a')
        draw.text((x, 60), state, font=small, fill=SOFT)
        canvas.paste(screen, (x, TOP))
    y = TOP + FRAME[1] + 9
    draw.text((GAP, y), f'{label}    t{tick:+}', font=normal, fill=INK)
    draw.text((PAIR_SIZE[0] - GAP, y + 2), '原生畫面  360 × 640    /    60 Hz', font=small, fill=SOFT, anchor='rt')
    return canvas


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('before', type=Path)
    ap.add_argument('after', type=Path)
    ap.add_argument('--project', type=Path, required=True, help='Godot project with its StorySerif/StorySans fonts')
    ap.add_argument('--out', type=Path, required=True)
    args = ap.parse_args()
    out = args.out
    out.mkdir(parents=True, exist_ok=True)
    faces = (font(args.project, 'StorySerif', 29), font(args.project, 'StorySans', 17), font(args.project, 'StorySans', 14))
    native = [args.before, args.after]
    names = ['before', 'after']
    matrix = Image.new('L', (6*FRAME[0], 6*FRAME[1]))
    matrix_rows, hashes = [], {}
    sources, rgb_fingerprints = {}, {}
    gallery = Image.new('RGB', (3*FRAME[0] + 4*GAP, TOP + FRAME[1] + BOTTOM), PAPER)
    gallery_draw = ImageDraw.Draw(gallery)
    gallery_draw.text((GAP, 10), '《黃金騎士》  必殺技', font=faces[0], fill=INK)
    gallery_draw.text((gallery.width-GAP, 18), '三職業實際遊戲定格', font=faces[1], fill=ACCENT, anchor='rt')
    for row, (role, (klass, skill)) in enumerate(ROLES.items()):
        samples = [json.loads((root / role / 'samples.json').read_text()) for root in native]
        for j, root in enumerate(native):
            for filename in ('physics.json', 'samples.json'):
                data = (root / role / filename).read_bytes()
                relative = f'{names[j]}/{role}/{filename}'
                sources[relative] = data.decode('utf-8')
                hashes[relative] = digest(data)
            log = (root / (role + '.log')).read_bytes()
            key = f'{names[j]}/{role}.log'
            sources[key] = log.decode('utf-8')
            hashes[key] = digest(log)
            matrix_rows.append(f'{names[j]}/{role}')
        stills = []
        for col, (stage, caption) in enumerate(STAGES):
            pair = []
            for j, root in enumerate(native):
                png = root / role / (stage + '.png')
                screen = photo(png)
                source_key = f'{names[j]}/{role}/{png.name}'
                hashes[source_key] = digest(png.read_bytes())
                rgb_fingerprints[source_key] = digest(screen.tobytes())
                pair.append(screen)
                if col < 6:
                    meta = samples[j][stage]
                    if not meta['true_bow_warning']:
                        raise ValueError(f'Missing real enemy warning in {role}/{stage}')
                    no_lane = root / role / (stage + '-no-lane.png')
                    hashes[f'{names[j]}/{role}/{no_lane.name}'] = digest(no_lane.read_bytes())
                    r, g, b = ImageChops.difference(screen, photo(no_lane)).split()
                    maximum = ImageChops.lighter(ImageChops.lighter(r, g), b)
                    matrix.paste(maximum, (col*FRAME[0], (row*2+j)*FRAME[1]))
            if samples[0][stage]['t'] != samples[1][stage]['t']:
                raise ValueError(f'Mismatched phase {role}/{stage}')
            tick = samples[1][stage]['t']
            stills.append(panel_art(*pair, role, caption, tick, faces))
            if stage == ('follow' if role == 'archer' else 'strike'):
                x = GAP + row*(FRAME[0]+GAP)
                gallery_draw.line((x, 54, x+FRAME[0]-1, 54), fill='#45605a')
                gallery_draw.text((x, 60), f'{klass}  ·  {skill}   t{tick:+}', font=faces[2], fill=SOFT)
                gallery.paste(pair[1], (x, TOP))
        label = role + '-paired.webp'
        stills[0].save(out / label, lossless=True, method=3, exact=True, save_all=True,
                       append_images=stills[1:], duration=[1000, 680, 1150, 1450, 1100, 950, 900], loop=0)
        # Decode actual output. Each embedded screenshot must recover every source RGB byte.
        with Image.open(out / label) as encoded:
            if encoded.n_frames != len(STAGES):
                raise ValueError('Missing held phase in ' + label)
            for ix, (stage, _) in enumerate(STAGES):
                encoded.seek(ix)
                frame = encoded.convert('RGB')
                for j, root in enumerate(native):
                    x = GAP + j*(FRAME[0]+GAP)
                    expected = photo(root / role / (stage + '.png'))
                    if frame.crop((x, TOP, x+FRAME[0], TOP+FRAME[1])).tobytes() != expected.tobytes():
                        raise ValueError(f'{label} altered {names[j]} {stage}')
        print(f'{label}: lossless verified, {len(STAGES)} paired phases, {(out / label).stat().st_size:,} bytes')
    gallery_draw.text((GAP, gallery.height-33), '原生畫面  360 × 640    /    60 Hz', font=faces[2], fill=SOFT)
    gallery.save(out/'three-ultimates.webp', lossless=True, method=4, exact=True)
    matrix.save(out/'warning-deltas.png', optimize=True)
    compressed = gzip.compress((json.dumps(sources, sort_keys=True, ensure_ascii=False) + '\n').encode(), mtime=0)
    (out/'paired-traces.json.gz').write_bytes(compressed)
    evidence = {'source_file_sha256': hashes, 'normal_rgb_sha256': rgb_fingerprints,
                'probe_sha256': {name:digest((args.project/'tools'/name).read_bytes()) for name in ('ultimate_scene_probe.gd', 'ultimate_scene_probe.tscn')},
                'paired_webp': {'stages': [s for s, _ in STAGES], 'format':'lossless WebP with native RGB viewports; deliberate held stills',
                                'left_xy': [GAP, TOP], 'right_xy': [2*GAP+FRAME[0], TOP], 'viewport_wh': list(FRAME)},
                'warning-deltas.png': {'rows':matrix_rows, 'columns': [s for s,_ in STAGES[:6]],
                    'cell_wh':list(FRAME), 'value':'max absolute difference of unsigned RGB channels, real canvas warning drawn versus removed, same physics and render callback'},
                'paired-traces.json.gz': 'UTF-8 JSON map. Value is the verbatim UTF-8 input. Hash raw UTF-8 to reproduce original SHA-256.'}
    (out/'frame-index.json').write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + '\n')
    print(f'{out}/three-ultimates.webp, warning attribution, native SHA-256 and full trace strings written')


if __name__ == '__main__':
    main()
