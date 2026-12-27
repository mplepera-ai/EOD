# Echoes of Divinity — Claude Independent Code Audit, Phase 0A

*Candidate:* *`Echoes_of_Divinity_Phase0A_Review_Candidate.zip`**. Reported candidate commit:* *`103289a`* *(see H/I below — this could not be independently confirmed from the ZIP). No code was modified. No gameplay was implemented or recommended. Godot 4.7.2 was not available in this review environment; findings are based on direct inspection of all provided GDScript source, the supplied unabridged test logs, and independent re-verification of the SHA-256 architecture manifest. Where a claim rests on log/source inspection rather than my own execution, that is stated explicitly.*

## A. Executive verdict

**READY WITH CHANGES.** Phase 0A may **not** yet be frozen as Code Baseline 0.1. This confirms the chief-developer review's disposition.

The candidate is genuinely disciplined: no gameplay, no scene-tree-authoritative state, no prohibited dependencies, and a test suite (1,615 assertions across 15 groups) that is unusually good at proving the properties it claims — deep-copy isolation is actually exercised by mutating returned data and re-reading (`tests/run.gd` lines 131–135, 143–145), the stable-ordering fix is tested with a *deliberately reversed* insertion order rather than a same-order fixture that would coincidentally pass (lines 238–246), and the atomic-save fault injection runs through the real `SaveService` via a subclassed I/O seam rather than a parallel mock (`tests/fixtures/fault_save_service.gd`). Independently re-hashing `docs/architecture/MANIFEST_SHA256.txt` against the 26 files actually present in the candidate: **26/26 pass**, confirmed directly by me, not merely re-stated from the chief review.

One finding (CD-01) is confirmed as a real defect in the migration pipeline and is classified **High** here (chief-developer review called it "Medium, baseline-blocking") — see B.1 and F. It must be corrected, or formally waived by ADR, before Code Baseline 0.1 is tagged. CD-02 and CD-03 are both confirmed as real, non-blocking-for-Phase-0A policy gaps that need a decision before First Miracle depends on them.

## B. Critical findings

None.

## C. High findings

### C.1 — Migration pipeline discards its own migration result and validates in the wrong order (= Chief Finding CD-01, confirmed and reclassified High)

**Files:** `persistence/save_service.gd` lines 33–42; `persistence/migrations/migration_registry.gd` lines 4–8.

I traced the exact call path chief review described, and it is precisely as reported:

```
SaveService.validate(envelope):
  33  if not Validation.exact(envelope, [11 current schema-1 fields]): return failure   # (1)
  38  var migration = Migrations.migrate(envelope)                                       # (2)
  39  if not migration.ok: return migration
  41  if envelope.engine_version != ... : return failure                                 # (3)
  ...  # every remaining check (checksum, snapshot validity) reads `envelope`, never `migration.candidate`

```

Three independent problems compound here, not one:

1. **Line 33 requires the current exact envelope field set before migration is even attempted.** The moment a real schema 2 exists with a different envelope shape, an old schema-1... no — an actual *older* envelope (fewer/different fields than current) would fail this exact-match check and be rejected as "Invalid envelope fields" before `Migrations.migrate()` ever runs. The gate that's supposed to let old saves *into* the migration pipeline is the same gate that only current-shape saves can pass.
2. **Migration runs before checksum/integrity validation**, reversing Document 05's stated order (validate header/checksum first, then migrate).
3. **`migration.candidate`** **is computed and then never used.** Every check after line 39 — checksum (line 51–53), snapshot validation (line 54), envelope/snapshot cross-checks (line 56) — operates on the original `envelope`, not `migration.candidate`. Today this is invisible because `migration_registry.gd`'s only registered case (`schema_version == CURRENT_SCHEMA`) returns an unchanged duplicate of its input, so validating the "wrong" object happens to equal validating the right one. The instant a real transforming migration is added, this becomes a silent correctness bug: the transformed data is computed, discarded, and the stale pre-migration envelope is what actually gets validated and loaded.

