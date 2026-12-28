class_name Athlete
extends Node2D
## One athlete, gray-box style (docs/gdd.md §5, §10): circle + facing tick.
## Movement runs through the pure PlayerMovement model
## (scripts/rules/player_movement.gd) — deterministic, unit-tested.

const PlayerMovement := preload("res://scripts/rules/player_movement.gd")

const RADIUS_M := 0.6
## Distance at which the disc can be caught (docs/gdd.md §5 catch flow).
const CATCH_RADIUS_M := 1.1

var move := PlayerMovement.MoveState.new()
var input_dir := Vector2.ZERO
var facing := Vector2.RIGHT
var has_disc := false
var body_color := Color(0.25, 0.55, 0.95)

func set_move_input(dir: Vector2) -> void:
	input_dir = dir

func _physics_process(delta: float) -> void:
	PlayerMovement.step(move, input_dir, delta)
	if input_dir.length_squared() > 0.0001:
		facing = input_dir.normalized()
	position = move.pos
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS_M, body_color)
	draw_arc(Vector2.ZERO, RADIUS_M, 0, TAU, 24, Color(1, 1, 1, 0.85), 0.06)
	# Facing tick.
	draw_line(Vector2.ZERO, facing * (RADIUS_M + 0.35), Color.WHITE, 0.09)
	# Possession ring while holding the disc.
	if has_disc:
		draw_arc(Vector2.ZERO, RADIUS_M + 0.22, 0, TAU, 24, Color(1.0, 0.85, 0.2, 0.9), 0.07)