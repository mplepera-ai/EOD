# Echoes of Divinity — Claude Independent Code Audit Prompt, Phase 1A.1

Perform an independent, adversarial code audit of the **Phase 1A.1 candidate only**.

## Inputs

- Candidate ZIP: `Echoes_of_Divinity_Phase1A1_Candidate.zip`
- Full-history Git bundle: `Echoes_of_Divinity_Phase1A1_Candidate.bundle`
- Delivery receipt: `PHASE1A1_DELIVERY_RECEIPT.md`
- Chief-developer review: `Echoes_of_Divinity_Phase1A1_Chief_Developer_Review.md`
- Governing embedded dispatch/design references in `docs/baselines/phase1a1/dispatch.zip`

## Expected lineage

- Candidate HEAD: `a45eba9434c894a0a1cba152de89b326fc3d4d43`
- Exact parent / Code Baseline 0.2: `5084386c9e1e5c02bc7295e2c8778926c26b8e78`
- Branch: `feature/phase1a1-spatial-schema`

Do not trust the receipt, report, test logs, or chief review without independently checking them against source/history where practical.

## Authorized scope

Document 76 only: headless deterministic spatial/schema foundation. Phase 1A.2–1A.4 are not authorized.

Audit at minimum:

1. **Provenance/package integrity** — ZIP/bundle hashes, exact parent, tags, clean tree, archive-vs-Git identity, frozen manifests and dispatch identity.
2. **Scope** — no scenes, read models, WorldRoot, visual proxies, UI/camera/touch, renderer spike, environment/crop simulation, miracles, action execution, pathfinding, Resume work or formula/cadence changes.
3. **Schema-3 contract** — exact island/site/presence/world-object shape, global IDs, strict int semantics, ordering, reference integrity, duplicate rejection and generic empty spatial state.
4. **Atomic registration** — failure consumes no authoritative IDs/state; object/presence reciprocity; deep-copy isolation; no hidden second world authority.
5. **Spatial math/queries** — integer bounds/overflow safety, deterministic stable ordering, radius/site semantics, no RNG/tick/frame coupling.
6. **Persistence/migration** — source integrity/semantic validation before transform, real schema-2→3 migration, schema-1 chained migration, no source mutation, re-signing, exact Phase 0B preservation, malformed-source rejection.
7. **Historical-validator design** — assess whether `schema2_snapshot.gd` is sufficiently historical despite its live `HumanSchema`/`Selector`/`Meaning` dependencies, given retained fixtures and ADR-047.
8. **Identity semantics** — independently adjudicate chief P1A1-QA-01: can a schema-3 spatial record validly reuse an EntityId already serving as a reserved belief subject under Phase 0B ADR-030/Document 23? If not, specify the minimum validation/test correction.
9. **Future grid compatibility** — adjudicate P1A1-QA-03: do current width/depth/cell-size bounds create a persisted schema-3 state that Phase 1B cannot safely support, or is a later narrower environment contract/schema evolution acceptable?
10. **Tests/evidence** — verify the 37/2,848 baseline floor was not weakened; independently count supplied logs; inspect the six additive groups for self-confirming or missing adversarial cases; review standard/stress size/digest claims.
11. **Dependency boundaries** — domain/simulation direction, no presentation/frame callbacks/nodes, migration dependency direction, no circular persistence/app seam.
12. **Seven gates** — Logic, Compatibility, Endurance, Meaning, Experience (N/A/headless for this checkpoint), Scope, Explainability.

## Chief-review questions are not conclusions

Specifically independently adjudicate:

- **P1A1-QA-01:** reserved belief-subject EntityId versus spatial typing.
- **P1A1-QA-02:** historical schema-2 validator's live semantic dependencies.
- **P1A1-QA-03:** persisted grid-density bounds and Phase 1B compatibility.

You may identify additional issues. Do not rewrite areas found correct merely for style.

## Required output

Return:

- Executive verdict: **READY TO ACCEPT CHECKPOINT**, **READY WITH CHANGES**, or **NOT READY**.
- Critical findings.
- High findings.
- Medium findings.
- Low/polish findings.
- Explicit disposition of P1A1-QA-01/02/03.
- Missing tests/evidence.
- Scope-compliance assessment.
- Exact pre-acceptance corrective action list, if any.
- Areas independently reviewed and found acceptable — do not rewrite.

No code changes. Do not design or authorize Phase 1A.2.
