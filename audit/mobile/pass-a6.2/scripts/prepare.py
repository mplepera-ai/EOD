"""Create isolated candidate and reference projects outside the checkout."""
import io
import shutil
import subprocess
import sys
import tarfile
from hashlib import sha256
from pathlib import Path

HERE = Path(__file__).resolve().parent
root = Path(sys.argv[1]).resolve()
if root.is_relative_to(Path.cwd()):
    raise ValueError("Use a new sibling directory outside the checkout")
subprocess.run([sys.executable, "audit/mobile/prepare.py", root], check=True)
for version, commit in [("before","908614658d30673bdf3952927b938dc5efccd85a"),
                        ("A62","8939e9e0732c3de63bf8dbdd1e43d958168e9dc3")]:
    raw = subprocess.check_output(["git","archive",commit+":game"])
    with tarfile.open(fileobj=io.BytesIO(raw)) as archive:
        archive.extractall(root/version, filter="data")
    manifest = HERE.parent/"SOURCE_MANIFEST.sha256" if version == "A62" else HERE.parents[1]/"verified.sha256"
    for line in manifest.read_text().splitlines():
        expected, name = line.split("  ")
        if sha256((root/version/name).read_bytes()).hexdigest() != expected:
            raise ValueError((version, name))
    print(version, commit, sha256(manifest.read_bytes()).hexdigest(), "verified")
shutil.copytree(root/"A62",root/"A62-gameplay")
shutil.copyfile(root/"gameplay/project.godot",root/"A62-gameplay/project.godot")
