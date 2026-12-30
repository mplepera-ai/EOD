# Reproduce B4

These commands use Bash from the repository root at the **B4 evidence commit** on `prototype/resources-construction`. Run the blocks in order. Use the official Godot `4.7.2.stable.official.ed1daf0bf` editor binary with assertions. The recorded environment was Debian 13 x86-64. All user directories and checkpoint files are disposable. Nothing uses a personal save slot.

## Source and input

The documentation branch stays separate. If the recorded objects are absent, fetch the Session 4 and documentation branches first. The B3 manifest includes its own handoff, so check it in the B3 archive.

```bash
set -euo pipefail
scratch="$(mktemp -d)"
test_home() {
    export XDG_DATA_HOME="$scratch/homes/$1/data"
    export XDG_CONFIG_HOME="$scratch/homes/$1/config"
    export XDG_CACHE_HOME="$scratch/homes/$1/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
}
base=7156d5c8ac0216bc169156a94a5b321b247c61db
docs=4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21
b3code=466ecf999197423dbd54e8a7111ee2ef491be6a9
before=42f10321bfab0f797fe86a74de6ec9eeebcd22f0
timber=f511f6a78e1aa09eceebcda57e685e866685598c
after=b040932f254cc71837b5727a2545d2b0f24652a3
notes=notes/parallel/building
proto=game/prototypes/eod_build
test_home version
godot --version
sha256sum "$(command -v godot)"
git branch --show-current
git status --short --branch
git rev-parse HEAD HEAD:game HEAD:"$proto"
git merge-base --is-ancestor "$base" "$b3code"
git merge-base --is-ancestor "$b3code" "$before"
git merge-base --is-ancestor "$before" "$timber"
git merge-base --is-ancestor "$timber" "$after"
test "$(git rev-parse HEAD^)" = "$after"
git diff --exit-code "$b3code" "$before" -- game
git diff --exit-code "$after" HEAD -- game
git diff --exit-code "$before" HEAD -- "$notes"/{B1,B2,B3}
git diff --exit-code "$base" HEAD -- . ':!game/prototypes/eod_build/' ':!notes/parallel/building/'
git diff --check "$base" HEAD
git show "$docs:notes/1b-gameplay-prompts/parallel/first-home.json" | cmp - "$proto/first-home.json"
sha256sum -c "$notes/B4/checksums.sha256"
for rev in before after; do
    mkdir "$scratch/$rev"
    git archive "${!rev}" game "$notes" notes/1e-1b/logic.gd notes/1e-2/{logic,offers}.gd |
        tar -xf - -C "$scratch/$rev"
done
(cd "$scratch/before" && sha256sum -c "$notes/B3/checksums.sha256")
mkdir "$scratch/timber"
git archive "$timber" game | tar -xf - -C "$scratch/timber"
test ! -f "$scratch/timber/$proto/stone-pad.json"
test_home timber-only
godot --headless --path "$scratch/timber/game" --script res://prototypes/eod_build/test_building.gd > "$scratch/timber.txt" 2>&1
cmp "$scratch/timber.txt" "$notes/B4/test-timber-only.txt"
```

## Verify the previous milestones

These checks repeat the original focused tests, two-process saves and comparisons against the preserved evidence on both game trees. The B2 and B3 sweeps come from the previous handoff. Each new directory starts empty. A writer will refuse to overwrite a packet.

```bash
for rev in before after; do
    project="$scratch/$rev/game"
    results="$scratch/check-$rev"
    mkdir "$results"
    for pass in 1 2; do
        out="$results/pass$pass"
        mkdir "$out"
        for name in timber supply cottage; do
            test_home "$rev-$pass-$name"
            godot --headless --path "$project" --script "res://prototypes/eod_build/test_$name.gd" > "$out/test-$name.txt" 2>&1
        done
        for name in supply cottage; do
            for mode in write read; do
                test_home "$rev-$pass-$name-$mode"
                godot --headless --path "$project" --script "res://prototypes/eod_build/${name}_probe.gd" -- "$mode" "$out" > "$out/$name-$mode.txt" 2>&1
            done
        done
        cmp "$out/continuous.jsonl" "$out/restarted.jsonl"
        for f in B1/test-timber.txt B2/{test-supply.txt,tasks.jsonl,receipts.jsonl,restart.json,continuous.jsonl,restarted.jsonl} B3/{test-cottage.txt,construction.jsonl,move-in.json}; do
            cmp "$out/${f#*/}" "$notes/$f"
        done
    done
    diff -r "$results/pass1" "$results/pass2"
    for chapter in B2 B3; do
        test_home "$rev-$chapter-sweep"
        awk '/^```gdscript$/{p=1;next} /^```$/{p=0} p' "$notes/$chapter/boundaries.md" > "$results/$chapter.gd"
        godot --headless --path "$project" --script "$results/$chapter.gd" > "$results/$chapter.txt" 2>&1
    done
    grep 'after pickup=84 all finished' "$results/B2.txt"
    grep SWEEP_OK "$results/B3.txt"
done
diff -r "$scratch/check-before" "$scratch/check-after"
```

## B4 transactions and restart

The probe writes a trusted same-engine packet at every boundary, including each starting state. A second process validates the supplier, fixture, ordered commands, ledger and state before resuming from the packet. It compares the fingerprint after every subsequent tick. The five named traces, full fingerprint lists and both transcripts are published. The disposable binary packets stay local.

