# B4a · Two worker stalls

[Handoff](../HANDOFF.md) · [Tested code](https://github.com/mplepera-ai/EOD/commit/b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66) · [Pins](pins.txt) · [Checksums](checksums.sha256) · [Full reproduction](reproduce.md)

Both failures required a command between the scripted steps. The original [five examples](../B4/README.md) still produce the same histories. The corrections change which order the worker requests after a change of plan. No transaction guard changed.

| Experiment | Before | After reservation fix | After both fixes |
| --- | --- | --- | --- |
| [B-CANCEL-01](B-CANCEL-01.md) · Withdraw a site | [8/16 complete](before-withdrawal.txt) | [16/16 complete](first-withdrawal.txt) | [16/16 complete](after-withdrawal.txt) |
| [All cancellation boundaries](B-CANCEL-01.md#all-five-histories) | [10/68 stall](before-withdrawal.txt) | [68/68 stop](first-withdrawal.txt) | [58 finish, 10 pause](after-withdrawal.txt) |
| [B-SCRIPT-01](B-SCRIPT-01.md) · Move instead of cancelling | [Stuck at 17](before-script.txt) | [Stuck at 17](first-script.txt) | [Deliver at 18, open at 28](after-script.txt) |

The first different orders are visible in [B4](diverge-before.txt) and [B4a](diverge-after.txt). The [regression log](regression.txt) records the original suites and restart comparisons. [Startup](startup.txt) passed. The [B4](b4-suite.txt) and [B4a](b4a-suite.txt) benchmarks have the same single P1A3 failure.

## Run the two new tests together

From the B4a handoff checkout with Godot `4.7.2.stable.official.ed1daf0bf` and assertions enabled, expect [26,981 checks, zero failures](combined.txt) and exit 0. To run one group, append `-- withdrawal` or `-- script` to the last command.

```bash
set -eu
sha256sum -c notes/parallel/building/B4a/checksums.sha256
home="$(mktemp -d)"
export XDG_DATA_HOME="$home/data" XDG_CONFIG_HOME="$home/config" XDG_CACHE_HOME="$home/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
godot --headless --path game --script res://prototypes/eod_build/test_withdrawal.gd
```
