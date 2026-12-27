"""Generate an isolated, debug-only C diagnostic. No production settings are written."""
from pathlib import Path
import argparse
from hashlib import sha256

HERE = Path(__file__).resolve().parent
DIGEST = {156: "381ff58f17606118b7854a46d991d9a32da1d43ba9d6742851ca1b48acdac621",
          288: "be5af9cfbd72d286c4e212203a550091d0dd057ffcf27d3707030ece14a95ffc"}


def build(target, ticks):
    repo = HERE.parents[3]
    if target.is_relative_to(repo):
        raise ValueError("Use a new directory outside the repository")
    target.mkdir(parents=True)
    tag = f"A6.2-8939e9e-C{ticks}"
    for line in (HERE.parent / "SOURCE_MANIFEST.sha256").read_text().splitlines():
        expected, name = line.split("  ")
        data = (repo / "game" / name).read_bytes()
        if sha256(data).hexdigest() != expected:
            raise ValueError(name)
        if name.startswith(("tests/", "performance/pass_", "performance/android_launcher")) or name.endswith((".md",".ps1",".py")):
            continue
        dest = target / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)

    def edit(name, *pairs):
        file = target / name
        text = file.read_text()
        for old, new in pairs:
            if text.count(old) != 1:
                raise ValueError((name, old))
            text = text.replace(old, new)
        file.write_text(text, newline="\n")

    edit("project.godot", ("performance/android_launcher.tscn", "performance/benchmark.tscn"))
    edit("export_presets.cfg", ("benchmark-passa3.apk", f"{tag}.apk"),
         ("1A4.2a-PassA3", tag), ("version/code=3", f"version/code={6200 + ticks}"))
    edit("performance/spike_config.gd", ('"C": 600.0', f'"C": {ticks}.0'))
    # Only the benchmark's replacement runner uses this generated script.
    runner = "performance/bounded_runner.gd"
    (target / runner).write_bytes((target / "app/gameplay/simulation_runner.gd").read_bytes())
    edit(runner, ("var _advance: Callable", f"var remaining: int = {ticks}\nvar _advance: Callable"),
         ("while _pending >= 1.0", "while remaining > 0 and _pending >= 1.0"),
         ("_pending -= 1.0", "remaining -= 1\n\t\t_pending -= 1.0"))
    driver = "performance/benchmark.gd"
    edit(driver,
         ("res://app/gameplay/simulation_runner.gd", "res://" + runner),
         ("extends Node\n", f'extends Node\nconst TARGET := {ticks}\nconst TAG := "{tag}"\n'),
         ("if not Config.DURATIONS.has(_profile)", f'_profile = "C"\n\t_smoke = false\n\t_output = "user://benchmark/{tag}"\n\tif not Config.DURATIONS.has(_profile)'),
         ("host.coordinator.runner = Runner.new(_timed_advance)", "begin_diagnostic()"),
         ('" smoke=", _smoke', '" diagnostic=", TAG'),
         ("_ticks.record(", "if ok: _ticks.record("),
         ('_frames.record(frame_ms)\n\tif _profile == "C":\n\t\tif host.step(frame_ms / 1000.0) > 0: spike.refresh_shadow_policy(host)',
          '''var complete := diagnostic_frame(frame_ms)
	if diagnostic_error != "":
		push_error(diagnostic_error)
		get_tree().quit(1)
		return
	if _profile == "C":'''),
         ("if elapsed >= (3.0 if _smoke else Config.DURATIONS[_profile]):\n\t\t_done = true", "if complete:"),
         ('"smoke_only": _smoke', '"smoke_only": true, "diagnostic": TAG, "cadence_stages": host.session.cadence_diagnostics()'),
         ("control.advance_time(host.coordinator.tick())", "var control_ok: bool = control.advance_time(TARGET)"),
         ('print("BENCH_COMPLETE', f'''if not control_ok or not authority_equal or result.final_tick != TARGET or result.tick_ms.count != TARGET \\
			or result.cadence_stages.size() != {ticks//12} or result.final_snapshot_digest != "{DIGEST[ticks]}":
		push_error("Invalid terminal diagnostic evidence")
		get_tree().quit(1)
		return
	print("BENCH_COMPLETE'''))
    with (target / driver).open("a", newline="\n") as stream:
        stream.write((HERE / "frame.gd.inc").read_text())
    for file in sorted(target.rglob("*")):
        if file.is_file():
            print(sha256(file.read_bytes()).hexdigest(), file.relative_to(target).as_posix(), sep="  ")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("target", type=Path)
    parser.add_argument("ticks", type=int, choices=DIGEST)
    args = parser.parse_args()
    build(args.target.resolve(), args.ticks)
