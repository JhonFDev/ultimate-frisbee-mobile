extends Camera2D
## Camera rig for the Phase 1 prototype (T1, recentered per owner playtest
## feedback 2026-12-27): frames the WHOLE field centered in the viewport with
## symmetric margins, so the field sits centered and the HUD bands live on the
## grass margins without overlapping. Recomputed on viewport resize.

const Field := preload("res://scripts/rules/field.gd")

func _ready() -> void:
	position = Vector2.ZERO
	get_viewport().size_changed.connect(_fit_viewport)
	_fit_viewport()

func _fit_viewport() -> void:
	var vp := get_viewport_rect().size
	# Fit both dimensions with margins; the smaller zoom wins (whole field visible).
	var zoom_x := vp.x / (Field.FIELD_LENGTH_M * 1.06)
	var zoom_y := vp.y / (Field.FIELD_WIDTH_M * 1.18)
	zoom = Vector2.ONE * minf(zoom_x, zoom_y)