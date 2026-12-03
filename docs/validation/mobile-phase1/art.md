> Production encoding update: the nine generated PNG masters are exported as same-size WebP at quality 95, with alpha retained. The prompts, original source paths and alpha bounds below describe the masters. Shipped assets use `.webp`; their source and output hashes are in `art-encoding.json`. This is an asset encoding step, not a redraw. In-game rendering remains unverified in this environment.

# Phase 1 — Original character art

2026-12-03 (Hong Kong). Scope: nine original PNG assets for three new canine Arthurian characters. Generated with the built-in image generation tool; no CLI/API key, third-party stock art or raster editing script was used. Source images were copied unchanged into the repository. PIL/NumPy were used only to inspect dimensions, alpha values, per-cell coverage and hashes.

## Visual direction and references

Inspected the existing `assets/illustrated/hero_sheet.png` and `assets/illustrated/motion/knight.png` before creating the assets. They established warm hand-painted gouache/ink, friendly golden retriever anatomy, tactile Arthurian equipment, clear full-body silhouettes and cute sleeping rather than injury. New portrait images became design references for their own motion sheets.

- Shield Warden: steel and brass armor, teal cloak, paw-relief kite shield, short sword.
- Storm Weaver: indigo robe with copper trim, copper staff and cyan crystal/lightning.
- Dawn Knight: ivory/gold armor, crimson cloak/sash, sun relief and ivory/gold sword.

## Final files

| File | Dimensions | Alpha-zero pixels | SHA-256 |
| --- | --- | ---: | --- |
| `assets/illustrated/characters/dawn_knight_motion.png` | 1254 × 1254, RGBA | 65.82% | `8d20038263508cac84f55dc1ad0ecdd81e2bf583233501dad3083924c49634ca` |
| `assets/illustrated/characters/dawn_knight_portrait.png` | 1254 × 1254, RGBA | 61.01% | `eb2a40fc6af2a83581f634f9c603e7793f36076df907d741852985bfa81f0fc1` |
| `assets/illustrated/characters/dawn_knight_ultimate.png` | 1254 × 1254, RGBA | 88.59% | `bac2f74dea4797623c572d4bb9111a1bd36de17d868202c5b757323e37b07bf0` |
| `assets/illustrated/characters/shield_warden_motion.png` | 1254 × 1254, RGBA | 75.79% | `4093bda649825f857d5920dd75784347362296cfb12bc80ea1f15e46c9dbcbda` |
| `assets/illustrated/characters/shield_warden_portrait.png` | 1254 × 1254, RGBA | 52.77% | `f9c2c85c054612264c457cdd18e3b29e27cfdce7023efef915c830eb8d30e9db` |
| `assets/illustrated/characters/shield_warden_ultimate.png` | 1254 × 1254, RGBA | 74.31% | `fc49f87a509c6e610b75379a947fddf1f65afa0aab535ba8553765bb6cb23ead` |
| `assets/illustrated/characters/storm_weaver_motion.png` | 1254 × 1254, RGBA | 66.28% | `f2288a094cfa0e0d201ee316c01e31778d3c45e0eb68db869a81e42e953d592f` |
| `assets/illustrated/characters/storm_weaver_portrait.png` | 1199 × 1312, RGBA | 57.62% | `8396f73a7a4cf3e2c2d1ae6e9f7e4df890da83c1c00b3f13c625dcf55803a7f7` |
| `assets/illustrated/characters/storm_weaver_ultimate.png` | 1254 × 1254, RGBA | 83.73% | `480fd3830e0b3bbe72c3b1cd9c6ed5afe6168643b57850a2398b61dad475461a` |

All nine PNGs have alpha ranging from 0 to 255. All three final atlases have zero pixels with alpha >64 on the three internal horizontal and vertical grid lines. They have sixteen non-empty cells. No palette/color-key removal was applied. Some preview surfaces display low-alpha RGB as saturated fringes; the pixel audit of saved assets found zero saturated-red pixels at alpha >32. In-engine blending and actual phone readability remain integration checks, not established by these asset checks.

## Atlas mapping

