# ART_ORDER_05 — 新劇情插畫、無劍金毛頭像、戰鬥角色骨架試作

> **Status: WAITING FOR OWNER DISPATCH (2026-12-17).** Written by the integration line (Claude) after the ten-chapter story recompose (`10b3ad7`, `docs/requests/20261217-INT-story-recompose.md`).
> **Painter:** ChatGPT / Codex built-in image generation (GPT Image) on the owner's existing ChatGPT plan. No paid image API, no API key.
> **Why this tool:** most of the painted art in the game already comes from it (`docs/ART_PROMPTS.json`, generator `OpenAI image_gen`), so it gives the most consistent style.

## 給擁有人的中文摘要

**為甚麼要畫這些**

- 新故事裡有四個重要場面還沒有畫：
  - 第四章把黃金狗碗留在海底；
  - 第六章兩個一起把劍還給湖；
  - 第十章綠騎士把葉子帽戴在金毛頭上；
  - 終幕大家看著樹枝飛出去。
- 第四章現在用的舊插畫是「沙灘開宴會」，跟新故事不合。
- 還劍以後，對白頭像裡的金毛還拿著劍。第七到十章需要一套「沒有劍、拿著樹枝」的頭像。
- 戰鬥角色要做到跟宣傳畫一樣好看、動作順，要先試一個角色：一張可以拆成部件的金毛全身畫，加三個招式關鍵姿勢。我用 Godot 內建骨架把它做成動畫（不裝外掛），看得順眼再推到其他角色。

**派單方法（選一種）**

1. **Codex（最省事）**
   - 在 Codex 選這個儲存庫，分支選 `claude/keen-darwin-op0wyz`。
   - 先貼「第一步」那一行：只畫 4 張試畫。
   - 我們看過覺得好，再貼「第二步」。
2. **ChatGPT 聊天（不用 Codex）**
   - 開新對話，附上 `docs/collab/refs/ART_ORDER_05_cast_reference.jpg`。
   - 先貼第 0 節的 STYLE 段落，再逐張貼第 2 節的英文提示詞。
   - 下載的圖（PNG 也可以）放進同一個 Google Drive 資料夾，例如 `GoldenKnight_ART05`，檔名照第 2 節。
   - 告訴我資料夾名稱，我負責轉檔、提交、接進遊戲。

免費版 ChatGPT 每天能畫的張數有限，分幾天畫也可以。

### Dispatch — step 1 (pilot, 4 images)

```text
Read docs/collab/ART_ORDER_05_STORY_RECOMPOSE_AND_RIG_PILOT.md on branch claude/keen-darwin-op0wyz and, with your built-in image generation, produce ONLY the pilot deliverables A1, B1, C1 and C2 exactly as specified, obeying every iron law in section 0; save them only under docs/collab/inbox/art05/, append each final prompt to docs/ART_PROMPTS.json, and open a pull request into claude/keen-darwin-op0wyz. Do not change any code, test, data or existing asset.
```

### Dispatch — step 2 (after the owner approves the pilot)

```text
Continue docs/collab/ART_ORDER_05_STORY_RECOMPOSE_AND_RIG_PILOT.md on branch claude/keen-darwin-op0wyz: produce the remaining deliverables A2-A4, B2-B5, C3-C4 and, if possible, the optional C5-C6, matching the approved pilot images in docs/collab/inbox/art05/ and every iron law in section 0; save them only under docs/collab/inbox/art05/, append each final prompt to docs/ART_PROMPTS.json, and open a pull request into claude/keen-darwin-op0wyz. Do not change any code, test, data or existing asset.
```

---

## 0. Iron laws (apply to every image)

1. **Style canon.** Hand-painted gouache storybook with warm light, soft dark-brown ink outlines and visible brush texture.
   - Match `docs/collab/refs/ART_ORDER_05_cast_reference.jpg` and the files it was cut from: `assets/illustrated/hd/heroes/knight.webp`, `assets/illustrated/hd/story/ending_3.webp`, `party_sheet.png`, `story_cast.png`, `bosses_royal.png`, `bosses_avalon.png` and `hd/sprites/bosses/*.webp`.
   - Not 3D render, not anime cel shading, not pixel art, not photo.
