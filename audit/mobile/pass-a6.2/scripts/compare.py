"""Compare every sample and both generators, with only the version label excluded."""
import json
from pathlib import Path
import subprocess
import sys
root = Path(sys.argv[1])
versions = ["A5","A6","A61","fix","A62"]
for ticks in (156,600):
    reference = None
    for version in versions:
        data = json.loads((root / f"{version}-{ticks}.json").read_bytes())
        assert data.pop("capture_source") == version
        samples = data["semantic_payload"]["samples"]
        assert [s["tick"] for s in samples] == list(range(ticks+1))
        if reference is None:
            reference = data
        for tick, sample in enumerate(samples):
            other = reference["semantic_payload"]["samples"][tick]
            if sample != other:
                raise ValueError((version, tick, {k:(sample.get(k), other.get(k)) for k in sample.keys()|other.keys()
                                                 if sample.get(k) != other.get(k)}))
        assert data == reference
        print(version, ticks, data["implementation_sha256"], data["semantic_sha256"])
    if ticks == 156:
        assert reference["semantic_sha256"] == "18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304"
        early = samples
    else:
        for old, new in zip(early, samples):
            assert all(new[k] == v for k, v in old.items())
        archived = json.loads(subprocess.check_output(["git", "show",
            "c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3:test-results/25-phase1a4-2a-pass-a6-1/semantic/a61-192.json"]))
        assert samples[:193] == archived["semantic_payload"]["samples"]
        for tick in [0,12,144,156,192,240,276,288,600]:
            print(json.dumps(samples[tick], sort_keys=True))
print("ALL_SAMPLES_EQUAL")
