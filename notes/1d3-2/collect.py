"""Copy committed H2 primaries and backups between atomic replacements."""
from pathlib import Path
import re
import sys
import time

base = Path(sys.argv[1])
out = base / "samples"
out.mkdir(exist_ok=True)
routes = [f"{p}_{r}" for p in ("focus","drought") for r in ("rain20","silence")]
wanted = {f"{route}_{k}.json" for route in routes
          for k in (56,108,300,600,1080,1800,"after_1812")}
known = {}
while not all((out/name).exists() for name in wanted):
    for route in routes:
        for f in (base/route).glob("data/godot/app_userdata/*/profiles/test/*.json*"):
            if f.suffix not in (".json",".bak"):
                continue
            try:
                stamp = f.stat().st_mtime_ns
                if known.get(f)==stamp:
                    continue
                data = f.read_bytes()
            except FileNotFoundError:
                continue
            tick = re.search(rb'"sim_tick":\{"\$i":"(\d+)"',data)
            assert tick, f
            name = f.name.split('.')[0]+'_'+tick[1].decode()+'.json'
            if name in wanted and not (out/name).exists():
                temp = out/(name+'.part')
                temp.write_bytes(data)
                temp.replace(out/name)
            known[f] = stamp
    time.sleep(2)
print('COLLECT_OK',len(wanted))
