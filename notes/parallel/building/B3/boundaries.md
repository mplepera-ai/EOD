# Restarting at each construction step

This check saves every committed state from the moment supply closes. It includes the crew’s approach, every installment, the interruption and resumption ticks, and the terminal state. A fresh instance restores each packet, repeats every remaining decision and checks the complete fingerprint at **every** later tick. At the end it compares the full receipt history and view against the uninterrupted run.

The paused and blocked cases resume by script. With the supply capped at five or zero, waiting must remain stable even after a reload. This supplements the [separate Godot processes](reload.txt) used to check both sides of move-in.

## Reproduce from the repository root

Use the [tested engine](../HANDOFF.md) with assertions. The final line must be `SWEEP_OK`. Both runs exited 0, with 36 restored checkpoints and 152 later ticks matched per run. The transcripts matched byte for byte.

```sh
set -eu
tmp="$(mktemp -d)"
guide=notes/parallel/building/B3/boundaries.md
awk '/^```gdscript$/{copy=1;next} /^```$/{copy=0} copy' "$guide" > "$tmp/sweep.gd"
for i in 1 2; do
    export XDG_DATA_HOME="$tmp/$i/data" XDG_CONFIG_HOME="$tmp/$i/config" XDG_CACHE_HOME="$tmp/$i/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
    godot --headless --path game -s "$tmp/sweep.gd" > "$tmp/sweep-$i.txt" 2>&1
    grep -q '^SWEEP_OK$' "$tmp/sweep-$i.txt"
done
cmp "$tmp/sweep-1.txt" "$tmp/sweep-2.txt"
```

## Recorded output

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

normal restores=9 later ticks matched=36 final=occupied shelter=1
paused restores=11 later ticks matched=55 final=occupied shelter=1
blocked restores=11 later ticks matched=55 final=occupied shelter=1
five restores=4 later ticks matched=6 final=walls shelter=0
no_timber restores=1 later ticks matched=0 final=footprint shelter=0
SWEEP_OK
```

## Executed check

```gdscript
extends SceneTree
const Home = preload("res://prototypes/eod_build/cottage_run.gd")

func _advance(run: Home) -> bool:
    var state := run.view()
    var cmd := Home.Crew.order(state)
    if cmd.is_empty():
        if state.home.reason not in ["labor_paused", "entrance_blocked"] or state.home.labor == 0:
            return false
        var resumed := run.resume()
        assert(resumed.ok and run.view().home.labor == state.home.labor)
    else:
        var result := run.step(cmd)
        assert(result.ok and not result.replay)
    return true

func _initialize() -> void:
    assert(OS.is_debug_build())
    for profile: String in ["normal", "paused", "blocked", "five", "no_timber"]:
        seed(104)
        var control := Home.new(profile)
        while control.view().home.supplying:
            var advanced := _advance(control)
            assert(advanced and control.view().home.tick <= 133)
        var packets := []
        var hashes := []
        while true:
            packets.append(control.snapshot())
            hashes.append(control.fingerprint())
            assert(hashes.size() <= 12)
            if not _advance(control): break
        var count := 0
        for i: int in hashes.size():
            var fork := Home.new()
            var loaded := fork.restore(packets[i], hashes[i])
            assert(loaded and fork.fingerprint() == hashes[i])
            for j: int in range(i + 1, hashes.size()):
                var moved := _advance(fork)
                assert(moved and fork.fingerprint() == hashes[j])
                count += 1
            var extra := _advance(fork)
            assert(not extra and fork.history() == control.history() and fork.view() == control.view())
            assert(fork.view().home.shelter == (0 if profile in ["no_timber", "five"] else 1))
        print(profile, " restores=", hashes.size(), " later ticks matched=", count,
            " final=", control.view().home.stage, " shelter=", control.view().home.shelter)
    print("SWEEP_OK")
    quit()
```
