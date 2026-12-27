extends RefCounted
## Asserts field geometry against the WFDF 2025–2028 citations in
## docs/gdd.md §4 (Annotations §2.1; Rules §2.1–2.5).

const Field := preload("res://scripts/rules/field.gd")
var _h := preload("res://tests/test_harness.gd").new()

func run() -> bool:
	# Annotations §2.1 — total field.
	_h.eq(Field.FIELD_LENGTH_M, 100.0, "field length is 100 m")
	_h.eq(Field.FIELD_WIDTH_M, 37.0, "field width is 37 m")

	# Annotations §2.1; Rules §2.1–2.4 — zones.
	_h.eq(Field.END_ZONE_DEPTH_M, 18.0, "end zone depth is 18 m")
	_h.eq(Field.CENTRAL_ZONE_LENGTH_M, 64.0, "central zone is 64 m")
	_h.near(
		Field.CENTRAL_ZONE_LENGTH_M,
		Field.FIELD_LENGTH_M - 2.0 * Field.END_ZONE_DEPTH_M,
		"central zone = length - 2 end zones"
	)

	# Rules §2.5 — brick mark.
	_h.eq(Field.BRICK_MARK_FROM_GOAL_LINE_M, 18.0, "brick mark is 18 m from each goal line")
	_h.near(
		Field.BRICK_MARK_FROM_SIDELINE_M,
		Field.FIELD_WIDTH_M / 2.0,
		"brick mark is midway between the sidelines"
	)

	# Annotations §2.1 — line widths (stylized but proportional).
	_h.eq(Field.MIN_LINE_WIDTH_MM, 75.0, "minimum line width is 75 mm")
	_h.eq(Field.MAX_LINE_WIDTH_MM, 120.0, "maximum line width is 120 mm")
	_h.check(
		Field.MIN_LINE_WIDTH_MM < Field.MAX_LINE_WIDTH_MM,
		"line width range is ordered"
	)

	return _h.finish("field")