Each motion image is 1254 × 1254 and uses an equal 4 × 4 grid. A cell is **313.5 × 313.5**, so use fractional `AtlasTexture.region` coordinates and `filter_clip`, as the existing art catalog supports. Columns and rows below are zero-based. Side frames face right and may be mirrored for left; front/rear frames must not use side-view mirroring.

| Row | Column 0 | Column 1 | Column 2 | Column 3 |
| --- | --- | --- | --- | --- |
| 0 | Side idle | Side run A | Side run B | Attack windup |
| 1 | Attack contact | Attack recovery | Ultimate cast | Celebration |
| 2 | Front idle | Front run A | Front run B | Sleeping |
| 3 | Rear idle | Rear run A | Rear run B | Guard / charge |

Use character-specific combat timing from gameplay. These are 16 authored illustrative poses, including two running poses per direction; they are **not** a claim of a fully in-betweened 60 fps sprite animation. Final integration can preserve the established stride/breath/settle system. Figure scale and feet baselines vary slightly between illustrations. Per-cell alpha bounds below can support alignment without changing the source PNGs.

## Revisions and rejected candidates

The first Shield Warden motion candidate contained paper-colored background. Background extraction through image generation removed it. The first two Dawn Knight portrait candidates retained a broad amber haze, so both were rejected; the accepted portrait was regenerated from the clean Shield Warden cutout, with ivory/crimson clothing and no shield. The first Storm Weaver atlas had 18 visible pixels on a grid boundary near a raised staff. All three atlases then received an image-generation gutter correction, reducing each character inside its cell. The final grid checks pass. Earlier candidates remain outside the project and are not used by the game.

## Exact generation prompts

Each final image was generated in a separate tool call. There were nine original asset requests and six corrective calls; no image was produced by procedural placeholder drawing.

### shield_warden_portrait

Use case: illustration-story. Asset type: transparent full-body character portrait for the Golden Knight mobile game. Create a new original SHIELD WARDEN: a sturdy, friendly golden retriever dog standing upright like a small Arthurian knight, soft expressive canine face, golden fur and floppy ears, painted steel armor with warm brass trim, a flowing dark teal cloak, a large steel kite shield with simple paw relief, a modest short sword held safely down. High quality hand-painted storybook gouache and fine ink, warm natural light, tactile materials, readable chunky silhouette, elegant restrained detail. Full body including ears, cloak, shield, sword and both boots visible, centered, facing three quarters toward the right, confident calm expression. Clean real transparent background and generous empty margin, no floor, no scenery, no glow, no colored fringe, no white outline, no text or watermark. Portrait aspect square. Match a warm illustrated children's Arthurian adventure, not flat vector, not pixel art, not glossy 3D. Must be a dog, no human face or hands.

### shield_warden_motion

Use case: illustration-story. Asset type: production 4 by 4 animation sprite atlas for Golden Knight, transparent background. Use supplied portrait as CHARACTER DESIGN REFERENCE, not layout. Create exactly sixteen isolated full-body poses of this same cute stocky golden retriever SHIELD WARDEN in steel armor/brass trim, dark teal cloak, steel kite shield with paw emblem, short sword. Warm painterly gouache and ink. Equal cells in a precisely regular FOUR COLUMNS and FOUR ROWS square grid. No visible grid lines or labels. Each pose entirely inside its cell with generous empty 15% margins, identical character height and foot baseline near 85% cell height; no part can touch another cell. Row 1 left-to-right: idle facing RIGHT; running RIGHT left foot forward; running RIGHT right foot forward; facing RIGHT sword attack windup with sword lifted. Row 2: facing RIGHT sword attack contact; facing RIGHT sword attack recovery; magical shield cast with shield raised; happy victory celebration. Row 3: FRONT idle looking at viewer; FRONT running left step; FRONT running right step; sleeping curled up peacefully with gear. Row 4: REAR idle showing back of head and cloak; REAR running left step; REAR running right step; facing RIGHT braced guard shield in front. Keep same equipment, canine anatomy and colors in every pose; boots and tails fully visible. Truly transparent empty background and gutters, no floor/shadows, no text, no numbering, no colored fringe, no white outline, no duplicate extra characters. One single atlas. Do not make a contact sheet of portraits: all sixteen are full-body animation frames.

