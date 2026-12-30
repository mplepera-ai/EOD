# Session 6 | Divine powers and environmental interaction

[Schedule](README.md) · [Working agreement](contracts.md) · [Catalog](miracle-catalog.md) · [Handoff](handoff.md) · [Integration](integration.md)

**First player experience.** A carrier leaves a log on the ground. The player picks it up with the Divine Hand, moves it to the cottage site, and releases it. A builder can use that very log once. A nearby witness may notice. The village can also complete the home unassisted.

## Assignment and boundaries

This is a scheduled prototype lane. Dispatch one milestone at a time. No powers are added to the production game by this document. Use branch `prototype/divine-powers` from `7156d5c8ac0216bc169156a94a5b321b247c61db` with a separate worktree, empty user profile and pinned Godot 4.7.2. Inspect existing branches before creating one. Resume a matching handoff if present. Own only `game/prototypes/eod_miracles/` and `notes/parallel/miracles/`. Use `res://prototypes/eod_miracles/miracle_lab.tscn` as the F6 entry point. Keep `notes/parallel/miracles/HANDOFF.md` current.

Read the master design's God/Player System chapter on main, `game/preview/POWERS.md`, the actual production cast, evidence and validation paths, and [the existing economy brief](05-belief.md). Preserve the five playable powers, historical saves, RNG streams, default scenes and production controls. Record tested baseline and documentation commits.

| Session | Owns | Session 6 responsibility |
|---|---|---|
| 1 · Foundation | Commit boundaries, saves, recovery | Supply replayable command and effect examples. Never change save data. |
| 2 · Graphics | Art, animation, visible feedback | Supply position, effect radius, duration, stage and intensity. A visual cannot commit an effect. |
| 3 · Villagers | Perception, options, routes, consequences | Expose observable events. Never set a belief or assign work. |
| 4 · Building | Tree, timber, custody, claims, worksite and installed materials | Request a transfer. The material owner approves or refuses it. Never clone a log. |
| 5 · Religion | Costs, cooldown proposals, regeneration and prayer rules | Use current prices for controls. Label trial prices. No live regeneration or worship income. |
| 6 · Miracles | Aim, preview, effect proposal, environmental experiment and feedback | Show what changed, why a request failed and what could be witnessed. |

Use fixed responses for missing dependencies. Mark them on screen and in test output. Never track a second inventory, power balance or settlement as authoritative. No production edits, mobile exports, merge or spending approvals.

## M1 · Divine Hand and the first timber delivery

Use [first-home.json](first-home.json) and one detached, explicitly labeled transfer fixture. Preserve Move for stones as the regression control. Start with one loose piece of harvested wood, two claimable trees and an untouched control. Account for all starting pieces. Offer tap/drag, preview, cancel and explicit confirmation. Report target eligibility and the cost before confirmation. A lift preview owns nothing.

A quote binds world revision, source, piece, destination, range and current cost. At commit revalidate. Use one command ID and link exactly one accepted transfer and one charge. A retry must not charge twice. Deny held, reserved, installed or nonexistent wood, water, occupied cells, inaccessible plots, stale targets and insufficient power. Test pickup by a worker between aim and confirmation. If the site lacks a valid receiving point, offer safe ground placement instead of depositing inventory.

**Exit** — compare unassisted and assisted fixtures. Show the same timber ID from source through delivery and installation or an explicit pending integration status. Prove conservation, same-tick double confirm, cancellation, focus loss, pause, 1×/4×, stale revision, missing handoff and fresh-process fixture replay. Film one useful move and one refused attempt. Deliver a proposed B exchange with no changes to B. Do not grant a completed house.

## M2 · Forest Growth and Spring

Grow a living sapling through readable stages and use a finite spring to supply a small patch of land. Model water source, flow, infiltration, overflow and remaining water in explicit units. Leave a dry control plot. Show the difference between accelerated regrowth and stock already owned by a household.

**Exit** — measurable wet and dry controls, no duplicate harvest from repeated growth, no timber until harvest, no instant mature tree on an occupied structure, no double-counted water at the boundary and replay equality after interruption. Document an isolated dry-season case where a sustained spring would change work demand. Keep production weather unchanged.

## M3 · Spark, Extinguish, Gust and Lightning

On one bounded patch with fuel, moisture, wind and a cottage proxy, compare ignition in dry versus wet grass. A gust changes spread direction. Suppression reduces the hazard. Lightning can ignite a valid target under the same rules. Make area, cost, uncertainty and danger visible before casting. Use existing mechanics when available and declare simplified test models.

**Exit** — run dry, wet, crosswind, no-fuel, rain-after-ignition and failed-cast controls. No fire without supporting state, no damage outside the patch, no ghost work receipts. Compare event order and RNG across speeds. Submit captured before/after frames and exposure samples to G and V.

## M4 · Raise and lower earth

Use a small height grid. A drag redistributes a bounded volume of soil. Redirect a spring toward crops, then create an unintended pool. Preserve protected footprints, the outdoor cairn, doorways, paths and stock. Test the temple's separate hall as an exclusion area only when its coordinate map is verified. No global terrain rewrite.

**Exit** — show before/after profiles, cut and fill, water accounting, downstream effects, walkable approaches and refusal of blocked or unsafe edits. No instantaneous flood outside the experiment. Verify restored fixture state and no extra simulation time while aiming.

## M5 · Inspiration, Dream and combined consequences

Present a clue about a practical need and a dream to a sleeping actor in separate controlled examples. A person may notice, doubt, reinterpret or ignore it. Compare with ordinary discovery and an uninformed bystander. Link a private memory only to the legitimate viewpoint. Combine one prior physical power with one communication attempt. Keep the quiet route viable.

**Exit** — compare quiet, ambiguous, successful and refused routes, including no witnesses. Prove that no command directly grants an invention, job, temple, gratitude payment or devotion. Check repeated actions, zero reserve, no credited prayer and interruption. Return a demonstration, evidence, risks and a proposed scope for a future production trial. Stop for independent review.

## Every handoff

Return the code SHA, launch commands, fixtures and arithmetic, controls, first divergence, annotated captures, requested interfaces, unresolved decisions and the next exact prompt. Record archived versus fresh checks separately. No production acceptance based on isolated effects.

## Start M1

```text
EOD Session 6 in mplepera-ai/EOD. Fetch docs/1b-gameplay-prompts. Read the parallel README, contracts, 06-miracles.md, miracle-catalog.md and handoff.md in notes/1b-gameplay-prompts/parallel at one recorded docs SHA. Execute M1 only in an isolated prototype worktree. Keep the unassisted control. Test custody, cost, replay and refusals. Return the scene, comparison, evidence, handoff and next prompt. No merge or production edits.
```
