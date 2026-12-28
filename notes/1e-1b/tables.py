"""Emit the compact review tables from the complete JSON counters."""
import json
import sys
from pathlib import Path

rows=json.loads(Path(sys.argv[1]).read_text())
names=["Parent quiet","Village quiet","Parent Rain","Village Rain","Two casts"]
entries=dict(zip(names,[rows[k] for k in ("parent-silence","village-silence","parent-rain","village-rain","village-repeat")]))


def runs(ts):
    pairs=[]
    for t in ts:
        if not pairs or t>pairs[-1][-1]+1:
            pairs.append([t])
        else:
            pairs[-1].append(t)
    return ", ".join(str(a[0]) if len(a)==1 else f"{a[0]}–{a[-1]}" for a in pairs) or "none"


print("""# Participation by time and household

[Method and findings](verification.md) · [Raw counts](evidence/stats.json) · [Access audit](evidence/access.txt)

Each percentage divides engaged person-seconds by 40 times the window length. Excluding rest keeps the same denominator. The opening uses 1–120 to match the owner probe. The second opening calculation shifts the window one sample earlier to include the initial decisions. “Longest” is uninterrupted idle in seconds clipped to the window. “All idle” counts seconds. “Later” counts observed blocked episodes whose actor engaged again by the end of that window. It excludes episodes already underway when the window begins. See access.txt for a second measure including those and requiring actual food or rest.
""")
for k,title in enumerate(["Opening","121–600","601–1,800","Whole run","Startup sensitivity"]):
    print(f"## {title}\n")
    print("| Run | Ticks | Engaged | Excl. rest | Mean engaged | Rest seconds | Idle seconds | Mean idle | Peak idle | Longest | Participants | All idle | Later / blocked |")
    print("|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for name,windows in entries.items():
        m=windows[k]
        print(f"| {name} | {m['start']}–{m['end']} | {m['percent']:.2f}% | {m['without_rest']:.2f}% | {m['average']:.2f} | {m['totals']['rest']} | {m['totals']['idle']} | {m['mean_idle']:.2f} | {m['peak_idle']} | {m['longest_idle']} | {m['participants']} | {m['all_idle']} | {m['later_active']} / {m['blocked_attempts']} |")
    print()

print("""## Opening person-seconds

| Run | Work | Travel | Social | Eating | Rest | Sacred | Waiting | Blocked | Idle | Unknown |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|""")
for name,windows in entries.items():
    print("|",name,"|"," | ".join(map(str,windows[0]["totals"].values())),"|")
print("\nZero engagement includes people who wait or are blocked. These seconds need not be all idle.\n")
for name,windows in entries.items():
    m=windows[0]
    idle=runs([t for a,b in m["idle_intervals"] for t in range(a,b+1)])
    print(f"- **{name}** · All idle at {idle}. Zero engagement at {runs(m['no_engagement'])}. Home throughout with no participation · {', '.join(map(str,m['home_unengaged'])) or 'none'}.")
print("""
## Completed activity by household

People completing the action, counted once per person per completed event. A pair gives two participants, including a report recipient. A group construction gives one per builder. Site IDs 4, 16, 28 and 40 correspond to household IDs 5, 17, 29 and 41. Reservations, pickup alone, unsuccessful work and proposals contribute zero.

| Run | Ticks | House | Ate | Rested | Set table | Met | Shared report | Watered | Tended | Built | Visited focus |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|""")
for k in [0,3]:
    for name,windows in entries.items():
        m=windows[k]
        for h,counts in enumerate(m["household_completions"]):
            cols="eat rest set_table socialize claim_shared water_crops tend_crops focus_built focus_visited".split()
            assert set(counts)<=set(cols)
            print(f"| {name} | {m['start']}–{m['end']} | {5+12*h} |"," | ".join(str(counts.get(c,0)) for c in cols),"|")
