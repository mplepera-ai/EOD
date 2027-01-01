"""Package a completed fresh suite without its temporary profiles or worktrees."""
from pathlib import Path
import gzip
import shutil
import sys
import subprocess

a=Path(sys.argv[1])
target=Path("notes/1e-2a/evidence")
assert (a/"verified.txt").read_text().splitlines()[-1]=="WHY_VERIFIED"
assert (a/"controls.txt").read_text().splitlines()[-1]=="CONTROLS_OK accepted=2 refused=7"
target.mkdir(exist_ok=False)


def copy(f, dest=None):
    out=dest or target/f.relative_to(a)
    out.parent.mkdir(parents=True,exist_ok=True)
    if out.suffix=='.gz' and f.suffix!='.gz':
        out.write_bytes(gzip.compress(f.read_bytes(),compresslevel=9,mtime=0))
    else:
        shutil.copyfile(f,out)


for root in [a/"logs",a/"pics"]:
    for f in root.glob("*.log" if root.name=="logs" else "*/*.png"):
        copy(f)
copy(a/"walkthrough.mp4")
for file in (a/"village/logs").glob("*.log*"):
    path=target/"village/logs"/file.name
    copy(file,path.with_suffix(".log.gz") if file.suffix==".log" and file.stat().st_size>1200000 else path)
for name in ["verified.txt","stats.json","activity.md","access.txt","initial.txt"]:
    copy(a/"village"/name)
for root in ["inherited","candidate"]:
    # Match the inherited checker's inputs, including D1 and restart traces.
    before=Path("notes/1e-1b/evidence/regression/candidate")
    for path in before.rglob("*"):
        if not path.is_file() or path.name=="check.txt": continue
        rel=path.relative_to(before)
        copy(a/root/rel,target/root/rel)
    for f in (a/root/"startup").glob("*.log"):
        copy(f)
    data=subprocess.check_output([sys.executable,"notes/1e-1/check.py",a/root])
    assert data.splitlines()[-1]==b"PORT_VERIFIED"
    (target/root/"check.txt").write_bytes(data)
for name in ['progress.txt','probes.sha256','controls.txt','verified.txt']:
    copy(a/name)
