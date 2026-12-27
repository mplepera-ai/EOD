# Phase 1A.1 implementation report

Document 76 only. The candidate descends directly from Code Baseline 0.2 `5084386c9e1e5c02bc7295e2c8778926c26b8e78` on `feature/phase1a1-spatial-schema`. Accepted annotated tags were imported from the supplied frozen bundle, preserving their exact objects. Phase 1 Design Baseline 0.1 governs this headless checkpoint; no later checkpoint is implemented or authorized by this delivery.

## Authoritative schema and APIs

Schema 3 adds exactly one world field, `spatial`, with `{island, sites, presences, objects}`. A new or migrated generic world starts with `island: null` and three empty arrays. Absence of an island requires all arrays to be empty. Villagers may remain unlocated; migration never invents their positions or creates scenario content.

`domain/spatial/spatial_schema.gd` defines the IslandSpatialState, SiteRecord, SpatialPresence and WorldObjectRecord exact-field contracts from Document 63. Records use dictionaries, consistent with existing authoritative human stores. `spatial_store.gd` owns detached state and returns deep copies. WorldState persists and restores that store. Sites, islands and objects use distinct global EntityIds; presences reference existing villagers or objects and never allocate a second identity. Spatial IDs cannot alias human records or each other. Arrays must be strictly sorted by site/entity ID with no duplicates or dangling references.

Implementation choices within the design contract:

- `origin` is `center_xz`. X/Z bounds are closed and centered; width/depth are positive even integers. Dimensions must be exact multiples of positive cell size. No cell records or environment behavior are created.
- Dimensions and cell size are capped at 1,000,000 cm. This conservative finite implementation bound keeps worst-case squared distance at 2,000,000,000,000, safely within int64. The test island is 16,000 by 16,000 cm with 100 cm cell size. These are explicit test inputs, not production scenario defaults.
- Site circles must fit completely inside island bounds. Radius may be zero. Presence `site_id` zero means no membership; nonzero membership must resolve and contain the position.
- Type/state/tag strings are nonempty lowercase ASCII keys (letters, digits, underscore), at most 64 characters. Tags are unique and sorted. No gameplay taxonomy or behavior is inferred from these keys.
- World objects always have exactly one matching presence; coordinates and state must agree. `movable` is strictly bool and is metadata only. All IDs and numeric spatial fields use strict integer validation before comparisons/arithmetic; bools, floats and coercible strings are rejected.

WorldSession exposes one-time `register_island`, `register_site`, `register_world_object` and `register_spatial_presence` commands. Registrations build detached candidates and use the existing full-validation commit boundary. Failed registration consumes no IDs or state. New objects receive a matching presence with no site membership. Existing records cannot be moved through these registration APIs; this checkpoint adds no movement execution. `read_spatial` provides detached records.

`simulation/spatial/spatial_queries.gd` supplies exact squared distance, inclusive radius, explicit site membership and containing-site queries. Session wrappers validate public query arguments through strict checks. Results are stable ID order. Queries consume no RNG, clock time or identity allocation; no physics, nodes or presentation APIs are used.

## Persistence and compatibility

The original baseline `validation.gd` is retained byte-for-byte as `schema2_snapshot.gd`; `schema2_envelope.gd` validates that historical envelope and its integrity. Current validation removes only the new spatial field from a detached projection, checks all accepted schema-2 invariants, then validates spatial contracts and cross-references. Historical human/utility/meaning rules remain unchanged.

The migration registry advances to schema 3. Schema-1 sources still pass frozen schema-1 validation, migrate to schema 2, pass schema-2 validation and then migrate to schema 3. Schema-2 sources must pass checksum, metadata and full semantic validation before transformation. The transform adds empty spatial state to a detached copy, preserves every old field, and re-signs through shared Integrity. SaveService then verifies the resulting signature and current invariants before installation. SaveService, codec, atomic disk replacement, backup/autosave behavior and deferred Resume work are unchanged.

`tests/fixtures/schema2_golden.json` is a real SaveService output from the untouched baseline's 40-villager, 30-day meaning test, containing 485 events. It was captured before source edits, is hash-locked by new tests, and is retained alongside the existing schema-1 golden. The migration tests compare the complete expected signed envelope, not selected fields. Invalid old human references, utility/meaning history, counters, metadata, signatures and schema types are rejected without mutation.

## Regression preservation

Before edits, the exact baseline was run normally and from a fresh Git export: both passed 37 groups / 2,848 checks / zero failures. Their complete logs are included. The updated runner executes those same 37 groups first and emits `BASELINE_FLOOR groups=37 checks=2848 failures=0` before additive tests. Every original group count is preserved.

Only mechanical current-schema expectations changed in old tests: successful current version 2 becomes 3; an unsupported future version 3 becomes 4; the synthetic migration seam recognizes current version 3; and the schema-1 golden expected output includes exactly the new empty spatial field. No assertion, comparison, fixture history or rejection condition was removed or relaxed. Exact original-versus-current test-source equivalence after reversing those enumerated substitutions is recorded in final verification. Phase 0B.2/0B.3 test files remain byte-identical.

Six additive groups cover registration/deep-copy isolation, deterministic geometric queries, strict type/reference/bounds/order validation and atomic rejection, real schema-2 migration, 40/100-villager save/load continuation, and spatial dependency boundaries with injected forbidden-edge negative controls. Final group counts, full logs, standard/stress sizes and digests are recorded in `verification-summary.md` after both complete candidate runs.

The schema-3 empty-store encoding adds 65 bytes to existing snapshot measurements and changes whole-snapshot digests; historical Phase 0B fields are preserved. No save limit is raised. New spatial fixture tests exercise 40 and 100 villagers, 30 simulated days, save/load, further site registration, RNG draws and human maintenance, with exact uninterrupted/resumed state comparisons.

## Scope and evidence

The implementation stays within domain/spatial, simulation/spatial, WorldState/WorldSession integration, snapshot/migration validation and tests. Source changes and complete inventory are enumerated in `changed-files.txt` and `repository-tree.txt`; `source-diff.patch` records the complete code/test delta. Dispatch, frozen design and architecture manifests, protected-source hashes, tag objects, golden provenance and clean-export identity are retained in this evidence folder. The original dispatch includes the frozen design archive and source/bundle references unchanged.

Utility/meaning formulas, confidence/tie semantics, maintenance cadence, protected code and all carried Low findings are unchanged. No EnvironmentCell, scene, read model, renderer, UI, camera, miracle, candidate generation, action execution, pathfinding, economy, network service or Resume feature is included. P0A-DEFER-001 remains open. Experience is not exercised in this explicitly headless checkpoint.

Stop for chief-developer review before Phase 1A.2. This candidate does not claim acceptance and creates no new acceptance tag.
