class_name DefenderAI
extends Node2D
## Minimal defender AI for the Phase 1 drill (docs/gdd.md §6 v1): chases a
## point chosen by the drill (marking spot between thrower and target, or the
## disc in flight). Movement reuses the pure PlayerMovement model; fairness
## lives in the drill's intercept roll, not in movement speed.

const PlayerMovement := preload("res://scripts/rules/player_movement.gd")

const RADIUS_M := 0.6
const CATCH_RADIUS_M := 1.2

var move := PlayerMovement.MoveState.new()
var body_color := Color(0.95, 0.45, 0.25)

func reset_to(pos: Vector2) -> void:
	move.pos = pos
	move.vel = Vector2.ZERO
	position = pos

func ai_tick(delta: float, point: Vector2) -> void:
	var to := point - move.pos
	var dir := to.normalized() if to.length() > 0.25 else Vector2.ZERO
	PlayerMovement.step(move, dir, delta)
	position = move.pos
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS_M, body_color)
	draw_arc(Vector2.ZERO, RADIUS_M, 0, TAU, 24, Color(1, 1, 1, 0.85), 0.06)