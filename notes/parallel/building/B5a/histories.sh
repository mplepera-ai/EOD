# Sourced from verify.sh after preparing the two game archives.
for pass in final1 final2; do
    game="$scratch/after/game"
    test_home "feedback-$pass"
    godot --headless --path "$game" -s res://prototypes/eod_build/test_temple_feedback.gd > "$scratch/feedback-$pass.txt" 2>&1
    grep -Fx 'B5a feedback payments=4 captions=10 checks=271 failures=0' "$scratch/feedback-$pass.txt"
    test_home "temple-$pass"
    godot --headless --path "$game" -s res://prototypes/eod_build/test_temple.gd > "$scratch/test-$pass.txt" 2>&1
    cmp "$ev/test-temple.txt" "$scratch/test-$pass.txt"
    tail -1 "$scratch/test-$pass.txt"
    dir="$scratch/$pass"
    mkdir "$dir"
    for mode in write read; do
        test_home "$pass-$mode"
        godot --headless --path "$game" -s res://prototypes/eod_build/temple_probe.gd -- "$mode" "$dir" > "$dir-$mode.txt" 2>&1
        tail -1 "$dir-$mode.txt"
    done
    cmp "$ev/read.txt" "$dir-read.txt"
    test "$(find "$dir" -name '*.bin' | wc -l)" = 241
    for file in "$ev"/*.jsonl; do
        if [[ ${file##*/} != home.jsonl ]]; then cmp "$file" "$dir/${file##*/}"; fi
    done
done
diff -rq "$scratch/final1" "$scratch/final2"
for suffix in -write -read; do cmp "$scratch/final1$suffix.txt" "$scratch/final2$suffix.txt"; done
cmp "$scratch/feedback-final1.txt" "$scratch/feedback-final2.txt"
python3 -B "$ev/audit.py" "$scratch/final1" > "$scratch/materials.csv" 2> "$scratch/audit.txt"
for name in materials.csv audit.txt; do cmp "$scratch/$name" "$ev/$name"; done
tail -1 "$scratch/audit.txt"
