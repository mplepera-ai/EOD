# Continue a Codex session

Each session keeps its own `HANDOFF.md` inside its notes directory. F1 keeps its current manifest and instructions. F2 can reference F1 from the foundation folder. Do not commit shared status files from separate branches.

## At start

1. Read the owner's latest instruction, the recorded documentation revision, your session file and the shared agreement. Compare newer instructions with the recorded version. Confirm the same active branch, upstream and worktree. Check inherited or uncommitted work before making edits.
2. Find the last tested commit in the handoff. Verify ancestry and hash the tested paths. Separate a notes-only handoff commit from the tested code commit to avoid a self-referential hash.
3. Resume the first unfinished operation. Reuse evidence only if the exact input source, tools, fixtures and commands still match. Preserve failed attempts. Repeat any interrupted endurance segment in full.
4. For a dependency, record the supplying branch, SHA, file path and expected result. Use a named fixture if absent. A mock passing is not an integration pass.

## Copy this record at each milestone

```text
Session and milestone
Status | working / blocked / ready for review / reviewed
Owner instruction and docs pin
Worktree and branch
Starting parent and tested code SHA
Tested paths or game tree
Local changes still uncommitted
Environment, engine and renderer
Completed deliverables
Commands, inputs, expected result, observed result and exits
Evidence paths and checksums
Failure or first divergence
What remains untested
Dependencies used and stand-ins remaining
Files offered to other sessions and their revision
Owner decision needed, if any
Next exact operation and reproduction command
Next milestone and copy-ready continuation message
```

Keep private saves, credentials and machine-specific secrets out of the record. Commit the handoff separately after a verified code checkpoint. Supply the final branch and handoff commit in chat. If interrupted before a commit, record the local recovery path and do not claim it is on GitHub.

## Handoff review

Use **Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability**. Record evidence or mark each gate pending or outside the task. Report the first unexpected result. A successful automated test does not establish human comprehension. A short prototype review can be narrow. New save authority, migration and integrated game changes need independent review. Only Matthew accepts a checkpoint.
