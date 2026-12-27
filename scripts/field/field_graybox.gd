extends Node2D
## Gray-box field for the Phase 1 prototype — docs/gdd.md §12 (art direction)
## with high-contrast markings (docs/gdd.md §10: vibrant, readable top-down).
## Geometry is computed from scripts/rules/field.gd constants — no hardcoded
## lengths. Origin: field center; +x toward the attacked end zone.
## 1 Godot unit = 1 meter; y is down (screen space).

const Field := preload("res://scripts/rules/field.gd")

## Stylized line width — 75 mm is the WFDF minimum (not 75 mm exactly; the
## stylized ~0.12 m line stands in for the 75–120 mm rule note in field.gd).
const LINE_WIDTH_M := Field.MAX_LINE_WIDTH_MM / 1000.0

const GRASS_COLOR := Color(0.22, 0.48, 0.26)
const END_ZONE_COLOR := Color(0.16, 0.38, 0.20)
const LINE_COLOR := Color(0.94, 0.94, 0.86)
const GOAL_LINE_COLOR := Color(1.00, 0.86, 0.20)
const TICK_COLOR := Color(0.95, 0.95, 0.80)

func _draw() -> void:
	var half_length := Field.FIELD_LENGTH_M / 2.0
	var half_width := Field.FIELD_WIDTH_M / 2.0
	var goal_line_x := half_length - Field.END_ZONE_DEPTH_M
	var brick_x := goal_line_x - Field.BRICK_MARK_FROM_GOAL_LINE_M
	var x0 := -half_length
	var x1 := half_length
	var y0 := -half_width
	var y1 := half_width

	# Grass field — full-length rect.
	draw_rect(Rect2(x0, y0, Field.FIELD_LENGTH_M, Field.FIELD_WIDTH_M), GRASS_COLOR, true)
	# End zones — slightly darker, inset at the far ends.
	draw_rect(Rect2(goal_line_x, y0, Field.END_ZONE_DEPTH_M, Field.FIELD_WIDTH_M), END_ZONE_COLOR, true)
	draw_rect(Rect2(x0, y0, Field.END_ZONE_DEPTH_M, Field.FIELD_WIDTH_M), END_ZONE_COLOR, true)
	# Perimeter lines.
	draw_line(Vector2(x0, y0), Vector2(x1, y0), LINE_COLOR, LINE_WIDTH_M)
	draw_line(Vector2(x0, y1), Vector2(x1, y1), LINE_COLOR, LINE_WIDTH_M)
	draw_line(Vector2(x0, y0), Vector2(x0, y1), LINE_COLOR, LINE_WIDTH_M)
	draw_line(Vector2(x1, y0), Vector2(x1, y1), LINE_COLOR, LINE_WIDTH_M)
	# Goal lines at x = ±(length/2 - end zone depth).
	draw_line(Vector2(goal_line_x, y0), Vector2(goal_line_x, y1), GOAL_LINE_COLOR, LINE_WIDTH_M)
	draw_line(Vector2(-goal_line_x, y0), Vector2(-goal_line_x, y1), GOAL_LINE_COLOR, LINE_WIDTH_M)
	# Brick-mark ticks at x = ±(goal_line_x - brick mark), midway between the sidelines.
	var tick_half := 1.5
	draw_line(Vector2(brick_x, -tick_half), Vector2(brick_x, tick_half), TICK_COLOR, LINE_WIDTH_M)
	draw_line(Vector2(-brick_x, -tick_half), Vector2(-brick_x, tick_half), TICK_COLOR, LINE_WIDTH_M)
