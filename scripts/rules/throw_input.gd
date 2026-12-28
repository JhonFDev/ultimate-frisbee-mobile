extends RefCounted
## Pure swipe-throw parser (docs/gdd.md §5): direction = aim,
## swipe length = power, swipe curvature = spin.
## Deterministic pure logic — no Node, unit-testable headless (docs/gdd.md §11).

## Swipes shorter than this (screen px) are taps, not throws.
const MIN_SWIPE_PX := 24.0
## Swipes at least this long (screen px) reach full power.
const MAX_SWIPE_PX := 260.0
## Power range mapped from swipe length.
## Phase 1 playtest tuning (owner feedback 2026-12-27: faster pace): higher
## floor power and a faster speed band.
const MIN_POWER := 0.42
const MAX_POWER := 1.0
## Throw speed in m/s mapped from power.
const SPEED_MIN := 12.0
const SPEED_MAX := 31.0
## Accumulated signed turning (radians) that maps to full spin.
const FULL_TURN_RAD := 1.2

static func invalid() -> Dictionary:
	return {"valid": false, "direction": Vector2.ZERO, "power": 0.0, "spin": 0.0, "speed": 0.0}

## points: ordered swipe samples in screen pixels (oldest first).
## screen_size is accepted for future calibration; the geometry itself is
## resolution-independent (pixels).
static func parse(points: Array, _screen_size := Vector2(1280, 720)) -> Dictionary:
	if points.size() < 2:
		return invalid()
	var start: Vector2 = points[0]
	var end: Vector2 = points[points.size() - 1]
	var delta := end - start
	var length := delta.length()
	if length < MIN_SWIPE_PX:
		return invalid()
	var direction := delta / length
	var t := clampf((length - MIN_SWIPE_PX) / (MAX_SWIPE_PX - MIN_SWIPE_PX), 0.0, 1.0)
	var power := lerpf(MIN_POWER, MAX_POWER, t)
	var speed := lerpf(SPEED_MIN, SPEED_MAX, t)
	# Spin: accumulate the signed turning between consecutive segments.
	# In y-down screen coords a clockwise turn (cross > 0) is a right bend and
	# maps to positive spin — the same sign convention the flight model uses
	# ("positive spin curves clockwise on screen", scripts/rules/disc_flight.gd).
	var turn := 0.0
	for i in range(1, points.size() - 1):
		var a: Vector2 = points[i] - points[i - 1]
		var b: Vector2 = points[i + 1] - points[i]
		if a.length() > 0.001 and b.length() > 0.001:
			turn += a.cross(b) / (a.length() * b.length())
	var spin := clampf(turn / FULL_TURN_RAD, -1.0, 1.0)
	return {"valid": true, "direction": direction, "power": power, "spin": spin, "speed": speed}