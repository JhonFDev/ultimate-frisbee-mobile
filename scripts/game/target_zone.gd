class_name TargetZone
extends Node2D
## Receiver target: pulsing circle in the end zone. Phase 1 abstraction of a
## catch point — the full receiver AI lands with the 7v7 loop in Phase 2
## (odd/tasks/phase-1-disc-movement.md, design notes).

const RADIUS_M := 2.5

var _t := 0.0

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var pulse := 1.0 + 0.12 * sin(_t * 4.0)
	draw_arc(Vector2.ZERO, RADIUS_M * pulse, 0, TAU, 40, Color(1.0, 0.9, 0.2, 0.9), 0.14)
	draw_circle(Vector2.ZERO, RADIUS_M * 0.25, Color(1.0, 0.9, 0.2, 0.5))