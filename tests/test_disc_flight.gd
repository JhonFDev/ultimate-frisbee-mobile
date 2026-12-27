extends RefCounted
## T2 — deterministic disc-flight model (docs/gdd.md §11: "Disc flight is a
## scripted projectile (lift/drag/spin curve), not a rigid body").

const DiscFlight := preload("res://scripts/rules/disc_flight.gd")
const DT := 1.0 / 120.0
const MAX_TIME := 10.0

var _h := preload("res://tests/test_harness.gd").new()

## Simulate one throw to landing (capped at MAX_TIME) and collect the
## flight record. Direction is normalized for perpendicular offset math.
func _simulate(direction: Vector2, speed: float, spin: float) -> Dictionary:
	var s := DiscFlight.make_state(direction, speed, spin)
	var dir := direction.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var lateral_max := 0.0
	var lateral_end := 0.0
	var prev_speed := s.vel.length()
	var never_increase := true
	var spins: Array[float] = []
	while not s.landed and s.time < MAX_TIME:
		DiscFlight.step(s, DT)
		var v_speed := s.vel.length()
		if v_speed > prev_speed + 1e-6:
			never_increase = false
		prev_speed = v_speed
		lateral_end = s.pos.dot(perp)
		lateral_max = maxf(lateral_max, absf(lateral_end))
		spins.append(absf(s.spin))
	return {
		"s": s,
		"lateral_max": lateral_max,
		"lateral_end": lateral_end,
		"never_increase": never_increase,
		"spins": spins,
		"range": s.pos.length(),
	}

func run() -> bool:
	# 1. zero-spin throw keeps direction: lateral offset stays small until landing.
	var straight := _simulate(Vector2(1.0, 0.0), 18.0, 0.0)
	_h.check(straight.lateral_max < 0.01, "zero-spin keeps direction: max |lateral| %f < 0.01" % straight.lateral_max)

	# 2. spin +1 and -1 land on opposite sides of the initial line.
	var right := _simulate(Vector2(1.0, 0.0), 18.0, 1.0)
	var left := _simulate(Vector2(1.0, 0.0), 18.0, -1.0)
	_h.check(right.lateral_end * left.lateral_end < 0.0, "spin +1/-1 land on opposite sides (%f vs %f)" % [right.lateral_end, left.lateral_end])
	_h.check(absf(right.lateral_end) > 1.0, "spin +1 offset > 1 m (%f)" % right.lateral_end)
	_h.check(absf(left.lateral_end) > 1.0, "spin -1 offset > 1 m (%f)" % left.lateral_end)

	# 3. larger |spin| → larger lateral offset.
	var small := _simulate(Vector2(1.0, 0.0), 18.0, 0.5)
	var large := _simulate(Vector2(1.0, 0.0), 18.0, 1.5)
	_h.check(absf(large.lateral_end) > absf(small.lateral_end), "larger spin → larger offset (%f vs %f)" % [absf(large.lateral_end), absf(small.lateral_end)])

	# 4. speed never increases over the flight.
	_h.check(right.never_increase, "speed never increases over the flight")

	# 5. faster throw → larger range (both zero spin).
	var fast := _simulate(Vector2(1.0, 0.0), 22.0, 0.0)
	var slow := _simulate(Vector2(1.0, 0.0), 14.0, 0.0)
	_h.check(fast.range > slow.range, "speed 22 lands farther than speed 14 (%f vs %f)" % [fast.range, slow.range])

	# 6. determinism: identical runs → identical pos/time/landed.
	var det_a := _simulate(Vector2(1.0, 0.2).normalized(), 18.0, 0.7)
	var det_b := _simulate(Vector2(1.0, 0.2).normalized(), 18.0, 0.7)
	_h.eq(det_a.s.pos, det_b.s.pos, "identical runs → identical pos")
	_h.eq(det_a.s.time, det_b.s.time, "identical runs → identical time")
	_h.eq(det_a.s.landed, det_b.s.landed, "identical runs → identical landed")

	# 7. sanity band: standard throw (18 m/s, spin 0.5) lands within 6 s,
	# 15-60 m, landed, height == 0.
	var standard := _simulate(Vector2(1.0, 0.0), 18.0, 0.5)
	_h.check(standard.s.time <= 6.0, "standard throw lands within 6 s (%f s)" % standard.s.time)
	_h.check(standard.range >= 15.0 and standard.range <= 60.0, "standard throw range %f in [15, 60] m" % standard.range)
	_h.check(standard.s.landed, "standard throw lands")
	_h.eq(standard.s.height, 0.0, "standard throw height == 0")

	# 8. |spin| decays over the flight.
	var last: float = right.spins[right.spins.size() - 1]
	_h.check(absf(right.spins[0]) > absf(last), "|spin| decays over flight (%f → %f)" % [absf(right.spins[0]), absf(last)])

	return _h.finish("disc_flight")
