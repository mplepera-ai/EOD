# Application boundary

`bootstrap/world_session.gd` composes domain and event owners behind synchronous mutation methods and detached queries. It is plain RefCounted infrastructure, not a scene or singleton. Documents 02/14 and ADR-004/007/018 govern this boundary. Tests E-J/M call it directly; no gameplay scene is required.
