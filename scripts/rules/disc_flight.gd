extends RefCounted
## Deterministic disc-flight model — docs/gdd.md §11: "Disc flight is a
## scripted projectile (lift/drag/spin curve), not a rigid body."
## Pure logic: no Node, no rendering, unit-testable headless (docs/gdd.md §11).

const GRAVITY := 9.81
const DEFAULT_SPEED := 18.0
## Quadratic drag: accel = -vel.normalized() * DRAG * speed^2.
## Phase 1 playtest tuning (owner feedback 2026-12-27: flight read a bit slow):
## lower drag keeps the disc faster for longer.
const DRAG := 0.008
## Vertical lift: lift accel = LIFT * horizontal speed (cancels gravity near hover).
## Raised for a flatter, faster glide.
const LIFT := 0.62
## Lateral curve: accel = perp * CURVE * spin * speed, perp = Vector2(-vel.y, vel.x)
## / speed; positive spin curves clockwise on screen (y-down).
## Raised so curved swipes bend visibly (owner: throws felt "muy directo").
const CURVE := 0.30
## Spin decays toward 0 at this rate per second (slower decay = curve lasts longer).
const SPIN_DECAY := 0.20
const THROW_HEIGHT := 1.6
const MIN_HEIGHT := 0.0

class FlightState:
	var pos: Vector2 = Vector2.ZERO
	var vel: Vector2 = Vector2.ZERO
	var height: float = 0.0
	var v_height: float = 0.0
	var spin: float = 0.0
	var time: float = 0.0
	var landed: bool = false

static func make_state(direction: Vector2, speed: float, spin: float) -> FlightState:
	var s := FlightState.new()
	s.pos = Vector2.ZERO
	s.vel = direction.normalized() * speed
	s.height = THROW_HEIGHT
	s.v_height = 0.0
	s.spin = spin
	s.time = 0.0
	s.landed = false
	return s

static func step(s: FlightState, dt: float) -> void:
	if s.landed:
		return
	# Drag + curve applied to the 2D horizontal velocity.
	var speed := s.vel.length()
	if speed > 0.0:
		var drag_accel := -s.vel.normalized() * DRAG * speed * speed
		var perp := Vector2(-s.vel.y, s.vel.x) / speed
		var curve_accel := perp * (CURVE * s.spin * speed)
		s.vel += (drag_accel + curve_accel) * dt
	# Vertical (height) axis — lift accel cancels gravity near hover.
	var speed_h := s.vel.length()
	s.v_height += (LIFT * speed_h - GRAVITY) * dt
	s.height += s.v_height * dt
	if s.height <= MIN_HEIGHT and s.v_height < 0.0:
		s.height = MIN_HEIGHT
		s.landed = true
	s.pos += s.vel * dt
	s.time += dt
	s.spin = move_toward(s.spin, 0.0, SPIN_DECAY * dt)
