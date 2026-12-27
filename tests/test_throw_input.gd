extends RefCounted
## Asserts the swipe-throw parser against gdd.md §5: direction = aim,
## swipe length = power, swipe curvature = spin.

const ThrowInput := preload("res://scripts/rules/throw_input.gd")
var _h := preload("res://tests/test_harness.gd").new()

## Straight horizontal swipe, n samples, step in px.
func _straight(n := 6, step_px := 30.0) -> Array:
	var pts: Array = []
	for i in range(n):
		pts.append(Vector2(100.0 + i * step_px, 300.0))
	return pts

## Arc swipe: heading turns by total_turn_rad across the samples
## (positive = clockwise on screen, y-down; negative = counter-clockwise).
func _arc(total_turn_rad: float, n := 8, step_px := 30.0) -> Array:
	var pts: Array = [Vector2(100.0, 300.0)]
	var heading := 0.0
	var dtheta := total_turn_rad / float(n - 1)
	for i in range(n - 1):
		heading += dtheta
		var last: Vector2 = pts[pts.size() - 1]
		pts.append(last + Vector2(cos(heading), sin(heading)) * step_px)
	return pts

func run() -> bool:
	# 1. Straight swipe: no spin, direction along the swipe.
	var straight := ThrowInput.parse(_straight())
	_h.check(straight.valid, "straight swipe is valid")
	_h.near(straight.spin, 0.0, "straight swipe has no spin", 0.01)
	_h.near(straight.direction.x, 1.0, "straight swipe aims +x", 0.001)
	_h.near(straight.direction.y, 0.0, "straight swipe has no y aim", 0.001)

	# 2. Curvature maps to spin sign (clockwise positive, matching the flight model).
	var cw := ThrowInput.parse(_arc(1.4))
	_h.check(cw.valid, "clockwise arc is valid")
	_h.check(cw.spin > 0.3, "clockwise arc spins positive (got %f)" % cw.spin)
	var ccw := ThrowInput.parse(_arc(-1.4))
	_h.check(ccw.valid, "counter-clockwise arc is valid")
	_h.check(ccw.spin < -0.3, "counter-clockwise arc spins negative (got %f)" % ccw.spin)

	# 3. Power grows with swipe length and caps at MAX_POWER.
	var p_short: float = ThrowInput.parse(_straight(6, 30.0)).power   # 150 px
	var p_long: float = ThrowInput.parse(_straight(6, 60.0)).power    # 300 px -> capped
	_h.check(p_short >= ThrowInput.MIN_POWER, "short swipe power >= MIN_POWER")
	_h.check(p_short < ThrowInput.MAX_POWER, "150 px swipe below max power")
	_h.near(p_long, ThrowInput.MAX_POWER, "long swipe caps at MAX_POWER")
	_h.check(p_long > p_short, "longer swipe means more power")

	# 4. Short swipes and degenerate inputs are invalid (they are taps, not throws).
	_h.check(not ThrowInput.parse(_straight(6, 3.0)).valid, "15 px swipe is invalid (tap)")
	_h.check(not ThrowInput.parse([Vector2(100.0, 300.0)]).valid, "single point is invalid")
	_h.check(not ThrowInput.parse([]).valid, "empty swipe is invalid")

	# 5. Speed stays inside the configured band and grows with power.
	var s_small: float = ThrowInput.parse(_straight(6, 6.0)).speed    # 30 px
	var s_big: float = ThrowInput.parse(_straight(6, 60.0)).speed     # 300 px
	_h.check(s_small >= ThrowInput.SPEED_MIN, "min speed respected")
	_h.check(s_big <= ThrowInput.SPEED_MAX, "max speed respected")
	_h.check(s_big > s_small, "harder swipe throws faster")

	# 6. Direction is normalized (aim is a unit vector).
	_h.near(straight.direction.length(), 1.0, "direction is normalized")

	# 7. Determinism: same input twice gives the same result.
	var a := ThrowInput.parse(_arc(0.9))
	var b := ThrowInput.parse(_arc(0.9))
	_h.near(a.spin, b.spin, "deterministic spin", 0.000001)
	_h.near(a.power, b.power, "deterministic power", 0.000001)
	_h.eq(a.direction, b.direction, "deterministic direction")

	return _h.finish("throw_input")