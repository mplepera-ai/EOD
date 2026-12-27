"""Build disposable comparison trees from immutable Git inputs. Run from repo root."""
import hashlib
import io
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile

MAIN = "c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3"
A6 = "f255459194de00e6c5dd6d790260f7b2878906ee"
A61 = "eab0d9f5008b768fe358dbdcc4d7e0b49c627ce9"
FIX = "66fc1a81145e6b408b7589105ec2d183652b152f"
expected = {
    "A5": "649a2787e955c82f5eb80c05cef9902800b0aa2a4155dae172531d28a036ea37",
    "A6": "447f120840359480e79b30a4c92784ec3b484d38fcb821ce5f9b21868ccb4e91",
    "A61": "12dfc6425e0380010f0f39d630233665ce46a37dd1a6511495e2635dfd91323a",
}


def git(*args):
    return subprocess.check_output(["git", *args])


def sha(data):
    return hashlib.sha256(data).hexdigest()


def prepare(root):
    root.mkdir(parents=True)
    patch = git("show", MAIN + ":notes/24-phase1a4-2a-pass-a6/pass-a6.patch")
    print("Records", MAIN, "A6 patch", sha(patch))
    for label, commit, path in [
        ("A5", A6, MAIN + ":notes/23-phase1a4-2a-pass-a5"),
        ("A6", A6, A6 + ":docs/pass-a6"),
        ("A61", A61, A61 + ":docs/pass-a6.1"),
    ]:
        tree = root / label
        with tarfile.open(fileobj=io.BytesIO(git("archive", commit + ":game"))) as archive:
            archive.extractall(tree, filter="data")
        if label == "A5":
            subprocess.run(["git", "apply", "-R", "-"], input=patch, cwd=tree, check=True)
        manifest = git("show", path + "/CANDIDATE_SOURCE_MANIFEST.sha256")
        lf = manifest.replace(b"\r\n", b"\n")
        crlf = lf.replace(b"\n", b"\r\n")
        print(label, "base", commit, "manifest as stored", sha(manifest), "LF", sha(lf), "CRLF", sha(crlf))
        assert expected[label] in [sha(lf), sha(crlf)]
        entries = lf.decode().splitlines()
        for line in entries:
            want, name = line.split("  ", 1)
            got = sha((tree / name).read_bytes())
            if got != want:
                raise ValueError((label, name, want, got))
        print(label, len(entries), "exact matches")
    shutil.copytree(root / "A61", root / "gameplay")
    project = root / "gameplay/project.godot"
    project.write_text(project.read_text().replace("performance/android_launcher", "app/gameplay/gameplay_shell")
                       .replace("Echoes of Divinity Renderer Benchmark", "Echoes of Divinity Phase 0A"))
    print("Gameplay", sha(project.read_bytes()))
    assert sha(project.read_bytes()) == "932325b5822bd0c4b81f90ac0d5cc594a12542182dcead605e0cf5f54629a8cd"
    with tarfile.open(fileobj=io.BytesIO(git("archive", FIX + ":game"))) as archive:
        archive.extractall(root / "fix", filter="data")
    manifest = Path(__file__).with_name("verified.sha256").read_bytes()
    for line in manifest.decode().splitlines():
        want, name = line.split("  ", 1)
        assert sha((root / "fix" / name).read_bytes()) == want, name
    print("fix", FIX, "LF", sha(manifest), len(manifest.splitlines()), "exact matches")
    shutil.copytree(root / "fix", root / "fix-gameplay")
    shutil.copyfile(project, root / "fix-gameplay/project.godot")
    for name in ["pass_a6_semantic_capture.gd", "pass_a61_semantic_capture.gd"]:
        src = root / "A61/performance" / name
        print(name, sha(src.read_bytes()))
        for label in ["A5", "A6"]:
            shutil.copyfile(src, root / label / "performance" / name)


if __name__ == "__main__":
    prepare(Path(sys.argv[1]).resolve())
