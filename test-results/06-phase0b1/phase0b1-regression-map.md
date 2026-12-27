# Accepted regression mapping

All original groups and negative controls remain. Baseline assertions: 1,655. Adapted baseline assertions: 1,656 (one additional persisted-order rejection).

- Current-schema expectations in the migration and metadata fixtures change from 1 to 2; unsupported future schema probes change from 2 to 3. The synthetic schema 0 remains test-only and unregistered. Source-verification-before-migration, candidate use, deep-copy isolation, no-op behavior and strict engine/content controls remain tested.
- Test J now rejects reversed persisted identities, as Document 28 requires. It then restores the valid sorted snapshot and scrambles actual runtime insertion through a test-only subclass. The existing sorted read and full continued-state comparison remain. This replaces permissive loading of unsorted material with stricter validation while preserving the construction-order regression.
- The test Session is a subclass of the same production WorldSession. It overrides no behavior; its only additions are runtime-order test seams. These seams are not available from the production class.
- The test resign helper delegates to the new shared integrity helper rather than duplicating checksum logic. Production codec, ID/RNG/clock/ledger code, boundary detector, fault fixture and wrapper remain byte-identical to the accepted baseline.
- All accepted original groups pass with the same per-group check count except J, which gains one check. No original regression property is weakened or silently removed.

P0A-DEFER-001 remains byte-identical and OPEN. No playable Resume work occurred.