2. **Animal kingdom only.** Every character is a dog or one of the named animal characters, standing upright with **paws — never human hands**. No humans anywhere.
3. **Dogs never get hurt.** No blood, wounds, bandages or pain. No weapon touches a body. Sad moments are gentle.
4. **Designs exactly as in the reference sheet** (breed, colours, outfit). Goldie's cape is **royal blue with gold trim**, not red.
5. **Original work.** Do not imitate any film or animation version of King Arthur, Merlin or the sword in the stone, or the look of any existing game. No text, letters, runes, logos, signatures, watermarks, frames or borders.
6. **Files and paths.**
   - Use the exact names below in `docs/collab/inbox/art05/`.
   - WebP lossy quality 90: RGB for scenes, RGBA for transparent images.
   - Never commit a PNG larger than 1 MB.
   - Never overwrite, move or delete an existing file.
7. **Record prompts.** Append one entry per final image to `docs/ART_PROMPTS.json` → `requests`, as `{"key": "art05/<file name>", "transparent": <true|false>, "prompt": "<final prompt>"}`.
8. **When something fails.** If an image still breaks a rule after three tries, deliver the best attempt and name the problem in the pull request. Do not invent a different design.

**STYLE** — paste in front of every prompt:

> Hand-painted gouache storybook illustration for a cozy all-ages mobile RPG, warm golden light, soft dark-brown ink outlines, rich but gentle colours, visible brush texture, clear readable shapes. All characters are anthropomorphic dogs and animals that stand upright and have paws, never human hands. No humans, no text, no letters, no logos, no signature, no watermark, no frame or border. Match the character designs in the attached reference sheet exactly.

**Character cards** — paste the cards a prompt names:

| Name | Card |
| --- | --- |
| GOLDIE | Goldie, a cheerful young golden retriever knight with fluffy golden fur and kind dark eyes, silver steel plate armour with gold edging and a small gold fleur-de-lis on the chest, a royal-blue cape with gold trim, brown leather belt and pouch |
| BEDIVERE | Bedivere, a stout tan-and-white English bulldog knight in steel armour with a blue tabard bearing a gold fleur-de-lis |
| LANCELOT | Lancelot, a slim red-and-cream Shiba Inu knight with a silver helmet with a blue plume, a blue cape and a tall spear |
| TRISTAN | Tristan, a short-legged Pembroke corgi bard with a teal feathered cap, a teal cape and a small golden harp |
| GAWAIN | Gawain, a big St. Bernard knight with a fur-collared orange cape and a stone hammer |
| MERLIN | Merlin, an elderly white Shih Tzu wizard with long white fur, a navy-blue pointed hat with gold stars, a teal-green starry robe and a star-topped wand |
| LADY | the Lady of the Lake, a fluffy white Samoyed in a flowing pale-aqua gown with strings of pearls and a pearl tiara |
| MORGANA | Morgana, a red fox sorceress with long auburn hair, a plum-purple robe and a staff topped with a violet crystal |
| MORDRED | Mordred, a lean black-and-tan Doberman knight in dark steel armour with a tattered crimson cape |
| KRAKEN | the Kraken king, a big teal-and-plum octopus with gold bands on its tentacles, a golden scallop-shell crown and strings of pearls |
| GREEN KNIGHT | the Green Knight, a towering, jolly knight whose armour is grown from moss, leaves and bark, with antlers rising from his helm |
| CROW KING | the Crow King, an old dark-green crow with a leather satchel, a brass ring over one eye and a small unlit brass lantern |
| MOON WOLF | the Moon Wolf King, a huge silver-white spirit wolf with flowing misty fur and pale-blue swirl markings |
| JELLYFISH | the Jellyfish Empress, a glowing pink-violet jellyfish |
| SALAMANDER | the Azure Salamander, a blue lizard with dark slate back plates and a tail of soft blue flame |

