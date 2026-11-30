# Fixed native result screen comparison

Baseline is #42 at `507518dbe882a26c7ca6af5123e5b2d363226c81`. Both builds run the same Godot executable, Linux GL Compatibility renderer, 60 fixed frames/s, locale, hero, random seed, synthetic wave counters, elapsed time and kills. Start a production trial, set the stored best before entry and completed-wave count before a real player damage/down event. Story control uses the ordinary first room with dialogue already skipped. These captures exercise presentation and navigation; they are not organically played 43-wave runs.

Run at 360×640 and 390×844 with the latter using the simulated notch. Capture the settled 37/41, 43/41, 41/41, 1/0, 0/0, 0/41, 43/41 with affordable revival, the second down after revival at 44/41, and a story down. Each case opens in an isolated save. Reject if run/best/record status is wrong, title/retry/revive has a wrong signal or destination, currency changes outside revival, time/kills vanish, panel/buttons/record or its text breach the safe area, or visible buttons overlap. At least two new and missed result renders must actually differ within the dedicated record area. Keep both source fingerprints, expected case inputs and every failed attempt. Old control may lack a record panel and should reproduce its indistinguishable text for 37/41 versus 43/41. Layout and semantic observations from headless runs cannot establish pixel results. No human study or hardware performance result is implied.

The complete 600×270 heraldry revealed a separate failure in the second candidate. Freeze the inner-rule check before capturing the third candidate. Compare the bright core of the final gold status glyphs against the first bright row of the bottom inner rule, measured in a strip free of lettering at 86–88% of the card width. Reject any status with fewer than two vacant physical rows or missing gold glyph samples. The test does not measure antialiased fringe or a player's reading speed.

For repeatable X11 captures, import each checkout with the same Godot build. From this checkout run the same capture fixture against both roots, choosing fresh output directories.

```sh
bash docs/validation/endless-record/tools/run.sh /path/to/control /tmp/trial-before native
bash docs/validation/endless-record/tools/run.sh /path/to/candidate /tmp/trial-after native
python3 docs/validation/endless-record/tools/compare.py /tmp/trial-before /tmp/trial-after /tmp/trial-comparison
python3 docs/validation/endless-record/tools/clearance.py /tmp/trial-after /tmp/trial-comparison/text-in-frame.json
```
