extends RefCounted
## Deterministic player-movement step — pure logic, no Node, no rendering
## (docs/gdd.md §11). Touch joystick input is normalized here so
## diagonals can never exceed the axis speed.

const MAX_SPEED := 8.0
const ACCEL := 30.0
const FRICTION := 24.0

class MoveState:
	var pos: Vector2 = Vector2.ZERO
	var vel: Vector2 = Vector2.ZERO

static func step(s: MoveState, input_dir: Vector2, dt: float) -> void:
	var dir := input_dir.normalized() if input_dir.length() > 0.0 else Vector2.ZERO
	if dir != Vector2.ZERO:
		s.vel = s.vel.move_toward(dir * MAX_SPEED, ACCEL * dt)
	else:
		s.vel = s.vel.move_toward(Vector2.ZERO, FRICTION * dt)
	s.pos += s.vel * dt
