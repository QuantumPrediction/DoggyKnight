# Combat and armory benchmark

PR #63, based on `7667660`. Linux, official Godot 4.7.2, 360×640, dummy audio and display. Five runs per revision on the same CPU core, alternating order. The first pair was slower on both revisions. Values below are medians. Frame times include the complete stress fixture with its physics, effects and actors. Simulation runs at fixed 60 Hz with no wall-clock pacing. The two narrower tests isolate CPU work.

| Workload | Baseline | Candidate | Throughput gain |
|---|---:|---:|---:|
| Boss encounter, 1,200 frames after 240 warm-up frames | 2,250.731 ms | 1,780.942 ms | +26.4% |
| 24 illustrated enemies, 28,800 pose updates | 152.447 ms | 46.616 ms | +227.0% |
| 300 complete level 3→4 sword previews, full inventory and six loadouts | 576.416 ms | 164.431 ms | +250.6% |

The median P99 frame time fell from 2.912 to 2.571 ms. Every boss run had 752 shots and 211 hits. The art checksum was 825288729 for both versions and the preview checksum was 7491. The ordinary actor benchmark advances the original animations at authored speeds and changes their facing. Camera, rendering resolution, combat difficulty and the shipping frame cap are unchanged.

Use the same driver in both source trees, after resource import:

```sh
godot --headless --fixed-fps 60 --audio-driver Dummy --resolution 360x640 res://tools/perf/combat_bench.tscn
```

A fresh campaign with the knight, normal difficulty and seed 7 cleared 36 rooms, six chapter bosses and the ending. All 37 attempt records matched the baseline, including the single revive. A separate process reopened the final save with the same hash. The 1,272-test suite passed. Pre-existing engine exit resource warnings persist. Android and iOS resource packs measured 74.8266 and 74.8267 MiB respectively.

The whole-game +200% goal remains open. The next measurement is sustained frame time on physical iOS and Android hardware.
