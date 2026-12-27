extends Camera2D
## Camera rig for the Phase 1 prototype (T1).
## Frames the attacking half of the field (x ∈ [0, 50 m]): center position
## (25, 0). Uniform zoom fits the 37 m field width plus ~10% margin into
## the viewport height; recomputed when the viewport size changes.
## The parent assembles the rig into the prototype scene — this script only
## lives here.

const Field := preload("res://scripts/rules/field.gd")

func _ready() -> void:
	position = Vector2(Field.FIELD_LENGTH_M / 4.0, 0.0)
	get_viewport().size_changed.connect(_fit_viewport)
	_fit_viewport()

func _fit_viewport() -> void:
	var viewport_height := get_viewport_rect().size.y
	zoom = Vector2.ONE * (viewport_height / (Field.FIELD_WIDTH_M * 1.1))
