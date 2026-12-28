# 1E.1a · Chief verification of V1

**V1 closed in the chief review.** The Fast endpoint now has to agree with the final committed frame, END and the complete parent silence row at the same tick. The old tick-109 false pass is rejected. Leave [draft #14](https://github.com/mplepera-ai/EOD/pull/14) unmerged. The next evidence needed for 1E.2 is [desktop first play](Owner_Play_1E_1.md). Owner acceptance of 1D remains separate.

## Scope and evidence

Reviewed `e9fa6552f42b059f3483ce630908e9f852abb69b` against `b6a390bb585c551bb358aa936acfbbdf5c87a72f`. GitHub reports only check.py, reference.gd, test_fast.py and V1.md under notes/1e-1. Verified the downloaded Git blob IDs. No change to the game, driver or archived evidence. Base `78be78bef9000a1a8fa5826aa676a671aeaab4b8`.

- **Archived evidence.** Running the updated checker reproduced the existing check.txt byte for byte and reached PORT_VERIFIED.
- **Supplied controls.** [50 of 50](review-1e1a/fresh-controls.log) with the newly generated parent reference, five accepted and 45 refused. These include the original false positive and the old nine-row archive.
- **Independent scene check.** With headless Godot 4.8.stable.official.6b1d9928d on reconstructed scratch copies, I used the Fast control and a controlled clock. From ticks 104, 105, 106 and 107, a 1.5 s interval credited six ticks. Each run committed four and kept two pending. All four [scene rows](review-1e1a/endpoints.log) matched the [parent generator](review-1e1a/fresh.log) in full.
- **Independent checker check.** For each scene tick I kept every field fixed and substituted each of the four authority digests in a synthetic trace. All four valid combinations passed and all 12 cross-tick substitutions failed with the expected message and no success marker. [Results](review-1e1a/cross.log).

| Trace tick / authority from | 108 | 109 | 110 | 111 |
|---|---|---|---|---|
| 108 | Accept | Reject | Reject | Reject |
| 109 | Reject | Accept | Reject | Reject |
| 110 | Reject | Reject | Accept | Reject |
| 111 | Reject | Reject | Reject | Accept |

### Limits

The [delivery record](https://github.com/mplepera-ai/EOD/blob/e9fa6552f42b059f3483ce630908e9f852abb69b/notes/1e-1/V1.md) reports 56 controls including three live overshoots and their three changed-digest cases on Godot 4.7.2. The separate evidence ZIP was unavailable here. I did not rerun those six rendered controls, the 30-minute session, D1, physical hardware or Windows testing. The supplemental probes exercise deterministic state and checker behavior. They do not measure rendering or confirm human comprehension.

### Reproduction

From the pinned candidate root, copy this [probe folder](review-1e1a/) to a separate scratch location. Supply an empty writable output folder, a disposable parent project at 78be78b and an isolated user directory. Use a matching engine and note its version. The files named fresh.log and endpoints.log in the probe folder are my records. Write your own to a new directory.

```sh
set -eu
godot --version
python3 notes/1e-1/check.py > "$OUT/check.txt"
cmp "$OUT/check.txt" notes/1e-1/evidence/check.txt
godot --headless --path "$PARENT/game" --script "$PWD/notes/1e-1/reference.gd" --quit-after 120 > "$OUT/fresh.log" 2>&1
echo "EXIT 0" >> "$OUT/fresh.log"
godot --headless --path game --script "$PROBES/fast_endpoint.gd" --quit-after 120 > "$OUT/endpoints.log" 2>&1
python3 notes/1e-1/test_fast.py "$OUT/fresh.log"
python3 "$PROBES/cross_endpoint.py" "$OUT/endpoints.log" "$OUT/fresh.log"
```

## First play handoff

Use a unique test project name before using F7 or F8. Give a player the first task on the play sheet without showing the controls. Record their own words about what they noticed, how they followed a person, whether cancelling was clear, and what they think changed. Include the first point where they wanted more explanation. Keep developer interpretation separate. Use these observations to scope **1E.2 · Why Villagers Act and Believe**. No 1E.2 build or integration is authorized by this review.