### shield_warden_motion_clean

Edit this exact 4x4 sprite sheet for production use. Keep all sixteen existing dogs, every costume, facial expression and pose, and their precise 4-column 4-row arrangement unchanged. REMOVE THE ENTIRE PAPER BACKGROUND, all floor shadows, all haze and all off-character lighting. Every pixel between and around the sixteen silhouettes must become truly alpha-transparent (alpha 0). Preserve only each dog, its held shield and sword, and the small magic around the raised shield. No colored matte, no checkerboard painted into image, no background whatsoever. Do not redraw as a page. This is background extraction of all sixteen objects together. Keep the image square and the row-major grid identical.

### shield_warden_motion_gutters

Edit this existing transparent 4 by 4 sprite atlas. Keep exactly the same sixteen dog characters, same sixteen poses, same costumes and same order in four columns and four rows. IMPORTANT LAYOUT CORRECTION: scale DOWN each individual complete sprite to 75% of its current size inside its OWN existing cell, center it horizontally and keep the feet at 85% of that cell's height. Do not scale the entire sheet as one object. Keep all sixteen cells equal and the image square. Every staff tip, sword tip, cape, tail, spark and boot must have at least 12% of the cell width of completely transparent space before any of the cell's four boundaries. No silhouette or magic may cross a cell boundary. Preserve genuinely transparent background, no haze, no paper, no gray field, no floor shadow. Keep the existing painterly character design and the existing 16-frame row-major layout unchanged. This correction is solely for wider gutters and a uniform smaller character scale. No labels, no borders, no extra objects.

### shield_warden_ultimate

Use case: illustration-story. Asset type: isolated game spell emblem on transparent background. A beautifully hand-painted Arthurian steel kite shield with warm brass rim and a single simple golden paw relief centered on it, seen straight on. Two small teal crescent brushstrokes curl close around its sides to suggest a protective parry. Strong readable silhouette, tactile gouache and ink, restrained fine detail. Square image, emblem centered within middle 65%, very wide transparent margins. This is ONLY the shield and its short teal brushstrokes, no character, no floor, no scenery, no haze, no broad outer glow, no circular badge background, no text, no lettering, no number, no watermark. All space outside clean painted object is genuinely transparent.

### storm_weaver_portrait

Use case: illustration-story. Asset type: transparent full-body character portrait for the Golden Knight mobile game. New original STORM WEAVER: a friendly golden retriever canine mage standing upright, warm golden fur, floppy dog ears and soft intelligent expression, deep indigo robe with restrained copper embroidery and belt, copper staff topped by a turquoise glass crystal, subtle small cyan lightning curled around the staff tip. Warm hand-painted storybook gouache, fine brown ink, tactile cloth and brass, cozy Arthurian adventure. Full body including all ears, tail, staff and boots, entirely inside the frame with a generous 10% transparent margin on all sides. Centered three-quarter right-facing pose, readable chunky silhouette, not slim human proportions. Completely transparent background; no scenery, floor, ground shadow, colored fringe or outline. No text, no watermark, no flat vector or glossy 3D. Keep the magic small and contained so it does not obscure face or silhouette.

### storm_weaver_motion

