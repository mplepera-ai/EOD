# Echoes of Divinity — Phase 1A.4.2a Pass A3 development report

This is a narrow Pass A development candidate. It is not an acceptance result. Phase 1A.4 remains open and Phase 1B remains locked.

## Source lineage

- Accepted ancestor: `85797512ffd7219bbfdb0e5f8c8567a102c3a542`
- Pass A2 parent: `a8b776a3b5dfa5971764fc7aca575f058a7a34e4`
- Pass A3 candidate: `81e442a4e2f9eec8bf6ae52d2f65625e6660d31b`

The candidate is a direct child of the requested Pass A2 parent.

## Complete maintenance mutation surface

`HumanMaintenance.step()` may mutate exactly:

- `needs`: hunger, energy and social drift at each cadence boundary; health need is synchronized from acute health urgency. Safety does not drift.
- `current_intent`: replaced only when a validated decision event is emitted.
- the named RNG stream state when an actual utility tie requires a draw;
- the staged ledger tail and its allocator/index metadata when threshold or decision events are emitted;
- the candidate clock tick as controlled by `WorldSession`.

Every other villager field is immutable during maintenance: `id`, `name_seed`, `birth_tick`, `body_profile`, `household_id`, `settlement_id`, `alive`, `health`, `traits`, `memory_ids`, and `beliefs`. Settlement, household, memory, spatial, identity, seed, world ID and entity-allocation material is also immutable.

## Implementation

- `WorldSession` now retains the authoritative world object as the immutable `before` image and builds the cadence candidate from a separate deep snapshot. Candidate mutation therefore cannot alias the authoritative world.
- A transaction-private villager accessor returns the candidate-owned mutable record directly, eliminating the remaining per-villager deep copy and replacement.
- Event-free cadence commits use a dedicated maintenance-delta validator. It proves an unchanged ledger, exact world invariants, exact immutable records, exact need drift for the number of crossed cadence boundaries, no threshold crossing without an event, and unchanged intents.
- Immutable containers use Godot's strict native Dictionary/Array equality. A targeted engine check confirmed nested `bool`/`int` substitutions compare unequal; adversarial tests exercise every forbidden villager field.
- Eventful cadence commits continue through the existing strict incremental validator and complete decision/event validation.
- Provider-owned cadence contexts are either valid by construction or validated before storage. Maintenance reads them without copying or repeating validation; explicit update callers retain validation.
- When `idle` is the only feasible action and the current intent is already `idle`, maintenance returns the same result without scoring. The original path has one feasible action and performs zero RNG draws. Separate tests prove complete DecisionTrace and RNG equivalence.

External `restore_candidate()`, save/load validation and general snapshot validation are unchanged.

## Matched 72-tick expanded timing

Both runs use the same Pass A2 expanded instrumentation and 72-tick smoke implementation.

| Result | Pass A2 parent | Pass A3 candidate | Reduction |
|---|---:|---:|---:|
| Cadence mean | 4.4445 ms | 2.8777 ms | 35.3% |
| First decision-heavy cadence | 10.3810 ms | 9.2550 ms | 10.8% |
| Later no-decision cadence mean | 3.2572 ms | 1.6022 ms | 50.8% |
| Non-cadence mean | 0.0496 ms | 0.0449 ms | 9.5% |

### No-decision substages

| Stage | Pass A2 parent | Pass A3 candidate | Reduction |
|---|---:|---:|---:|
| `TickValidation.valid()` / maintenance-delta validation | 1.1096 ms | 0.5594 ms | 49.6% |
| Whole validation/commit | 1.2314 ms | 0.5670 ms | 54.0% |
| Whole maintenance | 1.6312 ms | 0.6474 ms | 60.3% |
| Villager retrieval/copy | 0.2222 ms | 0.0438 ms | 80.3% |
| Context plus utility evaluation | 0.7344 ms | 0.1144 ms | 84.4% |
| Context-provider lookup | 0.1062 ms | 0.0326 ms | 69.3% |
| Context validation | 0.0890 ms | 0.0242 ms | 72.8% |
| Utility `choose()` | 0.5444 ms | 0.0000 ms | 100.0% |
| Need drift and threshold work | 0.2230 ms | 0.1964 ms | 11.9% |
| Candidate copy/restore | 0.2880 ms | 0.2820 ms | 2.1% |

The first decision-heavy cadence is included for information only. It continues through complete eventful validation and was 9.2550 ms in this desktop diagnostic run.

These measurements are diagnostic and noisy. They do not establish Phase 1A.4.2a acceptance or predict physical-device timing.

## Verification

- Pass A3 targeted/adversarial suite: 1,601 checks, 0 failures.
- Score equivalence matrix: 1,536 comparisons across every action, deterministic needs, traits, contexts, continuation states and tie-producing inputs.
- All 11 forbidden villager fields are mutated individually and rejected by the maintenance-delta validator.
- Non-drift need mutation, intent mutation without an event and spatial mutation are rejected.
- Candidate mutation is proven unable to alter the authoritative `before` world.
- Idle-only complete DecisionTrace and zero-RNG-draw equivalence pass.
- Existing event count/order/IDs, DecisionTrace material, RNG state and failure atomicity checks pass.
- Correction-focused deterministic foundation: 961 checks, 0 failures.
- Final 72-tick authoritative digest: `88c1a02fac67bd1348ce178a103188bba8efd3d99d900a850846b0c79bb45702`, unchanged from A2.

## Same-schema semantic captures

Accepted basis, A2 and A3 were captured with schema `phase1a42a-pass-a2-v1` and exact implementation SHA-256 `66e3d98dd08535b3bc98976ad60964ba9316e19a9844e965453f755daec8d463`.

All semantic payloads hash to:

`352ead08097231204bec67d42d92bb5091005b9072f30ed9cea4e2121d7fb149`

Complete capture file hashes differ because each file records its source commit:

- Accepted basis: `36886ac0ed997feab67c985012276db0c3b8509a90971556f8ebfe1853419d24`
- Pass A2: `6cab33b01cc77340e68ffa54a19ddaef4006f532769295029a8f7071a7db3581`
- Pass A3: `d7b9463baec579442a411d1b84fe42f41d8a6efb9664ec5b27aa3d307e6dbee4`

## Deferred work

No Pass B, full regression, clean export, Android export, physical certification, Phase 1A.4.2b, or Phase 1B work was performed.
