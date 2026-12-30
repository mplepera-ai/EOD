# Session 4 | Resources and construction

[Session map](README.md) · [Read the working agreement first](contracts.md) · [Handoff](handoff.md) · [Integration](integration.md)

Branch `prototype/resources-construction`. Start from `7156d5c8ac0216bc169156a94a5b321b247c61db` for a new lane. Resume existing work from its verified handoff. Execute only the milestone dispatched.

**Player outcome.** You can follow one log from a tree to a home, see why construction stopped, and watch the same community later decide whether it can afford a temple.

Own `game/prototypes/eod_build/` and `notes/parallel/building/`. Launch `res://prototypes/eod_build/worksite.tscn` directly. Start with simple shapes and an explicitly scripted worker adapter. Consume V traces and G assets only by an agreed handoff. Keep authoritative experiments inside the prototype. No resource menu for direct player work orders.

### B1 · Deliver the first timber

Start with the shared fixture. Make tree 301 available, reserve it, move a test worker to its access point, spend work, transition to a stump and produce exactly three timber. Haul two to the site. Display the remaining unit at the source. Track stock, reservation, cargo and delivered units independently. Show a visible load and receipt with actor, source, destination and cause. Keep the other trees intact.

**Exit** — a launchable scene, short real capture and headless tests. The first delivery leaves one loose unit and two delivered units. Replay the same completion twice and confirm no duplication. Refuse harvesting a stump, hauling without arrival and unloading to the wrong plot. Preserve total timber on cancellation before and after pickup.

### B2 · Supply a site under contention

Cut the second tree. Let two workers seek one load. Implement claim, expiry, interruption, handoff, pickup and delivery as separate events. A lost claim cannot delete carried cargo. Handle a blocked route, a missed shift and temporary shortage. Show who owns the remaining task. Use distance-aware fixture times until V provides traces. Leave a third tree untouched when the two sources suffice.

**Exit** — six units delivered exactly once, no negative stocks or duplicate deliveries. Demonstrate a restart from a detached test snapshot while hauling two units and identical continuation. The experiment does not change the game save schema. Publish the task and receipt samples to V and F.

### B3 · Build and occupy the first home

Let the household's shelter shortfall trigger a proposal. Evaluate an accessible plot, avoid service routes and occupied cells, then reserve the footprint. Require delivered timber and work to move from footprint to frame, walls, roof and occupancy. Use the cumulative stage table in [the shared fixture](first-home.json). Every installment subtracts the matching site stock. One completed cottage provides one shelter place to its household. Reloading or reopening the card cannot grant another place.

Test zero shortfall, no eligible site, five of six timber, paused labor, blocked entrance and a second proposal for the same need. Make the state inspectable, including the remaining material and reason for delay.

**Exit** — a continuous demonstration from empty plot to occupied home without player commands. The happy path installs exactly six timber across four work units and resolves one shortage. A no-timber control stays unfinished.

### B4 · Turn the cottage into a reusable building system

Separate building definitions from proposal, reservation, labor, inspection, maintenance and occupancy. Add a small stockpile shed as the second proof. Compare a home and storehouse competing for six units. Test partial work, repair and cancellation with explicit salvage accounting. Add stone only after the timber invariant is stable and only as a new fixture. Keep clay, thatch, logging industries and a large catalog in the backlog.

**Exit** — both building types use the same transaction code. Show a resource shortage changing the order of work, no site clipping and a clear receipt for every use of labor or timber.

### B5 · Build a temple through the same work system

Consume a public shrine proposal from R or a labeled test fixture. Preserve the historic cairn and access for visitors. Require voluntary labor and real materials. A proposal can be deferred because of food, shelter, missing materials or insufficient supporters. The temple never appears merely because the player cast Rain. Do not deduct power or grant devotion.

**Exit** — compare a completed temple, a skeptical village with no proposal, and a village that builds a home first. Publish the construction history and restart requirements. An integrated religious trigger requires a later approved implementation.

## At each stop

Update your own handoff. Return a short summary, evidence link, branch and tested SHA, one unresolved decision if needed, and a message naming the next eligible B milestone. Never advance by changing another session’s files.