Use case: illustration-story. Asset type: transparent 4x4 game sprite atlas. Use supplied portrait only as CHARACTER DESIGN REFERENCE. Exactly SIXTEEN isolated full-body frames of the same friendly golden retriever STORM WEAVER, indigo robe, copper embroidery and belt, copper staff with cyan glass crystal, same canine face, floppy ears and proportions throughout. Warm gouache and brown ink. Square canvas with FOUR equal columns and FOUR equal rows, no visible grid or labels. Each dog only 65% of its cell height with lots of TRANSPARENT empty space in each cell, identical feet baseline at 85% of cell height. Every pixel not part of a dog, gear or its small lightning must have alpha zero: no paper, floor, ground shadow, haze or backdrop. Row1 L-R: idle facing RIGHT; running RIGHT left step; running RIGHT right step; facing RIGHT casting windup, staff raised. Row2: facing RIGHT casting contact, tiny cyan spark from staff; facing RIGHT recovery; ultimate cast with small contained cyan rune; happy celebration. Row3: FRONT idle; FRONT running left step; FRONT running right step; curled sleeping peacefully with staff beside dog. Row4: REAR idle; REAR running left step; REAR running right step; facing RIGHT charging staff with small cyan sparks. All sixteen full bodies clearly separate with wide clean gutters; never crop ears, tails, gear or boots. Absolutely no text, numbering, scenery, white border, background texture, large glow, or human features.

### storm_weaver_motion_gutters

Edit this existing transparent 4 by 4 sprite atlas. Keep exactly the same sixteen dog characters, same sixteen poses, same costumes and same order in four columns and four rows. IMPORTANT LAYOUT CORRECTION: scale DOWN each individual complete sprite to 75% of its current size inside its OWN existing cell, center it horizontally and keep the feet at 85% of that cell's height. Do not scale the entire sheet as one object. Keep all sixteen cells equal and the image square. Every staff tip, sword tip, cape, tail, spark and boot must have at least 12% of the cell width of completely transparent space before any of the cell's four boundaries. No silhouette or magic may cross a cell boundary. Preserve genuinely transparent background, no haze, no paper, no gray field, no floor shadow. Keep the existing painterly character design and the existing 16-frame row-major layout unchanged. This correction is solely for wider gutters and a uniform smaller character scale. No labels, no borders, no extra objects.

### storm_weaver_ultimate

Use case: illustration-story. Asset type: isolated game spell emblem on transparent background. A hand-painted turquoise crystal held in a small warm copper staff-head ring, with three short branching cyan lightning strokes spreading outward, compact balanced silhouette. Storybook gouache and fine brown ink, visible copper material and clear crystal facets. Square image, entire emblem occupies middle 65%, generous transparent margins. ONLY copper crystal and lightning, no character, no staff shaft, no background disc, no broad haze, no large glow, no floor, no backdrop. No letters, numbers, watermark or text. Truly alpha-transparent background around every stroke.

### dawn_knight_portrait

Use case: illustration-story. Asset type: transparent full-body character portrait for the Golden Knight mobile game. New original DAWN KNIGHT: a friendly golden retriever dog knight standing upright, noble but warm cheerful canine expression, golden fur and floppy dog ears, ivory enamel plate armor with gold trim and a crimson sash and small crimson cape, a luminous warm ivory sword with golden crossguard held diagonally down, simple sun motif on breastplate. Hand-painted storybook gouache with fine brown ink, warm natural light and tactile metal, high quality Arthurian adventure illustration. Full body including ears, cape, tail, sword tip and boots entirely inside frame with at least 10% transparent margin. Centered, three-quarter facing right, clear readable silhouette. Real transparent background. No floor, scenery, halo, ground shadow, colored fringe, white outline, text, watermark or glossy 3D. Small restrained warm sword light, not a giant magical glow.

### dawn_knight_portrait_clean

Edit this exact illustrated dog knight. Keep the full body, face, ivory armor, crimson cloak and sash, golden sword and their current positions exactly. REMOVE all background and the broad brown/gold lighting haze behind the dog, remove all shadow on empty areas. All pixels outside the clean dog-and-sword silhouette must be genuinely alpha-transparent. No halo, no scene, no floor, no matte, no painted checkerboard. A clean game-character cutout only. Preserve every part of ears, cape, tail, sword tip and boots.

### dawn_knight_portrait_v3

