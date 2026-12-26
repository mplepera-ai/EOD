# Core infrastructure

Governing documents: 02, 03, 06 and ADR-005/006/020 in `../docs/architecture`.

`ids/id_allocator.gd`: monotonic positive signed 64-bit allocation, with 0 invalid and INT64_MAX reserved as an exhausted-counter sentinel. Exhaustion returns 0 without resetting.

`time/simulation_clock.gd`: checked nonnegative integer advancement, 5-minute ticks, 288 ticks/day and 360 days/year. It takes no delta or wall time.

`rng/named_rng.gd`: independent named Godot RNG objects, seeded by a SHA-256-derived 60-bit seed from world seed and stream name. State and seed are snapshotted separately and restored in that order. Godot is pinned; RNG equivalence across engine upgrades is not promised without regression verification. Cosmetic systems must own a separate RNG service.

Tests A-D, F-H cover these contracts through the production implementations.
