extends RefCounted
## Asserts match-rule constants against the WFDF 2025–2028 citations in
## docs/gdd.md §4 (Basic Rules; Rules §5.1, §18.1.1.5; Annotations).

const Rules := preload("res://scripts/rules/match_rules.gd")
var _h := preload("res://tests/test_harness.gd").new()

func run() -> bool:
	# Basic Rules — stall count.
	_h.eq(Rules.STALL_COUNT_SECONDS, 10.0, "stall count is 10 seconds")

	# Rules §5.1 — team sizes.
	_h.eq(Rules.TEAM_SIZE_ON_FIELD, 7, "7 players per side on the field")
	_h.eq(Rules.TEAM_MIN_PLAYERS, 5, "minimum 5 players per point")

	# Basic Rules — game length.
	_h.eq(Rules.GOALS_TO_WIN_REGULATION, 15, "regulation: first to 15 goals")
	_h.eq(Rules.GOALS_TO_WIN_QUICK, 7, "quick variant: first to 7 goals")

	# Basic Rules; Annotations — time cap and halftime.
	_h.eq(Rules.TIME_CAP_MINUTES, 100.0, "time cap is 100 minutes")
	_h.eq(Rules.HALFTIME_MINUTES, 7.0, "halftime is 7 minutes at the time cap")

	# Basic Rules; Rules §18.1.1.5 — marking.
	_h.eq(Rules.MARKING_DISTANCE_DISC_DIAMETERS, 1.0, "disc space = one disc diameter")
	_h.eq(Rules.DOUBLE_TEAM_RADIUS_M, 3.0, "double-team violation within 3 m of the thrower")

	# Phase skeleton sanity (transitions land in Phase 2).
	_h.eq(Rules.MatchPhase.keys().size(), 6, "MatchPhase declares 6 states")
	_h.check("PULL" in Rules.MatchPhase, "MatchPhase includes PULL")
	_h.check("MATCH_END" in Rules.MatchPhase, "MatchPhase includes MATCH_END")

	return _h.finish("match_rules")