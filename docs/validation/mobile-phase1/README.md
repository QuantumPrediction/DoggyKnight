# Golden Knight — Phase 1: characters and player progression

2026-12-03 (Hong Kong). Implementation on `codex/mobile-phase1`, based on the approved plan at `bd57d8fd9417e0f75ddac1a524a51551675b52e9`, stacked over draft #51. The owner approved implementation and asked for gradual, compelling progression. **Phase 2 has not started.** This is a reviewable Phase 1 candidate, not a store-ready release or a claim of proven retention.

## 24 implemented player-facing improvements

These are this mission's changes. The prior craft pass's 27 changes are excluded. Tests, documents and SDK placeholders are not counted as upgrades.

| # | Change | Implementation / evidence |
| --- | --- | --- |
| 1 | Six illustrated character cards in a 3 × 2 selector | `ui/screens/class_select.gd`, `ui/characters/character_card.gd` |
| 2 | Locked characters retain a full portrait, identity and readable playstyle preview | `character_card.gd`, `character_access_panel.gd` |
| 3 | New character tactics display values from their actual tuning resources | `core/characters.gd`, six `data/player/characters/*.tres` |
| 4 | Earnable heroes show gold and character-shard prices, balances and exact shortfalls | `character_access_panel.gd` |
| 5 | Unlocking requires a cost/balance confirmation; write failure leaves the wallet unchanged | `HeroUnlocks`, `SaveService`, mobile transaction tests |
| 6 | Daily trial status distinguishes available, reserved, active and used, with a UTC reset countdown | `DailyTrials`, access panel |
| 7 | Leaving character selection preserves an authorized trial reservation | reserved/active state tests |
| 8 | A story trial covers the same six-room chapter through camps, retries and relaunch | `RunAccess`, flow checkpoint test |
| 9 | Endless runs resume at the last cleared wave with their character, next wave and used revive flag | `EndlessCheckpoint`, mobile flow test |
| 10 | Shield Warden: stop after moving to guard the front, then counter once | `game/characters/shield_warden.gd`; front/rear/cooldown tests |
| 11 | Storm Weaver: actual movement charges a bounded chain lightning attack | `storm_weaver.gd`; unique target and charge tests |
| 12 | Dawn Knight: six melee contacts charge a five-second ranged blade window after an ultimate | `dawn_knight.gd`; charge/range/expiry tests |
| 13 | The existing combat readout shows each new character's live mechanic meter | `player.gd`, `ui/hud/combat_readout.gd`; threat warnings retain priority |
| 14 | Combat identifies the character and labels a trial as “本局試玩” | `ui/hud/hud.gd` |
| 15 | All six characters remember separate equipment presets while sharing the collection | `EquipmentInventory`; archetype restrictions remain enforced |
| 16 | Selection keeps usable actions in the safe area and contains keyboard/controller focus; Back cancels a spending confirmation first | 24 layout states: six characters × two phone sizes × notch/no notch |
| 17 | First-ever stage clears award 10 character shards | `journey.tres`, `JourneyProgression`; stable room IDs |
| 18 | Replayed stage clears award 2 shards; duplicate callbacks within a run award nothing | replay/idempotency tests |
| 19 | Each character retains mastery across runs, with six named ranks and a visible next-rank bar | `journey.tres`, access panel |
| 20 | A Journey page shows permanent progress across six chapters / 36 rooms | `ui/characters/journey_panel.gd` |
| 21 | Players can pin the earnable character they want next | persisted `journey.target_character` |
| 22 | Victory reports show shard income, character mastery and rank-up feedback, followed by the next goal | `ui/screens/results.gd`; failed saves show Retry Save |
| 23 | Defeat explains that banked progression remains and presents a next goal | `ui/screens/failure.gd` |
| 24 | Existing players retain their three original characters, currencies, presets and recorded chapter/stage history | v1–v11 migration; no fabricated purchase ownership |

New art comprises nine generated portraits, motion sheets and ultimate emblems. [Art provenance](art.md) and [encoding hashes](art-encoding.json) distinguish PNG masters from the shipped WebP assets. The new characters keep their signature costume in battle; their equipment stats/presets work, but the old three heroes' socket-based armor overlays have not been repainted for these three new silhouettes.

## Progression design

