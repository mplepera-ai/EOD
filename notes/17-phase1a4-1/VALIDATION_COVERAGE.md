# Internal transition validation coverage

This table documents the restricted internal proof. It does not replace tests or authorize using incremental validation for external snapshots.

| Full-validation condition | Internal fixed-tick coverage |
|---|---|
| Exact world keys, data-only values and maximum depth | Exact keys against valid prior world; unchanged values compare equal by type and value. New intent walks start at full-snapshot depth 4 and new event walks at depth 3. Needs require an exact bounded-integer schema; core validation checks RNG. Prefix values are immutable and already valid. |
| World ID, seed, identity membership, allocator and RNG shape | Strict legacy core-world validation; immutable fields compared by type and value. RNG stream shape is revalidated. |
| Ordered/unique typed human IDs, settlement/household membership and age | All structure and immutable villager fields must match the valid prior world by type and value. Age arithmetic is checked at the new tick; advance prechecks also reject age/clock overflow. |
| Current needs, health consistency, intent owner, decision reference and target | Existing HumanSchema predicates validate bounded needs and intent relationships against actual current-intent events. Need-health consistency is rechecked. |
| Memory/observation/interpretation references and beliefs | Memory records, villager memory/belief fields and all their referenced prefix events cannot change during a fixed tick; their previous validation therefore remains valid. |
| Historical event schema, IDs, time order, identity/parent references and nesting | Committed records and index nodes are recursively immutable. Identity and typed membership remain unchanged; time only advances. No historical premise is invalidated. |
| New event schema, IDs, time, actor/target identities and parents | Existing event-shape validator plus exact full-depth data checks; explicit order/range/reference checks against earlier tail or immutable prefix; staged allocator/count checks. |
| Exact causal edges and edge ordering | The ledger stores immutable ordered parent lists and derives the same required edges. No independent mutable edge representation exists that can diverge. Golden material, query regression and staged-edge abort tests verify compatibility. |
| New utility DecisionTrace and previous intent | Existing decision/trace validators run on each new utility event; referenced previous decisions are looked up in the staged immutable index. |
| Historical utility trace/previous-intent validity | Trace data is immutable and villager membership is unchanged. Historical traces encode their original needs/traits/context; they do not use newly drifted live needs. |
| Controlled meaning pipeline completeness, stored memory and final belief state | No meaning events may be introduced by a fixed tick; meaning records, memories, beliefs, typed membership and subject identities remain unchanged. Existing meaning history therefore remains valid. |
| Spatial schema and human/object references | Spatial material and identity/typed membership are unchanged. Spatial validation has no dependency on new needs or current intents. |
| External save/load/import | Original full Validation.valid_snapshot path remains in place. Corrupt historical-decision restore is explicitly rejected and leaves live material unchanged. |

Clock-only transitions are a smaller proof: range and all ages are checked, then only the clock object is replaced. No events, counters, RNG, intents, needs, identities or spatial values change. The clock cannot decrease, so valid historical times remain valid.

Eighteen injected-failure modes exercise rejection and atomicity. Full validation is the oracle after successful test sequences and for malformed candidate relationships. The separate shared-reference mutation test expects six engine read-only rejections and checks unchanged live material afterward.