---

## 1. Deliverables at a glance

| ID | File (in `docs/collab/inbox/art05/`) | Generate at | Used for | Pilot |
| --- | --- | --- | --- | --- |
| A1 | `a1_c4_bowl_stays.webp` | 1536×1024 RGB | `STORY_C4L6_AFTER_04`–`08`, replacing the old beach-feast painting | ✅ |
| A2 | `a2_c6_return_sword.webp` | 1536×1024 RGB | `STORY_C6L6_AFTER_14`–`16` | |
| A3 | `a3_c10_leaf_hat.webp` | 1536×1024 RGB | `STORY_C10L4_AFTER_11`–`14` | |
| A4 | `a4_c10_stick_seen.webp` | 1536×1024 RGB | `STORY_C10_TEASER_05` (the reveal after the `prologue_4` callback) | |
| B1–B5 | `b1_goldie_stick_normal.webp`, `b2_goldie_stick_happy.webp`, `b3_goldie_stick_serious.webp`, `b4_goldie_stick_surprised.webp`, `b5_goldie_stick_tired.webp` | 1024×1024 RGBA | Goldie's dialogue portraits after the sword is returned: `STORY_C6L6_AFTER_16` onward, chapters 7–10, `c10_teaser` | B1 ✅ |
| C1 | `c1_goldie_rig_pose.webp` | 1024×1024 RGBA | Source for the cutout skeleton rig | ✅ |
| C2 | `c2_goldie_ready.webp` | 1024×1024 RGBA | Look target: battle-ready stance | ✅ |
| C3 | `c3_goldie_charge.webp` | 1024×1024 RGBA | Key pose: forward lunge | |
| C4 | `c4_goldie_leap.webp` | 1024×1024 RGBA | Key pose: jumping overhead strike | |
| C5 | `c5_goldie_parts.webp` (optional) | 1024×1024 RGBA | Separated parts sheet, 4×4 | |
| C6 | `c6_goldie_head_variants.webp` (optional) | 1024×512 RGBA | Blink and shout heads | |

- **Story scenes (A):** keep every character and key object inside the **central 4:3 area** (about 1365×1024); the integrator crops to 1344×1008, the size of the current HD story panels.
- **Transparent images (B, C):** if transparency is unavailable, use a flat pure-white background with no shadow and no floor; the integrator cuts it out.

---

## 2. Prompts (STYLE + cards + text below)

### A1 — `a1_c4_bowl_stays.webp` (chapter 4: the bowl stays under the sea)

> Cards: GOLDIE, BEDIVERE, TRISTAN, KRAKEN. Scene: deep inside the sunken undersea palace of Lyonesse — coral columns, soft light rays falling from far above, drifting air bubbles. In the centre, Goldie gently sets a glowing golden dog bowl, heaped with food that never runs out, on a coral pedestal in front of a crowd of hungry little Lyonesse puppies who each float inside their own round air bubble, eyes shining. Beside Goldie, Bedivere gazes back at the sausages in the bowl with a heartbroken, comic longing face while bravely lifting a paw in salute. Tristan smiles warmly with his harp. Behind them the Kraken king, humble and teary with relief, holds his tentacles together; a cracked black crest lies in pieces beside him. Mood: warm, bittersweet, generous. Landscape, everything important inside the central 4:3 area.

### A2 — `a2_c6_return_sword.webp` (chapter 6: carrying the sword back together)

> Cards: GOLDIE, BEDIVERE, LADY, LANCELOT, TRISTAN, GAWAIN, MERLIN, MORGANA, MORDRED. Scene: a calm, glowing lake in Avalon at sunset, mist on the water, blossoming apple trees on a far isle, four tiny warm lights on the distant hills. Knee-deep in the shallows, Goldie (no crown, no helmet) carries the sheathed sword crosswise, gently holding its hilt in his mouth like a fetch stick, while Bedivere supports the other end — the scabbard, with a thin crack of light along it — in both paws, eyes wet but brave. Rising from the water in front of them, the Lady of the Lake reaches out both paws to receive it, rings of light spreading on the water. On the grassy shore behind, Lancelot, Tristan, Gawain, Merlin, Morgana and Mordred watch quietly. Mood: gentle, solemn, hopeful. Landscape, everything important inside the central 4:3 area.

