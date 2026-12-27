class_name JoystickVisual
extends Node2D
## Draws the virtual joystick (docs/gdd.md §5: drag anywhere on the left half)
## in screen space. Attach under a CanvasLayer and point `input_node` at the
## TouchInput router; redraws every frame while active.

var input_node: Node = null

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if input_node == null or not input_node.joystick_active():
		return
	var origin: Vector2 = input_node.joystick_origin()
	var radius: float = input_node.joystick_radius_px()
	var knob: Vector2 = origin + input_node.joystick_vector() * radius
	draw_circle(origin, radius, Color(1, 1, 1, 0.08))
	draw_arc(origin, radius, 0, TAU, 32, Color(1, 1, 1, 0.35), 2.0)
	draw_circle(knob, 22.0, Color(1, 1, 1, 0.45))