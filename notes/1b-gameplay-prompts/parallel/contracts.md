# Working agreement | Shared first-home example v1

## Ground rules

- Repository `mplepera-ai/EOD`. Read applicable AGENTS.md, project design and architecture decisions. Initial game parent `7156d5c8ac0216bc169156a94a5b321b247c61db` on develop, game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54`. Godot `4.7.2.stable.official.ed1daf0bf` with assertions. Use Mobile for rendered checks. F6 runs `res://preview/village_life.tscn`. F5 is a separate benchmark.
- Fetch and record both the documentation SHA and starting code SHA. Start from the pin for new prototypes. For existing work verify ancestry, inspect the actual diff and continue on its own tip. If develop moved, record the delta and keep the pinned comparison. Do not reset, stash, abandon or overwrite another person's work. If the remote branch exists, verify its contents before reusing it. One writer per branch.
- For new isolated work use `git worktree add -b <branch> <new-directory> 7156d5c8ac0216bc169156a94a5b321b247c61db` only when the branch and directory are unused. Check local branches, remote branches and `git worktree list` first. Separate clones are fine. Keep all user data and test homes disposable and isolated. Never use personal checkpoint slots.
- A numbered dispatch covers one milestone. Respect the active 1E.2a instruction. A prototype brief permits isolated prototypes when dispatched. Production changes, new persistent schemas, formal art adoption and game economy rules require their own decisions. Later milestones stay proposed until assigned.
- Keep the existing simulation authoritative. Reuse real decision, evidence and validation code wherever possible. Label synthetic fixtures. Never replace production logic with a second authoritative system. Do not import siblings' unreviewed code, invoke network services or add dependencies for these experiments.
- Use scoped commits, named branches and a separate evidence directory for each milestone. Push only your assigned branch when dispatched for repository delivery. No direct writes to develop, main, the docs branch or other sessions. No force pushes, release builds, merges, approvals or automatic sign-off. One draft PR per active lane at most, update it as needed. The current F1 assignment governs its draft. A local-only environment should return the patch and evidence instead.
- No hardware testing or device optimization. Never run concurrent timing benchmarks on the same host and call them isolated. Short functional tests may run concurrently with separate output paths. Record contention. Rerun timing-sensitive comparisons alone.

## Who owns what

| Session | Allowed writes when assigned | Consumes | Supplies |
|---|---|---|---|
| F | F1 follows [its exact file list](../post-audit/Codex_1E_2a_Villager_Explanations.md). Later experiments under `notes/parallel/foundation/` until an approved implementation brief | Published world and immutable events | Persistence constraints, recovery proofs |
| G | `game/prototypes/eod_visual/` and `notes/parallel/graphics/` | Read-only positions, action, cargo and build stages | Art, animation, scene, art source and asset manifest |
| V | `game/prototypes/eod_agents/` and `notes/parallel/villagers/` | Task offers, needs, paths and reservation results | Proposed selection, reasons, movement and arrival |
| B | `game/prototypes/eod_build/` and `notes/parallel/building/` | Worker intent and arrival, project proposal | Resources, task offers, reservations, work receipts and sites |
| R | `notes/parallel/belief/` only | Recorded events, belief and available resources | Proposed balance tables and worship triggers |
| M | `game/prototypes/eod_miracles/` and `notes/parallel/miracles/` | Target eligibility, reserve quote, B transfer reply | Effect proposal, receipt reference and observable feedback |

M may request a change. Only the owning system commits the result. Use fixture replies before integration. One accepted transfer, one charge and one committed event chain per command. No reward or belief writes. The old first-home JSON is unchanged.

No shared edits to `project.godot`, autoloads, startup, benchmark, core IDs, RNG, world schema, validation, production scenes, old tests or golden evidence. Do not commit generated .godot caches. Production exceptions are limited to the separately assigned F1 correction. Use unique script names or local preloads. Test that adding a prototype does not change normal startup.

## One example used by all six sessions

Use [first-home.json](first-home.json) as an experiment, never as a shipping balance table. Read the exact file from the recorded docs commit. Use copied test inputs inside your own scope only. The example uses test-only integer IDs, integer centimetres, whole ticks and discrete resource counts. IDs occupy a separate fixture namespace. They must never be inserted directly into live saves. Use the production allocator and mappings for any later integrated experiment.

1. A household needs one additional shelter place. The granary has no surplus timber. A forester and carrier can help. A hungry worker also has a meal offer. Timber comes from two marked trees, three units each. A third tree is deliberately available as a control.
2. Each trip carries at most two units. A reachable plot needs six timber and four work units. The first stage can be a pegged footprint with no timber. Deliveries supply three visible building stages. Completion requires both materials and labor. The home supplies one new shelter place exactly once.
3. Test delayed arrival, duplicate completion, two workers seeking the same load, blocked path, a meal interruption, and reloading while carrying two units. Reassign when appropriate. No material or work magically appears. The control tree is not required. A player must be able to wait and see a home emerge.
4. A temple is a separate project using the same pipeline. R may propose one based on public evidence. B checks resources and site eligibility. V supplies workers. G visualizes progress. F preserves accepted records. A proposal alone creates neither building nor belief.

### Illustrative message sequence

| Step | Producer | Required information |
|---|---|---|
| Offer | B | task ID, kind, source and site IDs, remaining units, revision, expiry |
| Select | V | worker, decision ID, considered task IDs, selected ID or idle, recorded reason and tick |
| Reserve | B | claim ID or specific denial, worker, task, units, expiry and version |
| Travel | V | worker, target, path, actual arrival tick or interruption |
| Transfer or work | B | unique receipt, claim, before/after, tick, cargo or work delta, causal parent |
| Present | G | immutable actor pose, action, cargo, site stage and revision |
| Worship proposal | R design | supporting public events, participants, threshold, site and reason to defer |

These are exchange requirements, not a new game API. Use existing types before introducing any adapters. Unknown reason means unknown. If a necessary field is missing, record a proposed change and a sample under your lane. Do not silently change the shared fixture.

**Accounting invariant.** Initial loose timber plus harvested units must equal loose stock, cargo, site stock, installed timber and documented losses combined. Trees standing are not harvested. A reservation is a right to collect, never extra stock. Publish transactions once at committed simulation boundaries. Animation events have no authority over work or costs. No hidden RNG calls, wall-clock decisions or duplicate ownership.

**Definition of done.** Include how to run it, exact source pin, tests, visible result when applicable, evidence, limits and restart instructions. Compare same-seed runs and preserve ordered decisions. Check changed behavior against an explicit scenario expectation while legacy fixtures stay on their original profiles. A prototype can demonstrate a capability without replacing the default village.
