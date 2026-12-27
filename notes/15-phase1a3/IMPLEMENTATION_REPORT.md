# Phase 1A.3 implementation report

Document 91 only. The accepted Phase 1A.2 tree now has a runnable gameplay shell for camera navigation, EntityId selection, bounded inspection and Pause / 1x / Fast fixed-tick scheduling. Stop before Phase 1A.4; this is a candidate for review, not checkpoint acceptance.

## Architecture and authority

`app/gameplay/gameplay_shell.gd` is the RefCounted application coordinator. It owns an injected WorldSession, captures one completed snapshot, projects the accepted WorldViewState, applies the unchanged WorldRoot/pool, and builds selected inspection data from that same completed snapshot. Its `gameplay_shell.tscn` uses a thin Node3D adapter in `presentation/gameplay/gameplay_host.gd` for scene lifecycle, input and cosmetic UI work. This split preserves the accepted structural rule that app services are RefCounted without frame callbacks. Existing boundary assertions are unchanged.

The coordinator's runner alone schedules `WorldSession.advance_time(1)`. It never changes tick duration or writes domain dictionaries. The production entry scene can receive a session before it enters the tree; otherwise `starting_island.gd` creates a small authored 40-villager, three-stone scenario through existing validated registration APIs. It contains no new simulation rules. Production code does not import tests.

Accepted authoritative files, schemas, migrations, utility/meaning code, spatial shapes, existing fixtures, WorldViewBuilder, WorldViewState, WorldRoot, island shell and entity pool are untouched. The only pre-existing source changes are additive test-runner wiring and a project main-scene setting. The Godot 4.7.2 Mobile renderer configuration is unchanged.

## Controls and inspection

One finger or left-mouse drag pans; two-finger pinch or mouse wheel zooms; two-finger rotation or right-mouse drag orbits a stable focus. Zoom derives from island size (12%–130% of its largest dimension). Pan focus is clamped inside an island-relative ellipse, keeping corner navigation on the island. Sensitivity and rotation lock are properties. Input exceeding ten logical pixels is a drag and cannot also select, including after returning to its origin. Multi-touch cannot turn into a tap on release. GUI regions cancel world gestures, and focus loss cancels stale pointers. Emulated mouse events are ignored.

Selection stores only EntityId. It projects active visible production proxies into screen space, rejects behind-camera/offscreen candidates, chooses the nearest within 28 logical pixels and resolves exact-distance ties by ascending EntityId. A cosmetic ring supplies shape as well as color. Selection survives refresh and reassignment to a different pooled node; it clears when the latest completed view omits the ID. Empty taps and the inspection card's Clear selection button both clear it.

The separate InspectionViewState owns and returns deep copies. Its builder explicitly selects identity, household, settlement, alive status, site/state, current action key, and five labeled need/urgency cues plus physical health condition. Cues are concise bands, with no raw BPS in production. Object cards expose identity/type/site/state and selected status. Raw ledger, hidden facts, memory/belief arrays, private traits and unrestricted WHY data are excluded. Panels receive only this detached card.

The responsive card sits above the time controls based on its actual minimum height. The verified portrait layout is 390 × 844 logical pixels; all time buttons meet the 48 × 48 minimum and neither card nor controls overlap or extend outside that viewport. Desktop hints describe mouse equivalents. Smaller/landscape device usability and final art remain outside this checkpoint's evidence.

## Scheduling

Default is Pause. At 1x the configurable base rate requests one authoritative fixed five-minute tick per wall-clock second; Fast requests four times that rate. Each rendered frame processes at most four individual fixed ticks. Integer and fractional backlog survives speed changes and pauses; paused wall time adds nothing and no pending work drains while paused. `catching_up` remains visible while whole pending ticks remain. Controls are session-only and never added to schema 3.

Rejected simulation requests retain pending work and expose an error. Nonfinite, negative or numerically unrepresentable elapsed workloads are explicitly rejected without corrupting backlog. The numerical ceiling is 2^40 pending ticks, far beyond practical session duration; it is not a frame budget or silent elapsed-time clamp. A presentation pool failure exposes its error, retains the previous completed display and pauses after advancement. Initial over-capacity input displays an empty inspection panel and the explicit failure message.

## Verification and evidence

`test-count-comparison.md` records normal and fresh clean-export totals and all original group counts. The original 46 groups / 3,623 checks, including earlier 43 / 3,290 and 37 / 2,848 floors, run before additive tests. No prior assertions were removed or weakened. New tests instantiate actual production code and cover gesture conflicts and bounds, nearest/tie selection, true proxy reassignment, removal clearing, deep-copy isolation and injected hidden sentinels, scheduling/cadence equivalence, backlog/pause behavior, UI wiring, negative dependency controls and initial pool failure.

The real Mobile/Vulkan capture harness instantiates the same gameplay shell used by the project's main scene. It deterministically drives actual input-controller paths and UI signals for pan, pinch, rotate, select, clear, Pause, 1x, Fast and catch-up. It checks actual phone control rectangles, non-overlap, selected card/ring and full authoritative equality before any scheduled advancement. These are desktop-rendered scripted touch events at phone resolution, not a claim of physical-device touch testing or renderer capability acceptance.

Captures: overview; selected-villager desktop; phone-selected; phone-catch-up. The screenshots are visually reviewed for legibility. The complete interaction log records fixed tick counts and all checks. No optional large recording is included.

## Running the candidate

Open `candidate_source/project.godot` with Godot 4.7.2 stable and run the project. It starts paused. Desktop: left-drag pan, wheel zoom, right-drag rotate, click inspect. Touch: drag pan, pinch zoom, twist rotate, tap inspect. Use Clear selection or tap empty ground to clear.

Run `tests/run.ps1` with `-Godot`, `-RuntimeRoot`, `-CertificateBundle`, and `-Log` as in the existing suite. Run `tests/render_phase1a3.ps1` with those arguments plus `-CaptureDirectory` for reproducible scripted screenshots. CertificateBundle provides a CA bundle in restricted environments; it does not change the source project. Both launchers isolate user data and reject engine errors/warnings.

## Scope and delivery

One lean ZIP contains the complete current lean source, exact changed-file inventory and text source patch against supplied accepted_source, report, logs, counts, dependency/integrity evidence, captures and SHA-256 manifest. No .git, bundle, nested ZIP or dispatch archive is included. Historical archives remain in the canonical repository unchanged. No Phase 1A.4 profiling, environment, DivineState, miracle/targeting, movement/action execution, object manipulation, Resume, full WHY/history UX or accepted forward-item cleanup was added.
