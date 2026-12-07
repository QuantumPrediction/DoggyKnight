# Six chamber suites and the mage’s upgrade cards

The reference is [#38](https://github.com/QuantumPrediction/DoggyKnight/pull/38), commit `04da56b0eed2b94a520d2576162c96c0aa25af85`, tree `74d17e6ec653070ab48f1cab3e6167cbf6c3ecdd`. Its twelve field and boss cues shared an eight-bar melody, a bridge, a chord cycle and four-quarter pulse. Its original masters passed the level, seam and mono checks. The owner requested a stronger musical identity for each series. We treated each of the six campaign chapters as a series.

[Draft #39](https://github.com/QuantumPrediction/DoggyKnight/pull/39) contains the tested implementation `c0b118b50b2b1522f4a091f250f43e38fe8a4613` (tree `9ab1e89db779d624656201c76d6045011a080011`). Web v13 is live from Site source `b481dfba644359e1112c7e02706373463c0f7863`. The final run passed 1,048/1,048 Godot checks and 9/9 web tests. Chromium played all twelve public selections, advancing between 8.35 and 9.11 seconds per cue with no reported media errors. The public engine and game-data integrity check also passed. [Delivered files and browser observations](web-validation.json)

## What to listen for

Each title is an independently written 32-bar score. A second, sample-aligned performance adds pulse and accents as danger grows. The chapter scores draw on 73 recorded instrumental samples across 16 timbres. The arrangement, performances and accompanying score files are in the repository. The previously shipped title, camp, story and result cues continue to play in their existing scenes.

| Chapter | Exploration | Boss battle |
| --- | --- | --- |
| 石中劍 | 小徑上的金色腳印 — flute and rocking harp in 6/8 | 空盔甲的三聲叩問 — low horn calls in 4/4 |
| 圓桌騎士 | 橡木廳的行列 — oboe over a four-beat procession | 荊棘決鬥的迴旋 — solo violin leads a three-beat duel |
| 湖中仙女 | 霧面上的倒影 — flute and harp in 5/4 | 鏡塔裡的兩個名字 — oboe phrases across 7/8 |
| 沉沒之國 | 里昂尼斯的潮鐘 — clarinet over a 6/8 tide | 八臂宮廷舞 — bassoon leads the four-beat dance |
| 紅龍與白龍 | 雪線上的兩道煙 — high flute in 3/4 | 雙翼對歌 — 6/8 horn and string replies |
| 卡姆蘭之戰 | 旗影下的歸途 — a cello-led walk in 4/4 | 阿瓦隆的誓約 — dark brass opens into a major-key middle section |

The listening room plays one complete loop of any of the twelve cues. Exploration uses the base recording. Boss previews include the danger layer at the game's maximum relative level of −3 dB. All preview files fade during their final 1.25 seconds and stream on demand. The in-game loops keep their natural join. The full set lasts 13 minutes 55 seconds. [Listen to all six chapters](https://doggy-knight-playtest.quantumprediction.chatgpt.site/music/) · [Written scores](../../../tools/audio/chapter_scores.py) · [Instrument credits](../../licenses.md)

## Audio measurements

Every cue was decoded from its shipped Ogg files. All 24 files changed. The twelve pairs last 60.0–94.12 seconds at 44.1 kHz stereo. Each pair has the same decoded sample count. All 36 loop checks passed across base, pressure and combined audio. Maximum-pressure mixes measured −16.2 to −15.3 LUFS, −3.9 to −2.0 dBTP before the in-game deck trim. The largest mono-fold loss was 1.16 dB. The 24 embedded score assets occupy 19,755,623 bytes (previously 14,232,134). Rebuilding all twelve cues from a fresh, verified sample cache reproduced all 24 Oggs byte-for-byte. [Baselines, thresholds, hashes, failures and mixer measurements](engineering.json) · [Rebuild the music](../../MUSIC_CLASSES_TYPOGRAPHY.md)

Loading a pressure stem after starting its base could put the two performances a mixer block apart. With identical old audio, the controlled test found persistent 56–92 ms offsets in 3 of 48 starts on the original runtime. With both assets ready before the two starts and a shared mixer lock, 0 of 48 control starts and 0 of 12 new-score starts exceeded 2 ms in the Linux Dummy mixer. The native probe verified 36 room bindings, six midboss bindings, pressure gain, mute and pause/restore, and measured actual bus samples. Stale-import attempts and earlier exploratory readings are retained in the JSON. Small-screen speakers, headphones, Web Audio output latency and independent listening remain open. Four objects and two resources were still reported at exit in the targeted lifetime suite.

## Upgrade choice from the actual mage run

The earlier playthrough showed the rank-three Handshake card still describing every fourth attack and the final Comet synergy character below its card. The new Handshake preview and combat use the same interval and multiplier. It displays four, three or two landed hits, including the next legal rank under Merlin's extra-level reward. Each synergy gets its own line. The card grows to fit the measured label and the other choices retain their separation. [Earlier gameplay frame](../chapter-one-hands-on/frames/handshake-rank-3-and-comet.png) · [Re-staged 360×640 production UI](mage-upgrade-cards.png)

The eight targeted UI tests passed, including the capped bonus, actual attack cycles, all three dual-synergy combinations, and ordinary/notched safe areas. The new picture uses the earlier mage route, skill ranks and offer in a staged first-chapter arena. The original playthrough supplies the evidence for camera movement and player input. To recreate it, set `CARD_CAPTURE_DIR` and launch Godot 4.7.2 with `--resolution 360x640 --script res://tools/capture_upgrade_cards.gd` on a graphical display.

The first full game run reached the default 300-second runner limit. The next completed run had 1 failure in 1,048 tests. Three new interface keys lacked the project's required UI_ prefix. We renamed those keys and kept the same Chinese text and assertions. An initial Web packaging attempt also exposed two empty lines in the translation CSV and now skips blank records. Human listening remains a separate acceptance step. The next playtest should record the first time a real player misses a warning sound while the new score is at full pressure, along with the chapter, playback device and timestamp. No target players participated in this round.
