# Test runner

Document 14 controls tests A-M (the dispatch summary and Document 19 shorthand say A-L). The stricter controlling prompt is implemented in full.

`run.gd` is a repository-owned SceneTree runner. It calls production classes and records assertions, required-group results, deterministic continuation, explicit reordered reconstruction, malformed inputs, injected write failures, autosave recovery and repeated save/load measurements. The engine's mandatory root Window is infrastructure; no gameplay Node3D or CanvasItem is created. It tracks node additions and total node count and checks an empty root.

`boundary_scan.gd` rejects `_process`/`_physics_process` overrides and non-RefCounted bases in authoritative source directories. Synthetic violating source proves the detector responds to forbidden callbacks.

`fixtures/fault_save_service.gd` overrides I/O to exercise partial writes, invalid writes, backup replacement failure and primary replacement failure through the real save transaction. `run.ps1` isolates data, checks the build and log, and exits with a failing PowerShell error when verification fails. There are no test-framework dependencies.
