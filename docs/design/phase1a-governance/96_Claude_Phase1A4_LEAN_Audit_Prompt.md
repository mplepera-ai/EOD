# Echoes of Divinity — Claude Phase 1A.4 LEAN Independent Audit Prompt

Audit the Phase 1A.4 renderer capability/performance candidate in **LEAN MODE**.

## Provenance model

- Canonical accepted Phase 1A.3 source identity: declared commit `f64033c93aca265b516ffcb820a685308c130e47` plus accepted source-tree manifest supplied in this dispatch.
- If a small delta-only Git bundle is included, independently verify its candidate object/parent prerequisite. If not, state the limitation and reconstruct the candidate from `accepted_source/ + source.patch` as in the prior lean audits.
- Do not require or request a full-history bundle.

## Governing sources

Documents 93–95 plus frozen Phase 1 Documents 71, 73 and 74. Phase 1A.4 is a **decision gate**, not gameplay implementation.

## Required audit checks

1. Verify manifest, lean source integrity, exact delta/scope, and delta-bundle provenance if supplied.
2. Confirm no authoritative environment/crop, DivineState, miracle, witness/rumor, movement/pathfinding, Resume or scenario logic entered the checkpoint.
3. Confirm renderer remains Godot 4.7.2 Mobile.
4. Confirm the benchmark uses the accepted production gameplay shell/WorldRoot/pools rather than a disconnected fake renderer.
5. Confirm representative props/crops/rain/sign/shadows are presentation-only placeholders with explicit bounds/caps and cannot create authoritative events/state.
6. Audit metric collection for correctness, bounded sampling, reproducibility and honesty about unavailable CPU/GPU/thermal metrics.
7. Verify benchmark profiles A–D are reproducible and exercise the intended visual categories.
8. Verify no optimization reduces authoritative population, changes tick semantics or raises frozen budgets.
9. Independently reconcile normal/clean regression logs against the accepted **51 / 3,872 / 0** floor.
10. Inspect baseline vs representative-load captures and benchmark summaries.
11. If physical-device evidence is supplied, verify device identity, resolution/render method, 10-minute data, thermal method and sustained frame results.
12. If no qualifying physical-device evidence is supplied, do **not** issue READY TO ACCEPT CHECKPOINT; instead distinguish code/harness readiness from the still-open device gate.

## Decision adjudication

The performance decision must be one of:

- **PROCEED** — >=30 FPS sustained on available reference-class mobile hardware with no architecture-breaking thermal/memory degradation; 60 FPS remains target.
- **PROCEED WITH CONSTRAINTS** — >=30 FPS sustained but evidence requires explicit caps/defaults; list them.
- **STOP / OPTIMIZE** — sustained mobile performance falls below 30 FPS or thermal degradation makes the slice fail the floor.
- **DEVICE GATE OPEN** — implementation/harness is sound but no qualifying physical reference-device result is available yet.

## QA questions

### P1A4-QA-01 — Benchmark representativeness
Does the spike create enough realistic presentation load to inform Phase 1B art/VFX scope, or is it too synthetic/light to be meaningful?

### P1A4-QA-02 — Instrumentation distortion
Is metric collection bounded/lightweight enough that it does not materially become the bottleneck it is measuring?

### P1A4-QA-03 — Optimization integrity
Do any performance changes weaken the intended 40-villager presentation or silently trade away frozen architecture/gameplay requirements?

### P1A4-QA-04 — Device gate sufficiency
Does supplied hardware evidence actually justify closing the renderer decision gate under Document 71, or must acceptance remain open pending a physical reference-class run?

## Report format

1. Executive verdict.
2. Lean/delta provenance.
3. Scope.
4. Benchmark representativeness.
5. Instrumentation and metrics.
6. Performance/optimization integrity.
7. Regression evidence.
8. Physical-device evidence and thermal disposition.
9. Findings by severity.
10. QA-01/02/03/04 disposition.
11. Seven-gate disposition.
12. Exact pre-acceptance action list.
13. Renderer decision: PROCEED / PROCEED WITH CONSTRAINTS / STOP / DEVICE GATE OPEN.
14. Areas acceptable — do not rewrite.

Use a checkpoint verdict:

- **READY TO ACCEPT CHECKPOINT** only when the required physical-device renderer gate is actually satisfied;
- **READY WITH CHANGES** for a correctable code/evidence defect;
- **DEVICE GATE OPEN** when code/harness is ready but qualifying physical-device evidence is still missing;
- **NOT READY** for a fundamental/blocking problem.

If accepted, explicitly state that Phase 1A is complete and Phase 1B may then be authored by the chief-developer thread.
