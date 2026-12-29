"""Black-box V1 controls. Supply a fresh parent reference.log and optionally live overshoot fast.log files."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent


def records(text, tag):
    return [row for row in text.splitlines() if row.startswith(tag + " ")]


def corrupt(text, field="authority"):
    """Change one hex digit, retaining a well-formed digest."""
    hit, = re.finditer(field + r"=([0-9a-f]{64})", text)
    i = hit.start(1)
    return text[:i] + ("0" if text[i] != "0" else "1") + text[i+1:]


def synthetic(tick, route):
    # Four ticks/s. Reach 104, optionally take 1–3 steps, then take a final four.
    trace = ["Forward Mobile (synthetic Fast control)", "BEGIN Fast 108", "INITIAL 0 0"]
    steps = [4] * 26 + ([tick - 108] if tick > 108 else []) + [4]
    mark = 0
    for i, count in enumerate(steps, 1):
        mark += count
        elapsed = mark * 250000
        trace.append(f"F {i} {elapsed} {count*250000} {mark} 0.0 {count} 0 {elapsed} {mark*1000000} 0 0")
    trace.extend([f"DEADLINE {i} {elapsed} {mark} 0.0",
                  f"STOP {mark*1000000} 0.0 active_us={elapsed} paused_us=0",
                  f"END {mark} {elapsed} {elapsed} {i} 2026-12-28T00:00:28",
                  route, "LIVE_OK Fast 108", "EXIT 0"])
    return "\n".join(trace) + "\n"


def controls(out, fresh, live_logs):
    fast = out / "logs/fast.log"
    reference = out / "logs/reference.log"
    original, archive = fast.read_text(), reference.read_text()
    generated = records(fresh, "ROUTE")
    assert len(generated) == 12 and generated[:9] == records(archive, "ROUTE")
    rain108 = generated[6]
    silence = {int(r.split()[1]): r for r in generated[8:]}
    assert list(silence) == [108, 109, 110, 111]
    assert len({r.split("authority=")[1] for r in silence.values()}) == 4
    accepted = refused = 0

    def check(label, trace, cause=None, refs=fresh):
        nonlocal accepted, refused
        fast.write_text(trace)
        reference.write_text(refs)
        result = subprocess.run([sys.executable, str(HERE / "check.py"), str(out)],
                                capture_output=True, text=True, timeout=60)
        diagnostic = result.stderr.strip()
        if cause is None:
            assert result.returncode == 0 and not diagnostic, (label, diagnostic)
            assert result.stdout.splitlines()[-1:] == ["PORT_VERIFIED"], label
            accepted += 1
        else:
            assert result.returncode == 1 and "PORT_VERIFIED" not in result.stdout, label
            assert cause in diagnostic and "Traceback" not in diagnostic, (label, diagnostic)
            refused += 1
        print(label, "exit", result.returncode, diagnostic.splitlines()[0] if cause else "PORT_VERIFIED")

    mismatch = "Fast ROUTE mismatch at tick "
    conflict = "disagrees with END and final F"
    # The three original controls use the untouched nine-row reference.
    check("archive untouched", original, refs=archive)
    wrong = original.replace("ROUTE 108 events=670", "ROUTE 108 events=671")
    check("archive wrong count", wrong, mismatch+"108", archive)
    check("archive wrong tick and count", wrong.replace("ROUTE 108 ", "ROUTE 109 "), conflict, archive)
    check("correct 109 beside 108 END/F", original.replace(silence[108], silence[109]), conflict)
    check("rain substituted for silence", original.replace(silence[108], rain108), mismatch+"108")

    for tick, route in silence.items():
        trace = synthetic(tick, route)
        check(f"synthetic valid {tick}", trace)
        check(f"synthetic wrong authority {tick}", corrupt(trace), mismatch+str(tick))
        check(f"synthetic wrong count {tick}", trace.replace("events=670", "events=671"), mismatch+str(tick))
        check(f"missing reference {tick}", trace, "missing or unexpected silence reference",
              fresh.replace(route + "\n", ""))
        check(f"duplicate reference {tick}", trace, "Duplicate silence reference",
              fresh.replace(route, route + "\n" + route))
        if tick != 108:
            check(f"archive lacks {tick}", trace, f"Unverified: no Fast silence reference for tick {tick}", archive)
            relabel = silence[108].replace("ROUTE 108 ", f"ROUTE {tick} ")
            check(f"relabelled 108 as {tick}", synthetic(tick, relabel), mismatch+str(tick))

    trace = synthetic(110, silence[110])
    for key in ("ledger", "rng", "spell"):
        check("wrong " + key, corrupt(trace, key), mismatch+"110")
    for tag in ("ROUTE", "END"):
        row, = records(trace, tag)
        check("missing " + tag, trace.replace(row, ""), f"one {tag} record, found 0")
        check("duplicate " + tag, trace.replace(row, row+"\n"+row), f"one {tag} record, found 2")
        check("bare " + tag, trace.replace(row, tag), "malformed " + tag)
    check("invalid digest", trace.replace("authority=", "authority=z"), "malformed ROUTE")
    check("invalid count", trace.replace("events=670", "events=-1"), "malformed ROUTE")
    check("malformed reference", trace, "malformed ROUTE", fresh.replace(silence[110], "ROUTE 110"))
    check("bad END timestamp", trace.replace("T00:00:28", "T00:00:99"), "malformed END")
    check("END tick conflict", trace.replace("END 110 ", "END 109 "), "disagrees with final F")
    check("absent frames", re.sub(r"(?m)^F .*\n", "", trace), "missing F records")
    last = records(trace, "F")[-1]
    check("malformed F", trace.replace(last, "F bad"), "malformed F")
    check("F tick conflict", trace.replace(last, last.replace(" 110 ", " 111 ")), "inconsistent F tick")
    check("F credit conflict", trace.replace("110000000 0 0", "110000001 0 0"), "inconsistent F credit")
    check("F status conflict", trace.replace(last, last[:-1]+"1"), "inconsistent F catch-up status")
    for log_path in live_logs:
        measured = log_path.read_text()
        image = log_path.with_name("endpoint.png")
        if image.is_file():
            shutil.copyfile(image, out / "pics/fast/endpoint.png")
        endpoint, = records(measured, "ROUTE")
        tick = int(endpoint.split()[1])
        assert tick in (109, 110, 111) and endpoint == silence[tick]
        check(f"live valid {tick}", measured)
        check(f"live wrong authority {tick}", corrupt(measured), mismatch+str(tick))
    print(f"FAST_CONTROLS_OK accepted={accepted} refused={refused} live={len(live_logs)}")


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Run with assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("--live", nargs="+", type=Path, default=[])
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        controls(shutil.copytree(HERE / "evidence", Path(tmp) / "copy"),
                 args.reference.read_text(), args.live)
