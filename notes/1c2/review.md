# 1C review · What a villager can know

## Direct perception and secondhand evidence

In [1C.1](../1c1/implementation.md), an accepted power creates physical records, then an event-time spatial join determines who can see them. The projection exposes only local sensory facts. A witness may wonder about the valley keeper. The caster, numeric soil, health, serial, command and objective causes stay private. A rejected command reaches no witness.

In 1C.2 a witness offers only their own encoded sensory topic and, for crops, its public location. The claim is a new actual event. Its speaker and listener have reciprocal active intentions. The listener observes the **claim**, independently scores explanations and retains the source. A listener cannot repeat this report. A direct witness may also hear another version without losing their own memory.

**Boundary for review** · The social scheduler uses internal IDs to enforce ownership, order, cooldowns and budgets. The spoken projection contains only `report`, `heard_from`, `tone` and optional `place`. Neither the scheduler nor the listener follows a link to retrieve the speaker’s private interpretation. Candidate presence, subject, weights, support, effects and valence use typed perceived content, quality, deterministic tables, the listener’s own familiarity and the public legend. The unchanged Phase 0B scorer uses the listener's traits. A report can support recognition of the provisional legend, never trust or devotion. Nobody learns the caster ID.

The [privacy test](evidence/candidate/stories.txt) runs two genuine showers one tick apart. Different objective water vectors produce equal words, listener inputs and complete normalized score traces. A change to spoken certainty changes the winning interpretation. In the one-shower route, 7 is unsure about the cause while 6 considers a keeper. The latter inference can arise even from a marginal witness’s factual description. This provisional balance merits review.

## Order and bounds

- `game/app/gameplay/starting_island.gd` gives all 40 villagers the same initial social need of 1,800 bps only in this scene. In the control scenario the zero starting need and drift alone favor idle. The unchanged utility selector still decides. No need relief, special actor or player order is added.
- `game/app/bootstrap/world_session.gd` owns one opportunity every 12 ticks, before weather and same-tick commands. `game/simulation/humans/story_exchange.gd` offers a social partner through the existing ActionContext and maintenance pass. Both actors must choose socialize with one another. In 1D replace this call with one invocation from the executor at the same boundary. Do not run two schedulers.
- Eligible participants are living, stationary, in the same nonzero commons and at most 600 cm apart, inclusive. This includes a neighboring place in the five-metre row. The roster is sorted by ID. First refusal advances seven positions each round, coprime with 40. Prefer the newest shareable personal memory, then the nearest free listener, then the lowest listener ID. A speaker needs a direct power memory from a previous tick. Routine crop changes stay local.
- At most two disjoint conversations per tick, one listener per claim, three claims per original occurrence and one hop. No participant can be reused on the same origin. A speaker waits 24 ticks before another story. The ledger supplies these limits without a second mutable counter store.
- Only an accepted pair takes a draw from `human.story_loss`. Even draws give plain wording and odd draws reduce certainty by one step, shown with a question mark. The provisional clarity inputs are 8,200 and 3,200 bps. The topic and place never change. The event stores draw, ordinal within the round, depth and provenance separately from the words. All draws and records publish atomically with the fixed-tick transaction.
- `game/simulation/humans/local_readings.gd` validates either a sight or a report and passes the listener’s own matching experience to the same catalog builder. A report carries no sight flag. No utility, score, tie or belief formula changed.

## Persistence and display

`game/simulation/environment/dry_spell.gd` adds an opt-in stories profile with spell version 4. The only new scheduling data are changed gathering presence frames, keyed by the first applicable cadence tick. This permits replay even after somebody moves. `game/persistence/snapshots/{spell_validation,witness_validation,story_validation}.gd` reconstruct the physical order, participant selection, decision parents, distortion stream, typed perception, catalog, memory and belief links. Failed validation discards the staged world, RNG and ledger. The roster is stable in this 72-tick scenario. Future births or deaths would need event-time availability as well.

The outer schema stays at 3. No historical save gains a story or a new initial need. SaveService retains checksum verification, detached migration and semantic validation, shared integrity signing and atomic replacement. Rain, powers and witnesses slots remain separate. The 1C.1 restart results match across both branches.

`game/preview/stories_travel.{gd,tscn}` inherits the island and presentation pool. `local_witnesses.gd` excludes heard observations from gold glints. `game/presentation/read_models/inspection_view_builder.gd` projects the latest direct power evidence or local crop fallback, plus the latest report. Only completed claim IDs drive bubbles. Refresh and load consume no new stories. Reported light cannot spawn a sign.

## Design disposition

Reviewed the Phase 1 Rev A package, especially 61, 67–70 and 72–75, with Phase 0 event, fixed-point, RNG and persistence rules and Phase 0B utility, meaning, causality and migration contracts. The 0B deferral of transmission is lifted only for the explicit claim path in 67. Document 69 assigns general action execution to 1D. The narrow cadence service here is the checkpoint’s interim owner. The separate legend from 1C.1 preserves the hidden player identity while 68’s broader recognition and sacred response remain deferred. No ADR changing frozen formulas was needed. Full WHY navigation, general relationships, movement, focus construction, worship and the open resume gate remain outside this handoff.