The loop is **learn movement and stop-to-attack → clear a room → see banked progress → choose a different playstyle or improve equipment → tackle the chapter boss**. Chapters, equipment affinities, build routes, camp activities and escalating enemy content already exist; this pass connects character ownership and permanent goals to that loop. It does not count those existing systems again.

| Player point | Concrete payoff / next choice |
| --- | --- |
| New save | Golden Knight is free. Existing starter equipment currency remains 250 gold. No purchase prompt appears. |
| First clear | 10 shards and one mastery clear; the result explains the next character goal. |
| Early rooms | Moon Sage costs 300 gold **or** 30 shards. Forest Ranger costs 450 gold **or** 45 shards. Gold spent here competes with equipment spending. |
| Third new clear | 30 shards can unlock Moon Sage without payment; mastery reaches its first promotion. |
| Continued exploration | First clears pay more than replays; replays still advance shards and the chosen hero's mastery. No progress expires for missing days. |
| Chapter finish | Existing next chapter / camp / hard-mode / endless progression remains. A temporary hero does not silently start another chapter. |
| Later play | Choose new rooms, another character's mastery, equipment or a harder run. Rank thresholds are 0, 3, 8, 16, 28 and 45 cleared rooms per character. |

These are **initial rules, not measured engagement or balance results**. There is no energy gate, punishment for missing a day, fabricated offer deadline, forced ad, or required payment to finish the same story. Only heroes 4–5 share one daily trial; claiming Ad-Free skips authorization playback but does not increase that quota. Normal production trial ads are intentionally unavailable until Phase 3; the isolated roster visit injects a clearly labelled mock authorization.

Character shards currently unlock heroes 2–3 only. Any surplus stays saved; a useful later sink (such as optional cosmetic spending or a disclosed exchange) still needs design before commercialization. Mastery currently grants visible ranks, not paid power. Longer-term economy, all-six performance balance, retention, price conversion and player comprehension are not validated by automated tests.

## Save and authorization boundaries

- v12 keeps the established tmp/bak recovery and a single equipment wallet. Character shards are separate from existing forging star-metal.
- Permanent rights are the union of starter, earned, legacy and verified store sources. An error/timeout cannot revoke cached rights; an explicit verified empty store result removes only store-sourced rights.
- Starter-pack and growth-fund reward IDs have an idempotent ledger; actual products, receipts, purchases, shop and fund rewards arrive in Phase 2.
- A reserved trial becomes active only after a successfully saved departure, bound to a run ID. It never enters permanent ownership. Midnight cannot revoke that active run. Backdating the clock cannot reclaim a finished observed day.
- Story restoration uses existing room checkpoints. Endless restoration uses the last completed wave, including the exact next encounter; unfinished-wave progress is not a crash snapshot. Returning to the title abandons an endless run. A persisted death does not become a free revive on restart.
- Local flags are not tamper-proof receipt validation. No RevenueCat, AdMob, tracking SDK or real payment is active. Browser persistence, mobile process death and actual native purchase reconciliation require later platform verification.

## Validation and remaining gate

See [checks.json](checks.json), final game/web logs, and the packaged verification log in this directory. Tests cover legacy migration, malformed input, earned unlocks, save failure, source reconciliation, daily boundaries, replay, real combat behavior, keyboard selection, story/endless restoration and bounds at 360×640 / 390×844 with a simulated notch. The shipped PCK verifier separately loads all six character resources and nine artworks, performs a disk roundtrip and an earned unlock in the isolated visit, and verifies all six chapters / 36 rooms and existing camp/training content.

**No new rendered game screenshots were captured.** The current cloud browser explicitly reports missing WebGL 2. It passes the game's separate file-hash and WebAssembly compilation diagnostics. This does not prove actual rendering, browser durable saving, animation quality, physical touch/controller feel, audio listening, performance or iOS/Android operation. Existing engine shutdown ObjectDB/resource warnings remain; passing assertion totals do not resolve them.

Phase 1 remains at the owner review / rendered-device gate. Next concrete step: play the isolated roster visit and a normal fresh save on a WebGL 2-capable browser, capture the 24 selector states and three new combat mechanics, verify a real browser reload, then confirm Phase 1 before starting PurchaseService and the shop. No merge, store activation, Windows package or Phase 2 implementation is included.
