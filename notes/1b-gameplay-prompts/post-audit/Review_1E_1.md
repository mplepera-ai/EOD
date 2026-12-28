# Chief review · 1E.1 Touch and Discovery

**Ready for an independent audit and desktop play. Keep [#14](https://github.com/mplepera-ai/EOD/pull/14) in draft.** No gameplay blocker surfaced in the checks below. One error in the evidence checker should be addressed before relying on future Fast results. [Claude assignment](Claude_1E_1.md) · [Play sheet](Owner_Play_1E_1.md).

Reviewed head `b6a390bb585c551bb358aa936acfbbdf5c87a72f` against corrected 1D.3.3a `78be78bef9000a1a8fa5826aa676a671aeaab4b8`. Implementation `56fc6b7a1598a069bbc9b7e32a8ebd97f26d7a58`. Five additive game files cover the new scene, adapter, HUD, pointer routing and capture. No changes to the inherited clock, simulation, persistence, project launcher or other scenes.

## V1 · Fast route verification can silently skip the comparison

**Medium, test reliability.** [check.py lines 119–121](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/check.py#L119-L121) compares the Fast result only when the first ROUTE row starts with tick 108. The real [Fast log](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/evidence/logs/fast.log) ends on tick 108 with 670 events and matches the reference. The gap affects what a future green result can prove.

From the pinned repo root, run the following negative controls. Only the temporary evidence copy changes.

```python
from pathlib import Path
import subprocess,sys,tempfile,shutil
root=Path("notes/1e-1")
with tempfile.TemporaryDirectory() as folder:
    out=Path(folder)/"copy"
    shutil.copytree(root/"evidence",out)
    path=out/"logs/fast.log"
    original=path.read_text()
    assert original.count("\nROUTE 108 ")==1
    for name,changed in [("untouched",original),("wrong state",original.replace("ROUTE 108 events=670","ROUTE 108 events=671")),("wrong tick and state",original.replace("ROUTE 108 events=670","ROUTE 109 events=671"))]:
        assert name=="untouched" or changed!=original
        path.write_text(changed)
        proc=subprocess.run([sys.executable,str(root/"check.py"),str(out)],capture_output=True,text=True)
        print(name,proc.returncode,(proc.stdout if not proc.returncode else proc.stderr).splitlines()[-1])
```

| Case | Observed exit | Last line |
|---|---|---|
| Unchanged | 0 | PORT_VERIFIED |
| Wrong count at 108 | 1 | AssertionError |
| Wrong tick 109 and wrong count, despite END 108 | 0 | PORT_VERIFIED |

Require exactly one ROUTE row matching END and the last committed frame. Compare the entire row against an independently generated reference for that tick. A legitimate multi-tick frame can pass 108. If the reference for its actual endpoint is missing, mark it unverified or rerun for an exact 108 sample. Do not change the live clock to satisfy the checker. Include inconsistent tick, incorrect digest, extra row and legitimate overshoot controls.

## What I verified

- Running the author's Python checker over the archived logs, screenshots and inherited references reproduced [check.txt](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/evidence/check.txt) byte for byte, including PORT_VERIFIED. The submitted records show 1,367 focused checks, 5,177 gameplay checks, one known benchmark launcher failure, four routes, the storage boundary and 25 identical restart comparisons.
- Supplemental headless Godot **4.8.stable.official.6b1d9928d** on a reconstructed scratch project with the five additions checked against GitHub. Clock 3,174, edges 17,691 and profiles 8 passed. The original transfer probe now credited 1.25 ticks for Fast and 0.25 for Pause. F8 and F7 started their workers. Those probes cover dispatch. Full worker outcomes here come from the submitted evidence.
- Inspected the 28 submitted images. The old 832×468 post-drought collision appears resolved in both sizes. At 640×360 the card takes substantial space. Test whether a new player can follow the selected person and distinguish the drying crop at the opening scale.
- I did not execute the pinned 4.7.2 suite, produce fresh rendered frames, run Windows, observe human play or test devices. The following figures come from the submitted frame logs.

| Route | First draw at or past nominal duration | Target committed | Target drawn | Draw gaps ≥500 ms |
|---|---|---|---|---|
| [1×](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/evidence/logs/desktop.log) | 1,800.192 s, tick 1799 | 1,800.415 s | 1,800.972 s | 167 of 9,086, max 1.252 s |
| [4×](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/evidence/logs/fast.log) | 27.085 s, tick 104 | 27.617 s | 28.202 s | 35 of 39, max 1.289 s |

The desktop world matched the tick-1800 reference. Software rendering showed visible delays, especially at Fast. These runs do not quantify performance on the owner's PC or a phone.

## Disposition

Logic and Compatibility have favorable evidence pending reproduction. Scope passes this review. Endurance remains limited by checkpoint waits and the finite save horizon. Meaning and Experience need human observation. Explainability remains open for V1. Keep owner acceptance of 1D separate, preserve #10 and hold integration. Review findings before dispatching 1E.2.
