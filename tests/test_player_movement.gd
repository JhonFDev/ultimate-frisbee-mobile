extends RefCounted
## T2 — deterministic player-movement step (docs/gdd.md §5 controls; pure
## logic, unit-testable headless — docs/gdd.md §11).

const PlayerMovement := preload("res://scripts/rules/player_movement.gd")
const DT := 1.0 / 120.0

var _h := preload("res://tests/test_harness.gd").new()

func _simulate(input_dir: Vector2, seconds: float) -> PlayerMovement.MoveState:
	var s := PlayerMovement.MoveState.new()
	var steps := int(seconds / DT)
	for i in range(steps):
		PlayerMovement.step(s, input_dir, DT)
	return s

func run() -> bool:
	# 1. accelerates from rest along input: vel grows along dir, no perp drift, capped.
	var s1 := PlayerMovement.MoveState.new()
	PlayerMovement.step(s1, Vector2(1.0, 0.0), DT)
	_h.check(s1.vel.dot(Vector2(1.0, 0.0)) > 0.0, "accelerates along input (%f)" % s1.vel.dot(Vector2(1.0, 0.0)))
	_h.near(s1.vel.dot(Vector2(0.0, 1.0)), 0.0, "no perpendicular drift", 0.0001)
	_h.check(s1.vel.length() <= PlayerMovement.MAX_SPEED, "speed never exceeds MAX_SPEED")

	# 2. caps at MAX_SPEED after 5 s of input.
	var s2 := _simulate(Vector2(1.0, 0.0), 5.0)
	_h.near(s2.vel.length(), PlayerMovement.MAX_SPEED, "caps at MAX_SPEED", 0.01)

	# 3. diagonal input (1,1) reaches the same speed as (1,0) after 2 s.
	var axis := _simulate(Vector2(1.0, 0.0), 2.0)
	var diag := _simulate(Vector2(1.0, 1.0), 2.0)
	_h.near(diag.vel.length(), axis.vel.length(), "diagonal reaches axis speed", 0.01)

	# 4. friction: 2 s of input, then 2 s without input → |vel| < 0.01.
	var s3 := _simulate(Vector2(1.0, 0.0), 2.0)
	for i in range(240):
		PlayerMovement.step(s3, Vector2.ZERO, DT)
	_h.check(s3.vel.length() < 0.01, "friction bleeds velocity (%f)" % s3.vel.length())

	# 5. pos moves along the input direction.
	var s5 := _simulate(Vector2(1.0, 1.0).normalized(), 2.0)
	_h.check(s5.pos.length() > 0.0, "pos moves when input is held")
	_h.near(s5.pos.y, s5.pos.x, "pos follows input diagonal (%f vs %f)" % [s5.pos.x, s5.pos.y], 0.01)

	# 6. determinism: identical runs → identical pos/vel.
	var det_a := _simulate(Vector2(1.0, 1.0), 3.0)
	var det_b := _simulate(Vector2(1.0, 1.0), 3.0)
	_h.eq(det_a.pos, det_b.pos, "identical runs → identical pos")
	_h.eq(det_a.vel, det_b.vel, "identical runs → identical vel")

	return _h.finish("player_movement")
