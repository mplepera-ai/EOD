# A loose log for cottage 501

**Proposed exchange for Session 4.** This page describes a possible contract. Only the detached M1 fixture runs it. No change has been made to B, the production spell union, the allocator, the ledger or a save format.

## What B would need to decide

The reviewed reference is [B4 handoff f4ff935](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/notes/parallel/building/HANDOFF.md), which identifies tested code `b040932f254cc71837b5727a2545d2b0f24652a3`. I inspected that branch as source only. It supplies no accepted divine transfer operation.

| Source under `game/prototypes/eod_build/` | Requested behavior |
| --- | --- |
| [timber_run.gd](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/game/prototypes/eod_build/timber_run.gd) | Resolve an existing harvested piece by ID. Exclude claimed, carried, installed, missing and already delivered pieces. A standing tree has no loose logs. |
| [supply_run.gd](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/game/prototypes/eod_build/supply_run.gd) | Check the live revision, active claim or permit, actual location, expiry, access and receiving capacity again at commit. Invalidate competing offers on success. Never fabricate a worker arrival. |
| [building_land.gd](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/game/prototypes/eod_build/building_land.gd) | Supply a versioned receiving point or a refusal. The M1 test rack at (500,400) uses the rack coordinate as a visual reference. The metre grid, receiving policy and cottage exclusions are local. Do not assume the rack is an authorized unloading point. |
| [building_supply.gd](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/game/prototypes/eod_build/building_supply.gd) and [building_run.gd](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/game/prototypes/eod_build/building_run.gd) | Preserve the piece in a delivery origin, then reference the accepted delivery receipt once from later installation. B owns work and stage changes. An isolated log does not reach frame or fund the whole cottage. |

Keep [B-CANCEL-01](https://github.com/mplepera-ai/EOD/blob/ec23a95f0b17be8db65d78839eb54bf12495a81b/notes/1b-gameplay-prompts/parallel/review-G5-V5-B4-R5.md) open in its own lane. A withdrawn or inaccessible site must refuse a deposit even if an old offer still exists. Check the active project, receiver and revision at the commit boundary.

## Example transaction

The following is the direct, first-try assisted run in [lab.txt](lab.txt), in cm x/z and whole ticks. IDs only have meaning inside this run. Arrays below encode the fixture's Vector2i fields for readability. The parent carrier drop has history ID 1. The drag movie visits several cells, so its final accepted command has a later ID.

```json
{
  "request": {
    "ok": true, "command_id": 1, "piece": "300-1", "source": [800, 200],
    "destination": [500, 400], "site": 501, "revision": 0, "tick": 0,
    "range_cm": 1400, "cost": 1
  },
  "receipt": {
    "id": 2, "parent": 1, "command_id": 1, "piece": "300-1", "tick": 0,
    "site": 501, "source": [800, 200], "destination": [500, 400],
    "before": "loose", "after": "site", "revision": 1
  },
  "charge": {
    "command_id": 1, "receipt": 2, "tick": 0, "before": 5, "amount": 1,
    "after": 4, "ready": 2
  },
  "effect": {
    "command_id": 1, "receipt": 2, "tick": 0, "piece": "300-1",
    "from": [800, 200], "to": [500, 400], "stage": "site", "duration_ms": 650,
    "possible_observers": [201, 202], "radius_cm": 2200, "intensity_bps": 9100
  }
}
```

1. M may ask for a quote against a published frame. An aim has no material rights. Changing the target replaces the pending request. A missing owner blocks any transfer. A missing receiving point offers a separate dry cell, which requires its own quote and confirmation. Site ID zero keeps loose custody.
2. F would stage B's transfer and the reserve owner's charge together on a detached candidate. Recheck IDs, typed request fields, revision, source, reach, price, cooldown, funds, receiving status and occupancy. Publish the transfer, charge and effect as one accepted chain or discard all three. An uncertain reply must be resolved by command identity before retrying. No speculative deduction.
3. Within a run an exact successful retry returns the original receipt with `replay=true`. A reused ID with changed fields fails. A worker pickup first means no divine debit and no new material event. A receipt after a restart would require a separately approved durable identity policy. This fixture replays inputs from scratch.
4. G can read the confirmed endpoints, stage and 650 ms presentation duration. The radius is for sight and intensity is the existing displacement salience. Neither changes travel, work or price. V should evaluate the public movement at both endpoints and the event tick. Only visible displacement is eligible for perception. Command, spending and private state stay outside that input. No memory, interpretation, devotion, task or worship income is created here.
5. Once B accepts delivery, installation remains a later B operation. Trace the exact piece from its origin through the delivery ID to a single work receipt. Check that duplicate install or an interrupted transfer cannot consume or credit it twice. Leave the quiet carrier route independently viable.

## Code reused and boundary still open

The fixture reads the existing [Move price, opening reserve and delay](../../../../game/simulation/environment/dry_spell.gd), [range and squared distance](../../../../game/simulation/environment/power_targets.gd), [strict equality](../../../../game/persistence/snapshots/meaning_validation.gd) and [local sight](../../../../game/simulation/humans/local_sight.gd). The production Move quote requires a movable stone. Passing a wood ID into that route would misrepresent the world. [test_stone.gd](../../../../game/prototypes/eod_miracles/test_stone.gd) exercises the existing [WorldSession cast](../../../../game/app/bootstrap/world_session.gd), actual ledger, witness projection, validated restore and rejection of a forged cost. The production [spell validator](../../../../game/persistence/snapshots/spell_validation.gd) reconstructs typed commands and compares physical records. The fixture never enters this validator or changes what it accepts.