**Why High, not Medium:** this isn't a documentation-order nuance — item 3 is a straightforward "compute a value, then never read it" logic bug, and item 1 means the *specific mechanism meant to admit old schemas* structurally can't, for any schema that isn't shaped exactly like the current one. Both defects sit in an interface that Phase 0A explicitly exists to prove the shape of (Document 14 §"REQUIRED ARCHITECTURE" item 6 requires "schema_version=1... sufficient for tests," and the whole point of a migration skeleton this early is that later phases build on its shape without re-deriving it). A future phase implementing a real schema-2 migration would build directly on top of a call path that is currently guaranteed to discard its own output — that is "major regression" territory for the very next thing that touches this code, which is why I'm treating it as High despite zero current-user-facing impact (there are no shipped saves and schema 1 is the only schema, so nothing is corrupted *today*).

**Exact minimum correction**, following the five-stage split the audit's own instructions proposed (and which I independently arrived at before reading that section, for the same reason — it's the natural fix):

1. Decode + minimal validation of the **source** envelope only: `format == "EOD_WORLD_SAVE"`, `schema_version is int`, and checksum/integrity verified against the source envelope *as received* (canonical-encode the decoded envelope minus `integrity`, hash, compare — this does not require knowing the current field set, only the envelope's own declared shape).
2. Call `Migrations.migrate()` on a **copy** of the checksum-verified source envelope, producing `migration.candidate`.
3. Apply `Validation.exact(migration.candidate, CURRENT_FIELDS)` and the `engine_version`/`game_build`/`content_manifest_version` checks (pending CD-02's disposition, D.1 below) **against** **`migration.candidate`**, not the original envelope.
4. Validate `migration.candidate.snapshot` via `Validation.valid_snapshot(...)` and the envelope/snapshot cross-checks, again against the candidate.
5. Return the **migrated candidate** as the effective loaded/validated result.

A regression test should prove this ordering: construct a synthetic prior-schema-shaped fixture (different field set, still internally consistent) with a `migration_registry.gd` test-only transform registered for it, and assert the *migrated* shape — not the original — is what downstream validation and the returned snapshot reflect. This does not require inventing a real historical schema or pretending one shipped, matching the audit's constraint.

## D. Medium findings

### D.1 — `game_build` hard-rejects otherwise-compatible same-schema saves (= Chief Finding CD-02, confirmed)

**File:** `persistence/save_service.gd` line 41.

Confirmed exactly as chief review described: `envelope.engine_version != ENGINE_VERSION or envelope.game_build != "0.0.1-dev" or envelope.content_manifest_version != 1` is a hard three-way exact-match rejection, independent of `schema_version`. `game_build` is a free-text descriptive field in the envelope (Document 05's own envelope shape lists it without declaring it a compatibility key); `schema_version` is the document's actual declared compatibility mechanism. As written, incrementing `game_build` during ordinary development — with no schema change at all — makes every existing same-schema save unloadable. This may be intentional (a deliberate "no save survives a dev build bump" policy for the pre-release period), but it isn't a policy anyone has actually decided; it's a side effect of an exact-match check that was probably meant to catch engine-version drift and swept `game_build` up incidentally.

**Recommended disposition (not a redesign — a decision that needs recording):** either (a) drop `game_build` from the hard-rejection set and keep it as descriptive metadata only, with `schema_version` + `content_manifest_version` as the actual compatibility keys, or (b) keep the hard rejection but record *why* in an ADR (e.g., "no compatibility promised across dev builds pre-1.0") so it isn't silently entrenched by omission. `engine_version` deserves its own similar decision — Document 02's engine-upgrade policy already calls for a dedicated ADR/regression branch on engine bumps, so gating loads on exact `engine_version` match here is probably *intentional and correct*, but that connection isn't stated in Document 05 or in this code, and should be one sentence away from being obvious to the next person reading `save_service.gd`.

### D.2 — Autosave cold-start discovery gap, and a sharper failure mode than "can't find a slot" (= Chief Finding CD-03, confirmed and expanded)

**File:** `persistence/save_service.gd` lines 150–163; test coverage: `tests/run.gd` lines 217–230.

Confirmed as described: `load_autosave(generation)` requires the caller to already know its current checkpoint generation, which is not persisted in the envelope or any profile index, so a process restart with no in-memory state has no way to derive it from this API alone.

**Beyond what CD-03 stated, tracing** **`load_autosave`****'s actual scan order surfaces a sharper failure mode worth folding into this finding.** For a given `generation`, the function tries slots in the order `generation, generation-1, generation-2` (all mod 3) — which is *every* slot in the rotation, just reordered by proximity to the guess. That means `load_autosave` will almost always find *some* valid save (assuming any slot has one), and will report it as the "newest" (with `recovered=true` only if it wasn't the first slot tried) — it is not merely a "cannot discover, fails cleanly" gap, it's a "will confidently return a plausible-looking but potentially stale save with no error" gap if the caller's guessed generation is wrong. The current test (`test_autosaves`, lines 217–230) only exercises the case where the supplied `generation` is exactly correct, then exercises corruption-triggered fallback from that correct starting point — it does not, and structurally cannot with the current API, test a wrong-generation guess, because there is nothing yet to compare the returned "recovered" slot against for correctness in that scenario.

**Recommended disposition:** unchanged from chief review — may be deferred, since Phase 0A has no real resume flow — but should be resolved with one of the two patterns already named (persisted generation/sequence in the envelope with a full-slot scan for the highest valid one, or a separately-tested atomic profile index) before First Miracle's autosave/resume flow is built on top of this API, specifically because the current API's failure mode under a wrong guess is silent, not loud.

### D.3 — Structural boundary scan does not cover `app/` or `persistence/`

**Files:** `tests/run.gd` line 249; `tests/boundary_scan.gd`.

`test_boundary` scans `domain`, `simulation`, `events`, `ai`, `core` — matching (and slightly exceeding) the audit's own required scope of "domain, simulation, events, ai." But Document 02's own module table lists `app` (bootstrap/composition) and `persistence` (snapshots/codecs/migrations) as equally non-presentation, equally authoritative-adjacent modules that should never contain `_process`/`_physics_process` either. Today, both `app/bootstrap/world_session.gd` and all four `persistence/*.gd` files are clean (I read all of them; none define `_process`/`_physics_process`, all extend `RefCounted`), so there is no live violation. But the automated gate that's supposed to make this structurally unbreakable doesn't actually cover two of the modules that need the same guarantee — a future change to `persistence/` or `app/` could introduce a violation and the "K Structural boundary scan" test would still report PASS.

**Recommended correction:** add `app` and `persistence` to the scanned path list in `test_boundary()` (and, if `boundary_scan.gd`'s single-inheritance check is too strict for `app`/`persistence`'s actual class shapes, confirm it still fits — from what I read, both directories' files already begin with `extends RefCounted` directly, so this should be a one-line addition with no other change needed).

## E. Low / polish findings

- **No** **`.git`** **directory is present in the review ZIP**, so the reported candidate commit `103289a` cannot be independently verified from this package — noted per the audit's own instruction, not treated as a failure. (Chief review's own environment also could not execute Godot; between the two reviews, no one in this process has independently re-executed the suite against a verified commit. That's a process gap worth the Product Owner's attention, not a code defect.)
- **Test logs are compact summaries** (28 lines each), not raw engine stdout/stderr transcripts. Internally consistent with `PHASE0A_REPORT.md`'s claims and with each other (full run vs. clean-checkout run match on every group and check count), but I can't rule out that something was filtered before the log file was written, only that nothing in what's provided contradicts the report.
- `core/rng/named_rng.gd` line 14 derives each stream's seed from `sha256_text(seed + ":" + stream_name)`, truncated to the first 15 hex characters before `hex_to_int()`. This is a reasonable, deterministic, order-independent derivation (confirmed by `test_rng`'s "stream name affects seed" / "unrelated draws don't perturb other streams" checks) — flagging only because 15 hex chars (60 bits) is a slightly unusual truncation width worth a one-line comment on why 60 bits (rather than, say, the full 64) was chosen, for the next reader.
- `persistence/codecs/canonical_json.gd`'s int64-overflow rejection (`str(decimal.to_int()) != decimal`) is a genuinely well-designed round-trip check that also incidentally rejects non-canonical forms (leading zeros, etc.) — worth a comment noting that's intentional, since it isn't obvious from the code alone that rejecting `"01"` is a *feature* of the round-trip check rather than a side effect.

## F. Chief findings disposition

- **CD-01 Migration pipeline: Confirmed**, and reclassified from Medium to **High** for the reasons in C.1 (the discarded-candidate bug is a straightforward logic defect, not just an ordering nuance, and it sits in an interface later phases build on directly).
- **CD-02 Build/version compatibility: Confirmed**, Medium/policy, as chief review described. See D.1.
- **CD-03 Autosave cold-start discovery: Confirmed, modified finding** — same root cause chief review identified, but see D.2 for the sharper "silently returns a plausible-but-possibly-stale slot" failure mode under a wrong generation guess, which is worse than "cannot discover" alone and should be part of the same fix's acceptance criteria.

## G. Tests / verification gaps

1. A migration-pipeline regression test per C.1: synthetic prior-schema-shaped fixture, test-only registered transform, assert the *migrated* candidate (not the original envelope) is what downstream validation and the returned snapshot reflect.
2. A save-compatibility test exercising the resolved CD-02 policy once decided (e.g., if `game_build` becomes non-blocking: same-schema save with a different `game_build` string still loads; if it stays blocking: that decision has an explicit test naming it as intentional, not incidental).
3. A cold-start autosave test per D.2: construct three autosave slots out of natural generation order, call `load_autosave` with a *wrong* generation guess, and assert the failure mode is explicit/loud (once corrected) rather than a silent wrong-slot return.
4. Extend `test_boundary()` to scan `app` and `persistence` per D.3.

## H. Scope compliance

**No prohibited gameplay or architectural boundary violation was found.** I read every `.gd` file in the candidate (983 lines across 11 production files plus \~387 lines of test/fixture code) and confirmed directly, not merely by trusting the report:

- No villager, household, settlement, belief, interpretation, rumor, economy, technology, religion, AI-god, creature, miracle, weather-gameplay, combat, diplomacy, campaign, or presentation code exists anywhere in the candidate.
- No `_process`/`_physics_process` override exists in any file I read (confirmed both by direct inspection and by the structural scanner's own passing result, modulo D.3's directory-coverage gap).
- Every authoritative `.gd` file I inspected (`core/`, `domain/`, `events/`, `persistence/`, `app/`) begins with `extends RefCounted`; none extend `Node`/`Node3D`/`CanvasItem` or reference scene paths.
- `project.godot` defines no main scene and no autoload.
- No C#, `.csproj`, GDExtension manifest, third-party addon, or network/LLM call exists anywhere in the source.
- `test_isolation` (headless run, zero renderable nodes, zero scene children, stable engine node count) is a real structural check, not just a claim — and it's consistent with what I'd expect given no presentation code exists to instantiate anything.

## I. Report accuracy

`PHASE0A_REPORT.md`'s claims are supported by the evidence provided, to the extent I could check them:

- The per-group test counts and PASS/FAIL results in the report's table match `test-output.txt` and `clean-checkout-test-output.txt` exactly, group-by-group and in the final summary line (`groups=15 checks=1615 failures=0`) in both logs.
- The 26/26 manifest claim is independently confirmed by my own `sha256sum -c` run against the files actually present in the candidate — not just re-stated from the chief review.
- `.gitattributes` correctly excludes `docs/architecture/**` from line-ending normalization, consistent with the "byte-for-byte preserved" claim.
- `project.godot` matches the "Mobile renderer, no gameplay scene/autoload" claim.
- The report's own limitations section is honest and undersells rather than oversells — it explicitly flags the migration skeleton as "an explicit interface skeleton" and doesn't claim schema-2 correctness, which is consistent with what C.1 found once traced through the actual code.
- I could not independently re-execute the Godot test suite (no pinned 4.7.2 binary in this environment), so "supported by the evidence provided" is as far as this audit can go — this matches the audit prompt's own anticipated fallback and mirrors the chief-developer review's identical limitation.

## J. Exact pre-freeze action list

1. Correct the migration pipeline per C.1: reorder to checksum-source → migrate-copy → validate-candidate, and make every downstream check operate on `migration.candidate` rather than the original envelope. Add the regression test in G.1.
2. Resolve CD-02 (D.1): decide and record (ADR or code comment + test) whether `game_build` is a hard compatibility key or descriptive metadata; add the test in G.2.
3. Resolve or explicitly defer CD-03 with its D.2 expansion: if deferred, record the deferral (naming the "wrong-guess silently returns a plausible-but-stale slot" risk specifically) as a tracked item blocking any future autosave/resume slice, not just a vague "known limitation."
4. Extend the structural boundary scan to cover `app` and `persistence` (D.3); low effort, closes a real gate gap.
5. Once 1–4 are resolved, re-run the full 1,615+ assertion suite plus the new regression tests, and re-verify the architecture manifest (still 26/26 expected, since no architecture document should need to change for this).

No other action is required before Code Baseline 0.1 freeze based on this review. Everything in E is polish and does not block freeze.