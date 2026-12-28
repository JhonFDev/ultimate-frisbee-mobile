extends RefCounted
## Asserts catch resolution against docs/gdd.md §5: timing tap secures the
## catch; auto-catch has a fumble chance that depends on difficulty.

const CatchLogic := preload("res://scripts/game/catch_logic.gd")
var _h := preload("res://tests/test_harness.gd").new()

func _rolls(difficulty: String, seed_value: int, n := 500) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var fumbles := 0
	var autos := 0
	var secures := 0
	for i in range(n):
		var r: Dictionary = CatchLogic.resolve(difficulty, false, rng)
		match r.reason:
			"secure": secures += 1
			"auto": autos += 1
			"fumble": fumbles += 1
	return {"fumbles": fumbles, "autos": autos, "secures": secures}

func run() -> bool:
	# 1. A tap inside the window always secures, even on hard.
	var secure: Dictionary = CatchLogic.resolve("hard", true, RandomNumberGenerator.new())
	_h.check(secure.caught, "tap in window catches")
	_h.eq(secure.reason, "secure", "tap in window reason is secure")

	# 2. Auto-catch fumbles happen, within a sane band of the 12% normal chance.
	var normal := _rolls("normal", 1234)
	_h.check(normal.fumbles > 0, "normal difficulty fumbles sometimes")
	_h.check(normal.fumbles < 120, "normal fumble count stays below 24%% of 500 (got %d)" % normal.fumbles)
	_h.eq(normal.secures, 0, "auto path never reports secure")

	# 3. Difficulty ordering: easy fumbles more than hard (same sample size).
	var easy := _rolls("easy", 1234)
	var hard := _rolls("hard", 1234)
	_h.check(easy.fumbles > hard.fumbles, "easy fumbles more than hard (%d vs %d)" % [easy.fumbles, hard.fumbles])

	# 4. Unknown difficulty falls back to normal (identical seeded sequence).
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 77
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 77
	var same := true
	for i in range(50):
		var ra: Dictionary = CatchLogic.resolve("potato", false, rng_a)
		var rb: Dictionary = CatchLogic.resolve("normal", false, rng_b)
		if ra.reason != rb.reason:
			same = false
			break
	_h.check(same, "unknown difficulty behaves like normal")

	# 5. Every result is well-formed: valid reason, caught consistent with it,
	# and the auto path really produces non-secure outcomes.
	var rng_c := RandomNumberGenerator.new()
	rng_c.seed = 99
	var valid := true
	var saw_auto_or_fumble := false
	for i in range(200):
		var r: Dictionary = CatchLogic.resolve("normal", false, rng_c)
		if not (r.reason in ["secure", "auto", "fumble"]):
			valid = false
		if r.caught != (r.reason != "fumble"):
			valid = false
		if r.reason != "secure":
			saw_auto_or_fumble = true
	_h.check(valid, "all results well-formed")
	_h.check(saw_auto_or_fumble, "auto path produces auto/fumble outcomes")

	# 6. Determinism: same seed twice gives the same sequence.
	var rng_d := RandomNumberGenerator.new()
	rng_d.seed = 5
	var rng_e := RandomNumberGenerator.new()
	rng_e.seed = 5
	var det := true
	for i in range(100):
		if CatchLogic.resolve("normal", false, rng_d).reason != CatchLogic.resolve("normal", false, rng_e).reason:
			det = false
			break
	_h.check(det, "deterministic with a fixed seed")

	return _h.finish("catch_logic")