Use case: illustration-story. Edit this reference cutout into a new original Dawn Knight while PRESERVING the clean TRANSPARENT BACKGROUND and the full-body centered composition. Keep the same friendly golden retriever canine anatomy, fur and expressive face. Change steel armor to ivory enamel with golden edging. Change teal cloak to deep crimson cloak and crimson waist sash. Remove the shield completely, leaving the free paw relaxed by his side. Replace paw motifs on breastplate with a small golden sun. Keep one simple polished ivory-and-gold sword held downward. NO luminous glow, NO magical haze, NO background light, NO shadows on empty space. The sword is polished metal only. Clean isolated full-body dog cutout with absolutely nothing behind him, everything around silhouette alpha-transparent. Dog and weapon do not touch canvas edges; add clear 8% empty margin. Hand-painted gouache storybook texture, not glossy 3D.

### dawn_knight_motion

Use case: illustration-story. Asset type: production TRANSPARENT 4x4 game sprite atlas. Use the supplied portrait as exact character design reference: same friendly stocky golden retriever DAWN KNIGHT, floppy ears and canine face, ivory enamel plate armor edged in gold, crimson cloak and waist sash, small sun on breastplate, one ivory-and-gold sword and NO SHIELD. Create exactly sixteen separate FULL-BODY animation frames in four equal columns by four equal rows on a square canvas. Warm gouache and fine ink, same materials, same equipment, same anatomy in every frame. All pixels outside characters must be genuine alpha zero, no paper texture, background, floor, shadow or glow cloud. Each character occupies only 65% of a cell height, consistent scale and baseline, broad clean transparent gutters, no limbs or weapon cross their cell. Row1 left-to-right: idle facing RIGHT; running RIGHT left foot forward; running RIGHT right foot forward; facing RIGHT sword raised in attack windup. Row2: facing RIGHT sword slash contact; facing RIGHT slash recovery; ultimate cast with raised sword and only a narrow restrained golden blade streak; happy victory celebration. Row3: FRONT idle; FRONT running left step; FRONT running right step; curled sleeping peacefully sword nearby. Row4: REAR idle showing back of head and crimson cape; REAR running left step; REAR running right step; facing RIGHT guarded charge pose sword close to body. No labels, grid lines, text, numbering, watermark, background disc, haze, gore, extra characters, extra arms or missing boots. A uniform 16-cell sprite atlas, not sixteen portraits.

### dawn_knight_motion_gutters

Edit this existing transparent 4 by 4 sprite atlas. Keep exactly the same sixteen dog characters, same sixteen poses, same costumes and same order in four columns and four rows. IMPORTANT LAYOUT CORRECTION: scale DOWN each individual complete sprite to 75% of its current size inside its OWN existing cell, center it horizontally and keep the feet at 85% of that cell's height. Do not scale the entire sheet as one object. Keep all sixteen cells equal and the image square. Every staff tip, sword tip, cape, tail, spark and boot must have at least 12% of the cell width of completely transparent space before any of the cell's four boundaries. No silhouette or magic may cross a cell boundary. Preserve genuinely transparent background, no haze, no paper, no gray field, no floor shadow. Keep the existing painterly character design and the existing 16-frame row-major layout unchanged. This correction is solely for wider gutters and a uniform smaller character scale. No labels, no borders, no extra objects.

### dawn_knight_ultimate

Use case: illustration-story. Asset type: isolated game spell emblem on transparent background. An elegant hand-painted Arthurian ivory blade pointing upward with gold crossguard, over a small warm-gold sun with eight short tapered rays, two restrained crimson ribbon strokes at its base. Storybook gouache with fine brown ink, tactile ivory and brass material, compact clearly readable silhouette. Square canvas, emblem within central 65%, large empty transparent margins. ONLY blade sun and ribbons; no character, no broad glow, no halo, no painted disk background, no paper, no floor, no scenery. No text, lettering, numbers or watermark. True alpha-zero background everywhere outside the clean emblem.

## Final source file provenance

