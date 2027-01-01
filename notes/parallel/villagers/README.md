# Session 3 · Villager intelligence

**[V5 · Village trials](v5/README.md)** is ready for review. Press **S** in the direct scene. Watch Alder and Juniper leave their visit when a row wilts, Fern take two logs around a closure, and Gale finish the frame when Elio switches to water. Try **Shortage** for a missing tree and **Combined** for a temporary hold.

[Watch 37 seconds](v5/trials.mp4) · [All 24 crop calls](v5/crops.csv) · [Individual results](v5/people.csv) · [Replay and review](HANDOFF.md) · [V4 handoff](https://github.com/mplepera-ai/EOD/blob/cf31e93574df7321c06ffa6b7903e46204deb0c3/notes/parallel/villagers/HANDOFF.md)

**[V4 · Village days](v4/README.md)** Press **D** in the direct scene to follow any of 40 villagers through the household rota. Select **West Ridge** on Quiet and watch Briar prepare a place for Alder before they meet. Press **V** to find the selected person’s next visit.

[Watch 32 seconds](v4/days.mp4) · [All 40 schedules](v4/quiet.svg) · [Individual results](v4/people.csv) · [V3 handoff](https://github.com/mplepera-ai/EOD/blob/8181ccd179838ace8eb3191a9859ccf4a791ca7e/notes/parallel/villagers/HANDOFF.md)

**[V3 · First home crew](v3/README.md)** uses fixed replies. Press **K** to follow the forester and carrier. Compare a meal break with a handoff, or [watch them reach the last log](v3/crew.mp4). Press **C → Meals and rests** to see which essential activity stays scheduled when a visit scores higher.

[Latest handoff](HANDOFF.md) · [Worker timeline](v3/workers.csv) · [V2 choices](v2/README.md) · [V2 handoff](https://github.com/mplepera-ai/EOD/blob/78acea6970698661c3a3b020ad3d356456bd2454/notes/parallel/villagers/HANDOFF.md) · [V1 handoff](https://github.com/mplepera-ai/EOD/blob/7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e/notes/parallel/villagers/HANDOFF.md)

## Village walks · V1

**Review the first minute** · [Rain comparison](v1/rain.mp4) · [Quiet frames](v1/quiet-strip.jpg) · [Rain frames](v1/rain-strip.jpg)

Watch the northwest path as the clock reaches 58 seconds. In the original view on the left, Iris crosses 20.9 metres in one second. On the right, she has barely started the outbound journey. Follow Alder from the start on Quiet for a shorter comparison. Watch when he actually reaches the end of the table.

## Play the comparison

Use the official Godot 4.7.2 editor. Open `game/project.godot`, select [people_demo.tscn](../../../game/prototypes/eod_agents/people_demo.tscn) and press **F6**. The default launcher remains the benchmark. Alternatively, run this from the repository root.

```sh
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_agents/people_demo.tscn
```

- Click a person or use the arrow keys. **Follow** or **F** frames that person. **Esc** returns to the overview.
- **Walking ⇄ Original** or **Tab** switches the same moment between the two views. The displayed mode is the current one. The readout gives the distance moved during the displayed one-second interval.
- **Space** pauses or plays. **1× / 4×** changes playback. The route button restarts on Quiet or Rain at West Ridge at second 20. **R** restarts the current route. The sample ends at 120 seconds.
- **Lease expired** marks a projected trip that has reached the old time limit. No new benefits, claims, construction, saves or stock are awarded. Water pails illustrate a projected load. The original simulation still drives field conditions.

## What changed

Every original departure was in the first three seconds of a 12-second window. The walking version uses all twelve seconds. All 40 people moved on both routes. Fewer trips fit because a person still away cannot start a new routine, and a visit requires both people. Field requests can recall someone immediately. The return to the known path consumes real travel time.

![Distributions of departure times and moving speeds](v1/movement.svg)

| First 120 simulation seconds | Quiet original | Quiet walk | Rain original | Rain walk |
|---|---:|---:|---:|---:|
| Trips that departed | 276 | 117 | 278 | 121 |
| Departures in busiest second | 16 | 5 | 15 | 5 |
| Departures in first three seconds of each window | 276 | 28 | 278 | 31 |
| Median moving speed, m/s | 3.00 | 1.26 | 3.00 | 1.25 |
| 95th percentile, m/s | 9.40 | 1.552 | 9.40 | 1.552 |
| Maximum, m/s | 15.50 | 1.59 | 20.90 | 1.59 |
| Pair-seconds under one metre | 66 | 81 | 64 | 66 |
| Pair-seconds at identical coordinates | 15 | 0 | 12 | 0 |

Close passes increased even as identical positions disappeared at tick boundaries. Walking takes longer along the same narrow routes. This test does not resolve people passing each other between samples. A local wait protects a destination while someone is standing there. It does not reserve a seat. Six trips waited for 2–9 ticks across both complete sets of journeys. No original travel reservation was marked blocked. There was one actual cancellation on Rain. These counts exclude household service denials before a trip exists.

The quiet peak is Quinn on the way to the pond at 38–39 seconds. The Rain peak is Iris returning from the clearing at 58–59 seconds. Both are measured from consecutive committed positions. Compare [per-second counts](v1/ticks.csv), [histograms](v1/histograms.csv), [summary](v1/summary.csv) and [per-trip timings](v1/trips.csv).

## Selected journeys

Distances follow the path, including turns. Times below are departure to first physical arrival. A change of task may stop a trip before it gets there.

| Person and source decision | Original | Projection |
|---|---|---|
| Fern, quiet 51, visit | 2.95 m in 2 s | 2.95 m in 3 s, leaves at 4 |
| Alder, quiet 46, set a place | 28.76 m in 4 s | 30.51 m in 23 s via the aisle, home at 49 |
| Juniper, quiet 211, fetch water | 41.50 m in 9 s | 41.50 m in 45 s, pond at 47, then 17.00 m laden, plot at 69 |
| Quinn, quiet 334, fetch water | 90.50 m in 9 s | 93.46 m in 104 s including the approach from a visit, 39.00 m laden |
| Iris, Rain 250, tend | Trip cancelled at 26, no eligible beds | Reaches the destination at 26, turns back on the cancellation, home at 28 |
| Iris, Rain 455, clearing | 41.24 m in 6 s | Recalled by decision 599 at 72 after 22.65 m, no clearing arrival |

## Reservation implications for Session 4

A job currently fits a single maintenance interval. The day-to-day routine requires a live intent through the effect and a return within the window. Field work has fixed pickup and labor ages. The clearing also has fixed group times. Replacing a walk animation cannot make those deadlines feasible.

| Outcome over all journeys issued before tick 120 | Quiet | Rain |
|---|---:|---:|
| Still away when offered another routine | 135 | 132 |
| Partner unavailable | 24 | 25 |
| Actual projected departures | 117 | 121 |
| Arrived before expiry | 43 | 40 |
| Arrived exactly at expiry | 5 | 9 |
| Arrived after expiry | 69 | 71 |
| Recalled before arrival | 0 | 1 |
| Returned home after expiry | 110 | 113 |

The probe follows outstanding trips without new dispatches through ticks 156 and 170. It counts physical arrivals even if later interrupted. Equality at expiry leaves no service margin. [Every late and boundary case](v1/expiry.csv) remains visible. Even excluding the initial stagger, 45 quiet and 48 Rain trips spent more than 12 seconds between departure and arrival.

**Proposal for B** — quote travel to the source separately from pickup, transport, service and return. Keep a cancellable right to collect until the estimated arrival plus a bounded grace period. Revalidate at pickup and at the destination. Release an unused claim on recall, route loss or expiry. After pickup, reconcile cargo with a receipt or explicit return. Require a new response before extending expired rights. In the two routes, all four projected water trips arrive late and even the first pickup is beyond the original end. No allocator or lease policy changed here.

## Evidence for graphics and replay

[Quiet motion](v1/quiet.csv.gz) · [Rain motion](v1/rain.csv.gz) · [Quiet decisions](v1/quiet.json.gz) · [Rain decisions](v1/rain.json.gz) · [Replay proofs](v1/probe.txt)

- The source is the pinned Village Life profile, seed 910003, with the original daily, field and sacred reservations. `original` reads the detached presences. `walking` follows the corresponding production bends, except for the documented approach to the table, and can return via a previous path on recall. The projection has no access to the allocator or ledger writer.
- Join by route, decision and actor. Each CSV row covers the interval ending at `tick`. Tick zero is the starting position. `path_cm_xz` is an ordered list of integer X Z pairs separated by a vertical bar. The last pair is the committed endpoint. Interpolate by cumulative arc length across **all** segments. `loaded` is the state during the interval. `end` is the source deadline. The original phase comes from the preceding snapshot to retain the final return segment at rollover.
- A departure is the start of the first nonzero interval of a reservation. Each moving observation is the sum of Euclidean segment lengths divided by one simulation second. Partial final steps and turns count. Percentiles use nearest rank. Proximity counts unordered pairs at integer ticks 1–120. Trip records also cover the tail. A missing tick is −1. A trip result describes motion or interruption only.
- Pace is a stable 100–160 cm/s tuning proposal from the name seed. Water uses three quarters rounded down. Each turn consumes the ceiling of its centimetre length. Partial steps use integer truncation. Presentation alone uses fractional seconds. Nonurgent phases vary with ID and window, with a shared phase for visit partners. No random draws are used.
- The original table approach entered a 25 cm clearance envelope around the actual slab on 30 segments per route. The new cloth stop is 20 cm farther from the table centre and approached along the aisle. The swept-segment checks found zero projected table, fence, cottage, pond, mill or stone intersections. A legal Move of stone 66 to (−1300, 0) left the water route clear. The game refuses placement across the ford. A separate synthetic closure holds a moving walker for three ticks and resumes when reopened. Permanent closures wait with an explicit reason. No general pathfinder is implied.

## Reproduce

From the root with Godot 4.7.2 on PATH, Bash, Python 3.11+ and GNU coreutils, use fresh disposable directories outside the checkout.

```sh
work=$(mktemp -d)
here="$PWD/notes/parallel/villagers"
bash "$here/run.sh" "$work/checks"
diff "$here/v1/summary.csv" "$work/checks/v1/summary.csv"
(cd "$here/v1" && sha256sum -c SHA256SUMS)
```

The wrapper checks F5 and Village Life startup, exercises the controls and invokes `res://prototypes/eod_agents/probe.gd` with an absolute output directory after `--`. It checks the log as well as the exit code. The independent Python pass compares all 9,680 inherited position samples with the pinned 1E.1b logs, checks swept geometry and derives the tables. No speed assertion depends on wall time.

For the frame strips use a Vulkan display, the same editor and ImageMagick. The script captures 22 paired instants per route. The retained strips show eleven pairs each. The video uses FFmpeg and 720 pairs.

```bash
mkdir "$work/frames" "$work/movie" "$work/home"
export HOME="$work/home" XDG_DATA_HOME="$work/home/data" XDG_CONFIG_HOME="$work/home/config"
capture=(godot --path game --rendering-method mobile --audio-driver Dummy --resolution 1024x576 -s "$here/capture.gd" --)
for route in quiet rain; do
  "${capture[@]}" "$work/frames" "$route"
  files=()
  for t in 0000 0001 0005 0012 0020 0023 0036 0039 0058 0059 0060; do
    files+=("$work/frames/$route-original-$t.jpg" "$work/frames/$route-walking-$t.jpg")
  done
  magick montage "${files[@]}" -tile 2x -geometry 640x360+2+2 -background '#132b2b' -quality 86 "$work/$route-strip.jpg"
done
"${capture[@]}" "$work/movie" rain 12
ffmpeg -framerate 12 -i "$work/movie/rain-original-%04d.jpg" -framerate 12 -i "$work/movie/rain-walking-%04d.jpg" \
  -filter_complex '[0:v][1:v]hstack=inputs=2,scale=1600:450:flags=lanczos,format=yuv420p[v]' \
  -map '[v]' -c:v libx264 -preset medium -crf 23 -movflags +faststart "$work/rain.mp4"
```
