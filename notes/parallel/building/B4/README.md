# Six logs, two requests

[Watch the 32-second comparison](shared-timber.mp4) · [Follow each log](materials.csv) · [Check each work step](labor.csv) · [Handoff](../HANDOFF.md) · [Reproduce the checks](reproduce.md)

The cottage needs all six logs. The shed needs three. Watch worker 201 in orange when the crew chooses a project. If the last log is still in hand, the crew can afford the shed first. It honors that claim when the sixth log arrives.

| All six available · 0–14 s | One log still carried · 14–32 s |
| --- | --- |
| ![A cottage with an open door, lit windows and an unused shed plot.](cottage.png) | ![A stockpile shed with three logs inside and an unbuilt cottage.](shed.png) |
| [Receipt 5](award.png) commits all six to plot 501. [Receipt 28](six.jsonl) opens the door for household 101. | [Receipt 5](shortage.png) commits three to plot 502. [Receipt 39](late.jsonl) fills the third slot. The household still needs shelter. |

Both examples start with the same B2 harvest. The only difference at selection is whether the last load has been unloaded. Both sites are accessible. The scripted crew acts without player orders. These are two independent runs.

## Watch it in Godot

At the B4 revision use Godot 4.7.2 with assertions, Mobile rendering and a fresh test home. Omit the final `-- --b4` for the original uninterrupted [B3 story](../B3/first-home.mp4).

```sh
home="$(mktemp -d)"
export XDG_DATA_HOME="$home/data" XDG_CONFIG_HOME="$home/config" XDG_CACHE_HOME="$home/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
godot --path game --rendering-method mobile res://prototypes/eod_build/worksite.tscn -- --b4
```

Press **1** or **2**, or select either comparison at the top. **3–5** open the interruption cases. **Space** pauses playback, **R** restarts that example and **I** opens the [timber ledger](ledger.png). These controls let you review the decisions. The crew chooses the work.

| Key and option | Last receipt | In building | In yard | Stored | Lost | Work | Service |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1 · [`--b4`](six.jsonl) | 28 | 6 | 0 | 0 | 0 | 4 | One shelter place |
| 2 · [`--b4-late`](late.jsonl) | 39 | 3 | 0 | 3 | 0 | 3 | Three storage slots |
| 3 · [`--b4-partial`](partial.jsonl) | 12 | 2 | 4 | 0 | 0 | 1 | None |
| 4 · [`--b4-cancel`](cancel.jsonl) | 43 | 3 | 0 | 2 | 1 | 5 | Three storage slots |
| 5 · [`--b4-repair`](repair.jsonl) | 42 | 3 | 0 | 2 | 1 | 4 | Three storage slots |

At each endpoint, the four material columns sum to six. No log remains carried or staged at the endpoint. In the [partial build](partial.png), the claim covers the same four logs still visible in the yard. The example stays paused for inspection. The automated test restores it and finishes the cottage.

## Follow the work

The [original deliveries](../B2/receipts.jsonl) are numbered 10, 26, 33 and 39. Each B4 run has its own receipt numbers. `facts.delivery_receipts` links back to B2. `state_deltas` shows both balances. Travel uses ticks, while a paid work step consumes one unit at the work position.

- **Cottage.** Worker 202 installs two logs each at receipts 11, 19 and 27. Receipt 28 costs one more unit of work and no timber. The household receives one place.
- **Shed.** At [receipt 11](staged.png) two logs wait beside the future posts. The builder installs them at 12, adds the canopy at 21 and opens the shed at 22. Two more trips put the three spare logs into storage at 31 and 39.
- **Cancellation.** [Receipt 12](salvage.png) pays for teardown. The crew loses cut joint 301-2 and recovers 301-1. Receipt 17 returns that piece to the yard and frees the footprint. Receipt 24 installs it in the [new shed](cancel.png).
- **Repair.** [Receipt 23](damage.png) records broken beam 301-3 and suspends the storage service. At 24 the crew reserves 302-1 for maintenance. [The repaired shed](repair.png) reopens at 33 with two spare logs left to store.

The five histories contain 164 committed events. [The independent audit](review.md) reconstructs custody, checks labor and compares the result with the [restart states](restart.json). The [focused checks](test-building.txt) also cover a full shed damaged after use, an occupied home without a spare beam and a separately staged [stone pad](https://github.com/mplepera-ai/EOD/blob/b040932f254cc71837b5727a2545d2b0f24652a3/game/prototypes/eod_build/stone-pad.json). The five visible examples use timber only.
