extends RefCounted
const SEED: int = 950004
const WARMUP_SECONDS: float = 10.0
const DURATIONS: Dictionary = {"A": 60.0, "B": 180.0, "C": 600.0, "D": 60.0}
const FRAME_CAP: int = 120000
const SAMPLE_CAP: int = 640
const TICK_CAP: int = 2000
const INPUT_CAP: int = 128
const HUTS: int = 12
const FENCES: int = 48
const STORAGE: int = 8
const CROPS: int = 256
const RAIN_PARTICLES: int = 512
const SIGN_PARTICLES: int = 48
const SHADOW_CASTERS: int = 64
const LIGHTS: int = 2
static func manifest() -> Dictionary:
	return {"seed": SEED, "authoritative_seed": 910003, "villagers": 40, "objects": 3, "huts": HUTS, "fences": FENCES,
		"storage": STORAGE, "crop_instances": CROPS, "rain_particles": RAIN_PARTICLES, "sign_particles": SIGN_PARTICLES,
		"shadow_casters": SHADOW_CASTERS, "lights": LIGHTS, "shadow_lights": 1, "warmup_seconds": WARMUP_SECONDS,
		"durations_seconds": DURATIONS.duplicate(), "frame_cap": FRAME_CAP, "sample_cap": SAMPLE_CAP, "tick_cap": TICK_CAP, "input_cap": INPUT_CAP,
		"max_fps": 120, "resolution": "1280x900 desktop; physical device native viewport", "renderer": "mobile"}
