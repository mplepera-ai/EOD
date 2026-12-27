# Echoes of Divinity — Lean Transfer Protocol v1.1

## Purpose
Preserve the small routine-transfer footprint of v1.0 while restoring exact checkpoint Git-object provenance when the coding agent has access to the canonical repository.

## Routine Codex delivery
Return:
1. complete lean `candidate_source/` (no `.git`);
2. `source.patch` against supplied accepted source;
3. changed-file list;
4. receipt, reports, complete logs and evidence;
5. SHA-256 manifest;
6. **small delta-only Git bundle** when canonical Git is available.

## Delta-only bundle rule
The delta bundle must contain only checkpoint-local commit/new objects and declare the accepted parent as a prerequisite where Git permits. It is not a full-history backup. The full-history repository/bundles remain Tier A archival artifacts held by the chief-developer process.

If a delta-only bundle would unexpectedly become large, do not fall back to embedding full history. Return the lean source/patch and report why the delta bundle could not be kept small.

## Claude review
Claude normally receives the lean candidate/evidence and, when present, the delta-only bundle. Claude verifies the delta object/parent from that small bundle and independently audits source/tests/evidence. Full-history ancestry is not retransferred at every checkpoint.

## Major freezes
At major Code Baseline freezes, produce one fresh archival full-history bundle and frozen baseline package. Routine checkpoint archives are not recursively embedded into later Git history.
