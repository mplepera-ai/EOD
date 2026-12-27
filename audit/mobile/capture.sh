#!/usr/bin/env bash
set -eu
root=$(realpath "$1")
for version in A5 A6 A61 fix; do
  (
    export XDG_DATA_HOME="$root/data-$version"
    script() {
      godot --headless --path "$root/$version" --script "res://performance/$1.gd" -- "$root/$version-$2.json" "$version" "${@:3}"
    }
    script pass_a6_semantic_capture 156
    script pass_a61_semantic_capture 288 288
  ) > "$root/$version-capture.txt" 2>&1 &
done
wait
python3 - "$root" <<'PY'
from pathlib import Path
import sys, json, subprocess
root = Path(sys.argv[1])
for length in [156, 288]:
    def read(version):
        result = json.loads((root/f"{version}-{length}.json").read_text())
        del result["capture_source"]
        return result
    data = read("A61")
    assert data == read("A6") == read("A5") == read("fix")
    samples = data["semantic_payload"]["samples"]
    assert len(samples) == length + 1
    print(length, "A5 = A6 = A61 = fix", data["implementation_sha256"], data["semantic_sha256"])
    if length == 156:
        assert data["semantic_sha256"] == "18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304"
    else:
        archive = json.loads(subprocess.check_output(["git", "show",
            "c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3:test-results/25-phase1a4-2a-pass-a6-1/semantic/a61-192.json"]))
        assert data["implementation_sha256"] == archive["implementation_sha256"]
        assert samples[:193] == archive["semantic_payload"]["samples"]
        print("First 193 samples match archived capture", archive["semantic_sha256"])
        for t in [0, 12, 144, 156, 192, 276, 288]:
            print(json.dumps(samples[t], sort_keys=True))
for version in ["A5", "A6", "A61", "fix"]:
    log = (root/f"{version}-capture.txt").read_text()
    assert "ERROR" not in log and "WARNING" not in log
PY
