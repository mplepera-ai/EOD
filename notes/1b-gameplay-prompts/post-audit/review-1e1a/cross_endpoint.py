"""From a candidate root, supply the printed probe and reference logs as arguments."""
from pathlib import Path
import tempfile, sys, subprocess, shutil, re

src = Path("notes/1e-1")
probe = Path(sys.argv[1]).read_text()
ref = Path(sys.argv[2]).read_text()
def rows(s):
    return [l for l in s.splitlines() if l.startswith("ROUTE ")]
assert "ENDPOINTS_OK" in probe and "REFERENCE_OK" in ref
assert len(rows(probe)) == 4 and rows(probe) == rows(ref)[-4:]
states = {int(l.split()[1]):l for l in rows(probe)}
assert list(states)==[108,109,110,111]
with tempfile.TemporaryDirectory() as tmp:
    out = shutil.copytree(src/'evidence',Path(tmp)/'scratch')
    (out/'logs/reference.log').write_text(ref)
    for n, target in states.items():
        # Synthetic elapsed time. The game probe observes a 1.5 s final interval.
        data = ["Forward Mobile (synthetic verifier input only)", "BEGIN Fast 108", "INITIAL 0 0"]
        for t in range(1,n-3):
            data.append(f"F {t} {t*250000} 250000 {t} 0.0 1 0 {t*250000} {t*1000000} 0 0")
        elapsed = (n+2)*250000
        credit = (n+2)*1000000
        data += [f"F {n-3} {elapsed} 1500000 {n} 2.0 4 0 {elapsed} {credit} 1 1",
                 f"DEADLINE {n-3} {elapsed} {n} 2.0",
                 f"STOP {credit} 2.0 active_us={elapsed} paused_us=0",
                 f"END {n} {elapsed} {elapsed} {n-3} 2026-12-28T00:00:29"]
        for m, substitute in states.items():
            # Change only the authority digest. Keep the tick and every other field.
            row = target.split("authority=")[0] + "authority=" + substitute.split("authority=")[1]
            (out/"logs/fast.log").write_text("\n".join(data + [row, "LIVE_OK Fast 108","EXIT 0",""]))
            run = subprocess.run([sys.executable,str(src/'check.py'),str(out)],capture_output=True,text=True,timeout=60)
            assert (run.returncode==0 and run.stdout.endswith("PORT_VERIFIED\n") and not run.stderr) if m==n else (run.returncode==1 and "PORT_VERIFIED" not in run.stdout and "Fast ROUTE mismatch" in run.stderr), (n,m,run.stderr)
            print(n,m,'accepted' if not run.returncode else 'refused')
print("CROSS_ENDPOINT_OK accepted=4 refused=12")
