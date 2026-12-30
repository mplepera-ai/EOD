# Session 2 | Graphics and animation

[Session map](README.md) · [Read the working agreement first](contracts.md) · [Handoff](handoff.md) · [Integration](integration.md)

Branch `prototype/visual-upgrade`. Start from `7156d5c8ac0216bc169156a94a5b321b247c61db` for a new lane. Resume existing work from its verified handoff. Execute only the milestone dispatched.

**Player outcome.** At normal camera height a player can tell who is working, what they carry and how far the cottage has progressed.

Own `game/prototypes/eod_visual/` and `notes/parallel/graphics/`. Use `res://prototypes/eod_visual/showcase.tscn` for a directly playable Godot scene. Use original or authorized assets and record source, license and editing history. Keep source art separate from imported derivatives. Use no production simulation writes.

### G1 · Compare two looks now

Build a small 3D grove with two villagers, a felled log, water edge, path, stone cairn and half-built home. Capture today's Village Life view for context. Compare two original treatments of the same blockout — warm handcrafted miniature and softly painted natural landscape. Keep positions, player camera, sun direction and time identical. Use one close view and one genuine playing view. Include a slow camera orbit with walking and carrying. Give each villager a clear silhouette. Avoid near-black bodies when facing away from the sun.

**Exit** — one comparison sheet, four labeled images, a 15–30 second clip if supported, scene launch instructions, asset provenance and indicative draw counts. Check 640×360 and 1280×720 at the actual play camera. Ask Matthew to pick a direction or identify a feature from each. Continue interchangeable rigs and graybox work if the choice is pending. Defer mass asset production.

### G2 · Give labor a visible form

Create a reusable rig with idle, walk, loaded walk, chop, lift, carry, lower, hammer, eat and rest. Match foot motion to traveled distance using a fixture track. Hands should meet tool grips and logs. Check bends and load changes at both camera scales. Avoid floating logs, foot skating and final-pose snaps. Animation affects appearance only.

**Exit** — a cycle comparison and short sequence from chopping to delivery. Publish model scale, forward vector, pivot, grip offsets, action names and fallback states. Consume V1 paths if published, otherwise label the scripted path.

### G3 · Let the player see a home rise

Present standing tree, felling, stump, numbered timber pile and delivered materials. Render the common footprint, frame, walls, roof and occupied stages. Separate structural parts from decorations. Use B3 receipts or the example JSON. Hide/show completed work from data alone. A paused or loaded site should look identical without replaying the whole construction animation.

**Exit** — five matched views of the same plot, a progression clip, restored mid-build comparison and a visual list of required access clearances. No stock deduction or worker scheduling in the scene.

### G4 · Upgrade one playable village view

After art direction selection, build a small cohesive environment with varied trees, grass, worn paths, bank edges, shaded water, crop rows and houses. Include a daytime and dusk pass, restrained smoke, wind and a readable Rain effect. Keep pathing and interaction boundaries visible. Use a 40-actor read-only replay and inspect crowds, selection and occlusion. Record frame distributions and material counts as desktop observations.

**Exit** — matched before/after shots, one playable scene, repeated traversal at wide and close zoom, and a keep/rework list. No device certification.

### G5 · Make a sacred site recognizable

Build a family of related cairn, timber shrine, temple construction and completed temple models. Preserve the original stone as the historical center. Show a congregation entrance, gathering space and a quiet version with no worshippers. Use R3/R4 layouts if available or a labeled example. No automatic miracle glow that reveals a character's private belief.

**Exit** — skyline readability at village scale, a reversible stage gallery, construction anchors for B, and an owner review sheet. Prepare a prioritized asset list and budget for later production art.

## At each stop

Update your own handoff. Return a short summary, evidence link, branch and tested SHA, one unresolved decision if needed, and a message naming the next eligible G milestone. Never advance by changing another session’s files.
