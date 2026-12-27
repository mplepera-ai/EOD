# Echoes of Divinity — Lean Transfer Protocol v1.0

## Purpose

Prevent repository/audit artifacts from growing geometrically as Phase 1 and later checkpoints accumulate.

## Root cause

The repository history currently contains large archival binaries, especially `docs/baselines/*/dispatch.zip`. Each new full-history Git bundle necessarily carries all earlier committed blobs. Candidate ZIPs have also embedded full-history bundles while the repository itself already contains earlier dispatch ZIPs, creating repeated copies of the same historical material.

The Phase 1A.2 example demonstrates the problem:

- full candidate ZIP: ~485 MB;
- full-history bundle: ~184 MB;
- current Phase 1A.2 `dispatch.zip`: ~151 MB;
- prior Phase 1A.1 `dispatch.zip`: ~103 MB;
- actual working source tree excluding `.git` and nested dispatch archives: ~3 MB.

## Governing rule

**Archival completeness and routine transfer are different products.**

Full-history archives exist for milestone retention. Routine Codex/Claude handoffs carry only the current source and the delta/evidence needed for the requested checkpoint.

## Artifact tiers

### Tier A — Canonical archival repository

Keep locally and/or in a private Git remote.

Contains:

- full Git history and accepted tags;
- frozen baseline packages;
- full candidate archives when a milestone requires them;
- original dispatch archives if preservation is desired.

Do not upload Tier A for every checkpoint.

Create a new full-history bundle only at major baseline freezes or disaster-recovery milestones, not for every implementation checkpoint.

### Tier B — Lean source snapshot

Use when a tool needs the complete current codebase but not all Git history.

Include:

- current production source;
- current tests/fixtures;
- current architecture/design docs required to interpret the code;
- current checkpoint evidence;
- current rendered evidence where relevant;
- a SHA-256 manifest;
- a provenance note naming the canonical commit and hashes of the omitted archival artifacts.

Exclude:

- `.git/`;
- `*.bundle`;
- candidate/frozen ZIPs;
- `docs/baselines/*/dispatch.zip`;
- redundant historical source-diff copies unless specifically needed.

Target size: normally under 5–10 MB.

### Tier C — Delta/audit package

Preferred routine handoff once a reviewer/tool already has the accepted parent source.

Include only:

- delivery receipt;
- exact parent/candidate commit IDs;
- changed production/test files or a text patch;
- changed-file list;
- implementation report;
- normal and clean-export test logs or concise logs plus checksums;
- relevant screenshot(s);
- chief-developer review and audit prompt;
- hashes/pointers for the canonical full artifacts.

Target size: normally under 1–3 MB.

## Git policy from the next checkpoint forward

Do **not** commit new `dispatch.zip`, `.bundle`, candidate ZIP, frozen-baseline ZIP, or other large archive blobs into the source repository.

Instead commit a small text record such as `dispatch-manifest.md` containing:

- dispatch name/version;
- SHA-256;
- byte size;
- governing document IDs;
- accepted parent commit;
- storage location/pointer if applicable.

Keep the actual dispatch archive outside Git in the project's archival storage.

Small evidence files such as text logs, reports and ~100 KB screenshots may remain tracked when useful.

## Do not rewrite accepted Git history merely to shrink it

The existing accepted history contains large blobs. Removing them from the current tree will not shrink old Git objects, and rewriting accepted commits/tags would destroy the provenance chain already established.

Therefore:

- preserve existing accepted history;
- stop adding large archival blobs now;
- stop transferring full history for routine reviews;
- use Tier B/C packages going forward.

A separate compact repository can be created in the future only through an explicit migration/baseline decision, not an opportunistic history rewrite.

## Recommended Codex workflow

1. Codex starts from the accepted parent source/repository already seeded once.
2. Give it a small checkpoint dispatch, not the full frozen-history package.
3. Codex returns:
   - candidate commit hash;
   - delivery receipt;
   - changed files/text patch;
   - evidence/logs;
   - optional lean source snapshot if the receiving system cannot reuse the existing repo.
4. Do not request a new full-history bundle at every checkpoint.
5. Produce a full archival bundle only when a new major Code Baseline is frozen.

## Recommended Claude workflow

### Best option: Claude Code has access to the canonical Git repository

Provide only:

- candidate commit hash;
- accepted parent hash;
- audit prompt;
- evidence directory path.

Claude independently checks out/diffs the commits. No repository upload is needed.

### If Claude must receive uploaded files

Upload a Tier B lean review ZIP. It should contain the complete current source but omit `.git` and nested archives.

In that mode:

- chief-developer retains responsibility for full-history lineage verification against Tier A;
- Claude independently audits code/content, manifests, evidence and scope from the lean snapshot;
- the audit report should state that full Git-object provenance was not re-derived from an uploaded full-history bundle.

If the reviewer already has the accepted parent source, use Tier C instead.

## Recommended acceptance artifacts

At each sub-checkpoint acceptance, preserve:

- acceptance record;
- accepted commit hash/tag;
- receipt;
- final audit report;
- compact current-source manifest;
- small evidence files.

Do not nest the complete previous acceptance archive inside the next acceptance archive.

At major Code Baseline freezes, create the comprehensive archival bundle once.

## Immediate Phase 1A.2 use

Use `Echoes_of_Divinity_Phase1A2_Lean_Review.zip` for Claude upload instead of the 485 MB candidate ZIP plus 184 MB bundle.

The lean package contains the complete current source tree required for a content/architecture audit, current Phase 1A.2 evidence, the chief review/audit prompt, governing Phase 1A.2 documents and a provenance manifest, while omitting `.git` and recursively embedded dispatch/source-diff archives.
