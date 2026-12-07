# Art Work Order 03 — Story Continuity Redraws & Multi-Breed Playable Heroes (Wave 2 / P1)

> **Status**: **COMPLETED & ACCEPTED — Live OpenGL PASS** (PR #62 `art/order-03-story-and-heroes` @ `00380d3`, unified into `antigravity/dual-ai-commercial-foundation` at `v1.0.0-rc4` on 2026-12-06)  
> **Owner**: ChatGPT / Codex (Storybook Art Director)  
> **Reviewer**: Antigravity (Live Godot 4.7.2 OpenGL Visual Audit & `< 80 MB` Mobile PCK Gate — Real Android/iOS PCK verified `74.80 MiB < 80 MiB`)  
> **Target Branch**: `art/order-03-story-and-heroes` (branched directly from latest `antigravity/dual-ai-commercial-foundation`)  
> **STRICT Allowed Write Paths**: `assets/illustrated/**`, `docs/ART_MANIFEST.json`, `docs/ART_PROMPTS.json` ONLY.  
> **STRICTLY FORBIDDEN**: Do NOT modify `ui/`, `game/`, `core/`, `platform/`, `export/`, `i18n/`, `project.godot`, or `.github/workflows/`.

---

## 0. Mandatory Technical & Worldbuilding Iron Laws

1. **100% Pure Dog / Animal Fairy-Tale Kingdom (ZERO Humans!)**:
   - NEVER draw human 5-fingered hands, human faces, or human-proportioned silhouettes. Every royal knight, citizen, wizard, and water spirit MUST have anatomically consistent **fluffy canine paws** and warm storybook animal proportions matching `story_cast.png` and `party_sheet.png`.
2. **Mobile Payload Compression Rule**:
   - Every updated or newly added `.png.import` / `.webp.import` texture larger than `64 KB` MUST use Lossy WebP (`compress/mode=1`, `compress/lossy_quality=0.90`), preserving `< 80 MB` total mobile PCK (`python3 export/preflight_mobile.py` must pass).
3. **Exact Sheet Grid Preservation**:
   - `story_1.png` through `story_6.png` are **4 columns × 2 rows** grids mapped by `ui/illustrated/art_catalog.gd`. Keep identical pixel dimensions and exact panel indices so zero GDScript UV coordinates break!

---

## Batch 1 (P0 Priority — Eliminate All Story Timeline Spoilers & Human-Hand Artifacts)

Forensic inspection of `story_1.png`–`story_6.png` against `i18n/story.csv` caught **7 specific continuity / anatomy contradictions** that must be corrected cleanly on the existing 4×2 sheets:

| File | Grid Slot (0-indexed Col, Row) | Current Defect | Exact Required Correction |
| :--- | :--- | :--- | :--- |
| `assets/illustrated/story_1.png` | `(2, 0)` `prologue_3` | Shows Goldie himself, Corgi Tristan (Ch.4), and St. Bernard Gawain (Ch.5) tugging Excalibur together | Paint **3 proud, unnamed arrogant Camelot knights** (e.g. armored Greyhound, Poodle, Husky) failing one-by-one to pull the sword from the stone — **NO Goldie, NO Tristan, NO Gawain, NO Merlin**. |
| `assets/illustrated/story_1.png` | `(3, 0)` `prologue_4` | Goldie is already wearing full royal blue-and-gold knight plate armor before pulling the sword | Paint young **unarmored Golden Retriever pup** wearing only a simple countryside **blue star bandana** (matching `extra_cast.png` Row 2!) leaping happily after a flying wooden stick toward the sword in the stone. |
| `assets/illustrated/story_2.png` | `(1, 0)` `c2_prologue_2` | Villain **Morgana** is sleeping peacefully at the Round Table, and Ch.3–Ch.5 cast (Lady of the Lake, Tristan, Gawain) + Goldie himself are sleeping there | Paint **generic Camelot guard dogs** asleep around the Round Table under violet sleeping thorns — **NO Morgana, NO Goldie, NO Lady of the Lake, NO Tristan, NO Gawain** (Lancelot does not sleep either). |
| `assets/illustrated/story_2.png` | `(2, 0)` & `(3, 0)` `c2_ending_1` & `c2_ending_2` | Villain Morgana (who kidnaps Merlin *that very night!*), Lady of the Lake, Tristan, and Gawain all cheer in Ch.2 | Limit the Ch.2 cheering party strictly to **Goldie, Bedivere (Bulldog), Lancelot (Shiba Inu), Merlin (Shih Tzu), and woken Green Knight / Camelot guard dogs** — **ZERO Morgana, ZERO Lady of the Lake, ZERO Tristan, ZERO Gawain**. |
| `assets/illustrated/story_3.png` | `(1, 0)` `c3_prologue_2` & `(3, 0)/(0, 1)` `c3_ending_2/3` | `(1, 0)`: Samoyed Lady of the Lake has **uncanny human 5-fingered hands**; `(3, 0)` & `(0, 1)`: Ch.4 Tristan and Ch.5 Gawain appear at Ch.3 coronation & Fetch Day | `(1, 0)`: Replace human hands with graceful **fluffy white Samoyed paws** holding shimmering lake mist (matching `story_cast.png`).<br>`(3, 0)` & `(0, 1)`: Coronation & Fetch Day cast = **Goldie, Bedivere, Lancelot, Merlin, Lady of the Lake, and redeemed Morgana (Fox)** — **NO Tristan, NO Gawain** yet! |
| `assets/illustrated/story_4.png` | `(3, 0)` `c4_ending_2` | Ch.5 St. Bernard Gawain celebrates the Golden Dog Bowl in Ch.4 before being met in Ch.5-1 | Replace Gawain with happy Camelot townsfolk dogs; keep **Goldie, Bedivere, Lancelot, Tristan (Corgi), Merlin, Morgana, Lady of the Lake** celebrating around the glowing Golden Dog Bowl. |
| `assets/illustrated/story_5.png` | `(0, 0)`, `(1, 0)`, `(2, 1)` `c5_prologue_1/2`, `c5_ending_3` | Text states *"Bedivere stayed to guard the bowl; Goldie and Lancelot set forth"* (`STORY_C5_PROLOGUE_05`), yet art shows Bedivere, un-met Gawain, Tristan, Morgana, Lady of the Lake all departing together | `(0, 0)` & `(1, 0)`: Show **Bedivere waving farewell beside the Golden Bowl at Camelot gates while Goldie & Lancelot (plus Merlin optional)** set out toward the flaming/snowy Twin Dragon Peak (**NO Gawain yet**). `(2, 1)`: Climbing snowy slope with **Goldie, Lancelot, and newly met Gawain (St. Bernard)**. |
| `assets/illustrated/story_6.png` | `(3, 0)` `c6_ending_2` | Samoyed Lady of the Lake receiving Excalibur has **human 5-fingered hands** | Replace human hands with **fluffy white Samoyed paws** gently receiving Excalibur & its Avalon scabbard over glowing water lilies. |

---

## Batch 2 (P1 Blockbuster Revenue Expansion — True Multi-Breed Playable Heroes Phase 1)

Currently all 6 playable heroes are Golden Retrievers in different class outfits. To unlock massive collector appeal and conversion lift for `v1.1`, paint the first 2 iconic Round Table breeds as playable heroes (matching `class_codex/shield_warden.webp` framing and `art_phase1_heroes.json` schema):

1. **`assets/illustrated/class_codex/lancelot_shiba.webp`** (`512×256` Lossy WebP q=0.90):
   - **Sir Lancelot (Shiba Inu Lancer)** lunging forward with silver-plumed helm, royal blue mantle, and gleaming silver lance piercing two startled straw scarecrows in Camelot courtyard.
2. **`assets/illustrated/class_codex/tristan_corgi.webp`** (`512×256` Lossy WebP q=0.90):
   - **Sir Tristan (Corgi Bard Knight)** strumming his gilded harp in mid-hop as shimmering azure musical notes arc across sunlit seaside cliffs toward crab pirates.
3. **`assets/illustrated/class_codex/art_round_table_heroes.json`**:
   - Same schema as `art_phase1_heroes.json` (`portrait_xywh_in_asset` + `sha256` + `size`) so Antigravity can wire both heroes cleanly into `HeroClassSelect` & `CharacterCard` with zero guesswork.

---

## Acceptance Gate (Antigravity Live OpenGL Verification)
- Open PR from `art/order-03-story-and-heroes` targeting `antigravity/dual-ai-commercial-foundation`.
- Antigravity will visually audit every repainted panel side-by-side against `i18n/story.csv`, verify zero human-hand artifacts, verify `< 80 MB` mobile PCK via `python3 export/preflight_mobile.py`, and run full Godot regression (`tools/run_tests.sh`).