### A3 — `a3_c10_leaf_hat.webp` (chapter 10 ending: the leaf hat)

> Cards: GOLDIE, GREEN KNIGHT, GAWAIN, SALAMANDER, CROW KING, MOON WOLF, JELLYFISH, BEDIVERE, LANCELOT, TRISTAN, MERLIN, LADY, MORDRED. Scene: the great Round Table hall of Camelot in warm evening light. In the middle of a huge round wooden table a friendly blue-flame fire burns in a stone hearth, with the small Azure Salamander curled up happily in the flames. Around the table sit the Crow King, the Moon Wolf King and the Jellyfish Empress dozing inside a big clear bubble. In the foreground the towering Green Knight bends down, laughing, and places a round hat woven of fresh green leaves — just taken from between his own antlers — on Goldie's head. Goldie has no sword, only a little wooden stick tucked in his belt, and looks up surprised and delighted. Gawain laughs beside them holding a pair of hedge shears. Around the table Bedivere, Lancelot, Tristan, Merlin and the Lady of the Lake cheer; Mordred smirks with his arms folded. Mood: joyful homecoming feast. Landscape, everything important inside the central 4:3 area.

### A4 — `a4_c10_stick_seen.webp` (finale: this time everyone sees who threw it)

> Cards: GOLDIE, MERLIN, BEDIVERE, LANCELOT, TRISTAN, GAWAIN, MORDRED. Scene: a grassy hilltop above Camelot on a bright, windy morning, the castle small in the valley behind. Goldie, wearing his round leaf hat and his blue cape, throws a wooden stick high into the sky in plain view; Merlin stands beside him with a knowing grin. Around them Bedivere, Lancelot, Tristan, Gawain, Mordred and a crowd of little Camelot puppies watch the stick fly, pointing and laughing; one tiny puppy is already racing after it. Both the stick and the thrower must be clearly visible. Mood: warm and open, the story beginning again. Landscape, everything important inside the central 4:3 area.

### B1–B5 — swordless Goldie dialogue portraits

Shared text for all five:

> Card: GOLDIE. Dialogue portrait, bust-up from the top of the head to mid-chest including one front paw, three-quarter view facing toward the right side of the image, centred. Use identical framing for every expression: top of the head about 8% below the top edge, eyes at about 38% of the height, same size. Goldie exactly as in the reference — golden retriever, silver plate armour with gold edging, royal-blue cape with gold trim — but WITHOUT any sword or scabbard: instead he holds a plain wooden stick (a small forked branch with two leaves) in his front paw. Transparent background (if not available: flat pure white, no shadow, no floor). Expression: …

| ID | Expression ending |
| --- | --- |
| B1 normal | calm and friendly, mouth slightly open in a small smile, ears relaxed |
| B2 happy | beaming, eyes squeezed into happy crescents, mouth wide open with tongue showing, stick raised joyfully |
| B3 serious | determined, brows lowered, mouth closed, ears forward, stick held firmly in front of his chest like a promise |
| B4 surprised | eyes wide, ears up, mouth in a small "o", stick almost slipping from his paw |
| B5 tired | sleepy, half-closed eyes, a big yawn, ears drooping, stick resting on his shoulder |

### C1–C6 — battle rig pilot (Goldie knight only)

Shared rules: same character, same scale (about 900 px tall in a 1024 square) and the same ground line near the bottom for C1–C4. Flat, even front lighting. No cast shadow, motion blur, slash trails or other effects (the game adds its own). Transparent background (or flat pure white).