```bash
project="$scratch/after/game"
for pass in 1 2; do
    out="$scratch/build-$pass"
    mkdir "$out"
    test_home "building-$pass"
    godot --headless --path "$project" --script res://prototypes/eod_build/test_building.gd > "$out/test-building.txt" 2>&1
    for mode in write read; do
        test_home "building-$pass-$mode"
        godot --headless --path "$project" --script res://prototypes/eod_build/building_probe.gd -- "$mode" "$out" > "$out/$mode.txt" 2>&1
    done
    for f in test-building.txt restart.json {six,late,partial,cancel,repair}.jsonl; do
        cmp "$out/$f" "$notes/B4/$f"
    done
    grep 'B4 checks=5654 failures=0' "$out/test-building.txt"
    grep 'MATCH restores=169 later ticks=3113' "$out/read.txt"
done
diff -r "$scratch/build-1" "$scratch/build-2"
```

Run the [independent audit](review.md) to reproduce `materials.csv` from the published receipts.

## Startup and compatibility

The standard launcher and Village Life must load their usual resources without touching the prototype. Preserve the full suite exit and compare raw failures before removing only microsecond fields. The known assertion and expected totals on these exact pins are in [the handoff](../HANDOFF.md). Run all eight village processes in each archive. A write/read pair for one tick shares a single fresh home.

```bash
for rev in before after; do
    root="$scratch/$rev"
    project="$root/game"
    out="$scratch/logs-$rev"
    mkdir "$out"
    for name in default village suite; do
        test_home "$rev-$name"
        case "$name" in
            default) args=(--verbose --fixed-fps 30 --quit-after 5) ;;
            village) args=(--verbose --fixed-fps 30 --quit-after 5 res://preview/village_life.tscn) ;;
            suite) args=(--script res://tests/run.gd) ;;
        esac
        status=0
        godot --headless --path "$project" "${args[@]}" > "$out/$name.txt" 2>&1 || status=$?
        echo "$name: exit=$status" | tee -a "$out/$name.txt"
        if [ "$name" != suite ]; then test "$status" = 0; fi
    done
    grep -E '^FAIL|^SUMMARY|^suite:' "$out/suite.txt"
    sed -E 's/([a-zA-Z0-9_]*us)=[0-9]+/\1=<time>/g' "$out/suite.txt" > "$out/normalized.txt"
    sha256sum "$out/normalized.txt"
    (
        for name in 1e-1b 1e-2; do
            test_home "$rev-$name"
            godot --headless --path "$project" -s "$root/notes/$name/logic.gd"
            echo "$name exit=0"
        done
        for tick in 12 24 96; do
            test_home "$rev-offers-$tick"
            for mode in write read; do
                godot --headless --path "$project" -s "$root/notes/1e-2/offers.gd" -- "$tick" "$mode"
                echo "$tick $mode exit=0"
            done
        done
    ) > "$out/logic.txt" 2>&1
    cmp "$out/logic.txt" "$notes/B4/village.txt"
done
for file in default village normalized; do
    cmp "$scratch/logs-before/$file.txt" "$scratch/logs-after/$file.txt"
done
scene=res://prototypes/eod_build/worksite.tscn
for option in b4 b4-late b4-partial b4-cancel b4-repair default b1 b2 no-timber five paused blocked zero-need occupied-cell reserved-cell service-route closed-door no-access; do
    args=(-- "--$option")
    case "$option" in
        b4*) frames=680 ;;
        b1) frames=440 ;;
        b2) frames=1400 ;;
        default) frames=2040; args=() ;;
        five|paused|blocked) frames=2040 ;;
        *) frames=120 ;;
    esac
    test_home "direct-$option"
    godot --headless --path "$scratch/after/game" --fixed-fps 20 --quit-after "$frames" "$scene" "${args[@]}"
done
```

## Render and inspect

Use an X11 display with Vulkan support. The recorded run used private Xvfb at 1600 × 1000, Mesa llvmpipe, Godot Mobile and FFmpeg 7.1.6. The stills are 1280 × 720. Movie Maker uses the project viewport at 1152 × 648. The two silent recordings are joined in order. There are no manual work commands, missing simulation steps or added overlays. Renderer and encoder differences can affect the image files.

```bash
test_home movie
out="$scratch/capture"
mkdir -p "$out"/{stills,six,late}
export LP_NUM_THREADS=2
render=(godot --path "$scratch/after/game" --display-driver x11 --rendering-method mobile --rendering-driver vulkan --audio-driver Dummy --resolution 1280x720)
awk '/^```gdscript$/{p=1;next} /^```$/{p=0} p' "$notes/B4/review.md" > "$out/inspect.gd"
"${render[@]}" --fixed-fps 20 --disable-vsync --script "$out/inspect.gd" -- "$out/stills" --b4
for sample in six late; do
    case "$sample" in
        six) frames=224; option=--b4 ;;
        late) frames=288; option=--b4-late ;;
    esac
    "${render[@]}" --fixed-fps 16 --time-scale 1.5 --disable-vsync --quit-after "$frames" \
      --write-movie "$out/$sample/frame.png" "$scene" -- "$option"
    test "$(find "$out/$sample" -name 'frame*.png' | wc -l)" = "$frames"
done
ffmpeg -v error -framerate 16 -i "$out/six/frame%08d.png" -framerate 16 -i "$out/late/frame%08d.png" \
  -filter_complex '[0:v][1:v]concat=n=2:v=1:a=0[film]' -map '[film]' -frames:v 512 -c:v libx264 \
  -crf 18 -preset slow -pix_fmt yuv420p -movflags +faststart -an "$out/shared-timber.mp4"
ffprobe -v error -count_frames -show_entries stream=codec_name,width,height,pix_fmt,r_frame_rate,nb_read_frames,nb_frames,duration -of json "$out/shared-timber.mp4"
ffmpeg -v error -xerror -i "$out/shared-timber.mp4" -f null -
```