- `shield_warden_portrait.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-c68b65b3-c3ac-442d-900d-b4c423aa6c8a.png`.
- `shield_warden_motion.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-e78ebddd-5ea5-4d46-ae03-e0501db38d98.png`.
- `shield_warden_ultimate.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-b08001fe-66cf-434e-8c97-a50088049445.png`.
- `storm_weaver_portrait.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-0fe53798-e6c1-4f73-9c3a-64739d0dc045.png`.
- `storm_weaver_motion.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-39eb7e4a-5ab1-4743-bd73-722b4d60ec08.png`.
- `storm_weaver_ultimate.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-9a592a88-d2ca-475e-8b4b-191c7572e631.png`.
- `dawn_knight_portrait.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-c571f791-b0ae-4a1a-8450-ea3a0550c7b3.png`.
- `dawn_knight_motion.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-327a6745-f544-40c7-a20a-96860d4e4d7e.png`.
- `dawn_knight_ultimate.png`: `/workspace/scratch/96d4a4f6ee5e/generated_images/exec-15673e5f-c69f-41a7-9344-9480662fe167.png`.

## Read-only image inspection data

Cell bounds are `[left, top, right_exclusive, bottom_exclusive]` within each floor-rounded cell at alpha >64, in row-major order. They are measurements, not altered image data.

```json
[
  {
    "path": "assets/illustrated/characters/dawn_knight_motion.png",
    "cell_bounds_alpha64": [
      [
        83,
        68,
        226,
        284
      ],
      [
        63,
        81,
        239,
        281
      ],
      [
        61,
        84,
        231,
        280
      ],
      [
        69,
        49,
        242,
        282
      ],
      [
        65,
        83,
        275,
        271
      ],
      [
        69,
        79,
        245,
        273
      ],
      [
        66,
        52,
        231,
        274
      ],
      [
        68,
        51,
        239,
        273
      ],
      [
        81,
        56,
        230,
        256
      ],
      [
        71,
        54,
        229,
        257
      ],
      [
        70,
        57,
        235,
        257
      ],
      [
        50,
        108,
        254,
        231
      ],
      [
        86,
        54,
        237,
        258
      ],
      [
        70,
        56,
        238,
        259
      ],
      [
        76,
        55,
        224,
        259
      ],
      [
        55,
        67,
        248,
        254
      ]
    ],
    "grid_line_opaque_pixels": 0
  },
  {
    "path": "assets/illustrated/characters/shield_warden_motion.png",
    "cell_bounds_alpha64": [
      [
        74,
        69,
        243,
        272
      ],
      [
        64,
        79,
        248,
        271
      ],
      [
        58,
        79,
        241,
        269
      ],
      [
        61,
        63,
        246,
        270
      ],
      [
        67,
        76,
        267,
        262
      ],
      [
        61,
        72,
        237,
        264
      ],
      [
        52,
        62,
        253,
        265
      ],
      [
        63,
        55,
        242,
        265
      ],
      [
        78,
        59,
        231,
        252
      ],
      [
        71,
        59,
        233,
        253
      ],
      [
        66,
        59,
        230,
        254
      ],
      [
        58,
        114,
        254,
        226
      ],
      [
        85,
        59,
        233,
        250
      ],
      [
        71,
        64,
        249,
        250
      ],
      [
        63,
        64,
        237,
        250
      ],
      [
        54,
        70,
        245,
        250
      ]
    ],
    "grid_line_opaque_pixels": 0
  },
  {
    "path": "assets/illustrated/characters/storm_weaver_motion.png",
    "cell_bounds_alpha64": [
      [
        97,
        82,
        255,
        284
      ],
      [
        65,
        98,
        254,
        278
      ],
      [
        52,
        96,
        230,
        280
      ],
      [
        43,
        66,
        239,
        284
      ],
      [
        73,
        91,
        278,
        270
      ],
      [
        78,
        80,
        242,
        270
      ],
      [
        46,
        58,
        225,
        270
      ],
      [
        66,
        52,
        234,
        271
      ],
      [
        93,
        52,
        238,
        243
      ],
      [
        78,
        54,
        234,
        244
      ],
      [
        67,
        52,
        209,
        242
      ],
      [
        48,
        106,
        256,
        226
      ],
      [
        93,
        41,
        239,
        234
      ],
      [
        75,
        45,
        234,
        233
      ],
      [
        46,
        41,
        230,
        234
      ],
      [
        45,
        42,
        236,
        234
      ]
    ],
    "grid_line_opaque_pixels": 0
  }
]
```

