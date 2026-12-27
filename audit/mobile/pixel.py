"""Build a disposable 156-tick Pixel stage diagnostic from the reviewed tree."""
from hashlib import sha256
from pathlib import Path
import sys

base = Path(__file__).resolve().parent
source = base.parents[1] / "game"
target = Path(sys.argv[1]).resolve()
if target.is_relative_to(base.parents[1]):
    raise SystemExit("Choose a new directory outside the checkout")
target.mkdir(parents=True)
for line in (base / "verified.sha256").read_text().splitlines():
    expected, path = line.split("  ", 1)
    data = (source / path).read_bytes()
    if sha256(data).hexdigest() != expected:
        raise ValueError(path)
    if path.startswith("tests/") or path.startswith("performance/pass_") or path.endswith((".md", ".ps1", ".py")):
        continue
    out = target / path
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)


def replace(name, before, after):
    file = target / name
    text = file.read_text()
    if text.count(before) != 1:
        raise ValueError(before)
    file.write_text(text.replace(before, after), newline="\n")


# Bypass the selector and its persistent profile file. Preserve camera, warmup,
# simulation runner and full spike load. Mark the result as ineligible for gates.
replace("project.godot", "performance/android_launcher.tscn", "performance/benchmark.tscn")
replace("export_presets.cfg", "benchmark-passa3.apk", "pixel-66fc1a8-stage156.apk")
replace("export_presets.cfg", 'version/name="1A4.2a-PassA3"', 'version/name="66fc1a8-stage156"')
driver = "performance/benchmark.gd"
replace(driver, 'if not Config.DURATIONS.has(_profile)', '_profile = "C"\n\t_smoke = false\n\tif not Config.DURATIONS.has(_profile)')
replace(driver, '_initial = host.session.snapshot()', '_initial = host.session.snapshot()\n\thost.session.enable_cadence_diagnostics(16)')
replace(driver, 'if elapsed >= (3.0 if _smoke else Config.DURATIONS[_profile]):', 'if host.coordinator.tick() >= 156:')
replace(driver, '"smoke_only": _smoke', '"smoke_only": true, "diagnostic": "66fc1a8-stage156", "cadence_stages": host.session.cadence_diagnostics()')
replace(driver, '" smoke=", _smoke', '" diagnostic=66fc1a8-stage156"')
replace("performance/spike_config.gd", '"C": 600.0', '"C": 156.0')
for path in sorted(target.rglob("*")):
    if path.is_file():
        print(sha256(path.read_bytes()).hexdigest(), path.relative_to(target).as_posix(), sep="  ")
