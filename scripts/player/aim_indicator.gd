class_name AimIndicator
extends Node2D
## Swipe-throw aim indicator (docs/gdd.md §5): an arrow from the thrower whose
## length encodes power and whose bend encodes spin. Fed with the result of
## ThrowInput.parse() while the swipe is in progress.

var aim := {}

func set_aim(parsed: Dictionary) -> void:
	aim = parsed
	queue_redraw()

func clear_aim() -> void:
	aim = {}
	queue_redraw()

func _draw() -> void:
	if not aim.get("valid", false):
		return
	var dir: Vector2 = aim.direction
	var power: float = aim.power
	var spin: float = aim.spin
	var length_m := 2.0 + power * 6.0
	# Bend direction matches the flight model: positive spin curves clockwise
	# on screen (y-down), i.e. toward dir.rotated(PI/2).
	var bend := dir.rotated(PI / 2.0) * (spin * length_m * 0.30)
	var p0 := Vector2.ZERO
	var p1 := dir * (length_m * 0.5) + bend * 0.5
	var p2 := dir * length_m + bend
	# Glow underlay + brighter main stroke (owner brief: keep the cyan arrow
	# and make it clearly visible).
	var col := Color(0.55, 0.95, 1.0, 0.95)
	draw_polyline(PackedVector2Array([p0, p1, p2]), Color(0.55, 0.95, 1.0, 0.25), 0.34)
	draw_polyline(PackedVector2Array([p0, p1, p2]), col, 0.18)
	# Arrowhead along the final segment.
	var tip_dir := (p2 - p1).normalized()
	var side := tip_dir.rotated(PI / 2.0) * 0.35
	draw_polyline(
		PackedVector2Array([p2 - tip_dir * 0.6 + side, p2, p2 - tip_dir * 0.6 - side]),
		col, 0.16
	)