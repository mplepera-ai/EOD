# Check every timber boundary

The [balance changes](balances.csv) reconstruct the test supplies from [completed and cancelled work](stress.jsonl.gz) on the [tested revision](https://github.com/mplepera-ai/EOD/commit/19d94fece295d2b8470a777f132fb940a70c0191). A cut adds its yield once. A proposal can reveal a pre-existing separate cache only in Surplus or Combined. Pickup changes custody at the end of loading. Unloading moves cargo into staged stock only after service. Installation takes from staging. No stock is assigned to a claim or lost.

The check passed **57,632 boundaries**, ticks 0 through 1,800 inclusive in 32 household runs. Every timber load and stage also agreed with the 7,200 public Combined frames across four households. The CSV stores changes only. The last West Ridge row at 612 has six units installed at the home and three at the shrine. At 423 only the home’s work count changed, so the timber balance has no new row.

## Repeat in a scratch directory

From the repository root, copy the two compressed traces into a fresh folder. Run the following check there and compare the generated file to this folder’s CSV.

```bash
here="$PWD/notes/parallel/villagers/v5"
scratch=$(mktemp -d)
cp "$here"/{motion.csv.gz,stress.jsonl.gz} "$scratch/"
cd "$scratch"
python3 - <<'PY'
import gzip, json, csv
from collections import defaultdict
samples = defaultdict(lambda: defaultdict(list))
with gzip.open("motion.csv.gz", "rt") as f:
    for s in csv.DictReader(f):
        samples[int(s["ward"])][int(s["tick"])].append(s)
checks = 0
with open("balances.csv","w") as f:
    writer = csv.writer(f,lineterminator="\n")
    writer.writerow("case ward tick harvested spare loose cargo staged fitted".split())
    for line in gzip.open("stress.jsonl.gz"):
        r = json.loads(line)
        case, ward = r["case"], r["ward"]
        orders = {o["id"]:o for o in r["orders"]}
        trips = []
        for w in r["people"]:
            for e in w["events"]:
                if e["key"] != "haul":
                    continue
                o = orders[e["order"]]
                pickup = next(a[2] for a in e["legs"] if a[0]=="load")
                trips.append((pickup,o["end"],o["units"],w["id"],"roof" in o))
        cut = [o["end"] for o in orders.values() if o["key"]=="fell" and o.get("received")]
        previous = None
        for t in range(1801):
            harvested = 3*sum(c<=t for c in cut)
            spare = r["reserve"] if t>=65+346*ward else 0
            stock = [harvested,spare]
            loads = {}
            for a,b,n,wid,roof in trips:
                if a<=t:
                    stock[roof] -= n
                    if t<b:
                        assert wid not in loads and 0<n<=2
                        loads[wid] = n
            home = next(s for s in reversed(r["stages"]) if s[0]<=t)
            shrine = next((s for s in reversed(r["shrine"]) if s[0]<=t),[0]*5)
            staged = home[1]-home[2]+shrine[1]-shrine[2]
            installed = home[2]+shrine[2]
            assert min(stock)>=0 and staged>=0 and harvested + spare == sum(stock)+sum(loads.values())+staged+installed
            if case=="combined" and t<1800:
                frame = samples[ward][t]
                assert len({s["id"] for s in frame})==10
                assert {int(s["id"]):int(s["units"]) for s in frame if s["cargo"]=="timber"}==loads
                for s in frame:
                    assert list(map(int,[s[k] for k in list(s)[12:18]]))==home[1:4]+shrine[1:4]
            state = [harvested,spare,sum(stock),sum(loads.values()),staged,installed]
            if state!=previous:
                writer.writerow([case,ward,t]+state)
                previous=state
            checks+=1
print("BALANCES_OK",checks,"boundaries,",sum(len(frames) for frames in samples.values()),"combined frames")
PY
cmp balances.csv "$here/balances.csv"
```