| ID | Text after the card GOLDIE |
| --- | --- |
| C1 rig pose | Full body, side view facing right, standing in a relaxed A-pose for 2D cutout animation: both front legs (arms) held slightly away from the torso with open, relaxed paws and NO weapon, hind legs slightly apart, tail clearly separated from the legs, cape hanging straight down behind the back without covering the arms or legs. No limb overlaps the torso except at the joints. |
| C2 ready | Full body, side view facing right, battle-ready stance: knees bent, longsword held forward in both paws, cape lifting slightly, alert happy face. |
| C3 charge | Full body, facing right, fast forward lunge slash: body leaning far forward, front paw thrusting the longsword ahead, cape and ears streaming back. |
| C4 leap | Full body, facing right, at the top of a jumping overhead strike: longsword raised high in both paws above the head, body arched, hind paws tucked, cape billowing; feet about 200 px above the ground line. |
| C5 parts (optional) | A 4×4 sprite parts sheet for cutout animation at the same scale as C1, one part per cell, centred, no part touching a cell edge. Draw each part complete, including areas normally hidden behind other parts, with extra rounded overlap at every joint. Cells: 1 head (side view, facing right), 2 both ears side by side, 3 torso with breastplate, 4 hips with armour skirt, 5 cape, 6 front upper arm with pauldron, 7 front forearm with gauntlet and paw, 8 back upper arm, 9 back forearm with paw, 10 front thigh, 11 front lower leg with greave and paw, 12 back thigh, 13 back lower leg with paw, 14 tail, 15 longsword, 16 plain wooden stick. |
| C6 head variants (optional) | Two heads side by side at the same angle and scale as the head in C1: left with eyes closed (blink), right with mouth wide open (battle shout). 1024×512. |

---

## 3. Acceptance checklist (integrator review)

1. **Designs and style.**
   - Every character matches the reference sheet.
   - Style matches the existing paintings.
   - No style drift between images of the same set.
2. **Content rules.**
   - Paws only, no humans.
   - No injuries.
   - No text, watermark or border.
3. **Files.**
   - Exact file names.
   - WebP quality 90.
   - Clean alpha (no white halo) on B and C.
4. **Story scenes (A):** key content inside the central 4:3 area.
5. **Portraits (B1–B5):** the same framing, so swapping expressions does not make the head jump.
6. **Rig pilot.**
   - C1 has separated limbs and an empty-pawed A-pose.
   - C1–C4 share scale and ground line.
7. **Prompt log:** every image is recorded in `docs/ART_PROMPTS.json`.

---

## 4. After delivery (integration line)

1. **Story scenes (A).**
   - Crop to 1344×1008.
   - Move to `assets/illustrated/hd/story/` and register in `docs/HD_ART_MANIFEST.json` (batch `art05`, SHA-256, mipmaps `.import`).
   - Add the new story ids to the story art resolver.
   - Point the 插畫 column of the keys in section 1 at them in `docs/STORY.md`, then rebuild the story data.
2. **Portraits (B).**
   - Add a swordless portrait set for Goldie, used from `STORY_C6L6_AFTER_16` through chapters 7–10 and `c10_teaser`.
   - Today the dialogue box borrows battle poses, which still hold the sword.
3. **Rig pilot (C).**
   - Build a cutout rig with Godot's built-in `Skeleton2D` / `Bone2D` / `Polygon2D` (no plugin).
   - Animate idle, run, attack, a cute dizzy hit and victory, using C3/C4 as keyframes.
   - Compare it side by side with the current battle sprite in real OpenGL frames at 360×640 and 390×844.
   - If it is clearly better, `ART_ORDER_06` extends the same recipe to the mage, the archer, the four companions and the bosses.
   - The wooden-stick part also allows an optional act-three weapon swap; that needs the owner's approval.
4. **Checks before the work counts as done:** full Godot regression, `export/preflight_mobile.py`, both PCK exports with size report, dialogue and battle captures.
5. **Legacy assets.** Files checked by the legacy preflight (`ART_ORDER_01`–`04`, `docs/ART_MANIFEST.json`, `story_1..6.png`, `skins/*.webp`, `class_codex/*.webp`) stay untouched.
