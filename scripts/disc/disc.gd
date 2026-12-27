class_name DiscFlyer
extends Node2D
## Flying disc (docs/gdd.md §11): the visual layer over the pure DiscFlight
## model — a scripted projectile (lift/drag/spin), not a rigid body.
## Fixed-substep integration keeps the flight stable; the model itself stays
## deterministic and unit-tested (scripts/rules/disc_flight.gd).

const DiscFlight := preload("res://scripts/rules/disc_flight.gd")

const SUBSTEP := 1.0 / 120.0
const TRAIL_MAX := 48
const RADIUS_M := 0.55

var _state: DiscFlight.FlightState = null
var _origin := Vector2.ZERO
var _acc := 0.0
var _spin_angle := 0.0
var _trail: PackedVector2Array = PackedVector2Array()
var launched := false

func launch(from: Vector2, direction: Vector2, speed: float, spin: float) -> void:
	_origin = from
	_state = DiscFlight.make_state(direction, speed, spin)
	_acc = 0.0
	_spin_angle = 0.0
	_trail = PackedVector2Array([from])
	launched = true
	position = from
	queue_redraw()

func is_landed() -> bool:
	return _state != null and _state.landed

func state() -> DiscFlight.FlightState:
	return _state

func reset() -> void:
	_state = null
	launched = false
	_trail = PackedVector2Array()
	position = Vector2.ZERO
	queue_redraw()

func _physics_process(delta: float) -> void:
	if _state == null or _state.landed:
		return
	_acc += delta
	while _acc >= SUBSTEP and not _state.landed:
		DiscFlight.step(_state, SUBSTEP)
		_acc -= SUBSTEP
	position = _origin + _state.pos
	_spin_angle += _state.spin * 12.0 * delta
	_trail.append(position)
	if _trail.size() > TRAIL_MAX:
		_trail.remove_at(0)
	queue_redraw()

func _draw() -> void:
	if _state == null:
		return
	var h := _state.height
	# Shadow: offset grows with altitude (fake top-down depth cue).
	var shadow_off := Vector2(0.10, 0.16) * h * 0.12
	draw_circle(shadow_off, RADIUS_M * 0.92, Color(0, 0, 0, 0.22))
	# Trail: world points converted to this node's local space.
	if _trail.size() > 1:
		var local_trail := PackedVector2Array()
		for p in _trail:
			local_trail.append(p - position)
		draw_polyline(local_trail, Color(1, 1, 1, 0.22), 0.08)
	# Disc body: scale grows slightly with altitude.
	var alt_scale := 1.0 + h * 0.035
	draw_circle(Vector2.ZERO, RADIUS_M * alt_scale, Color(0.96, 0.96, 0.97))
	draw_arc(Vector2.ZERO, RADIUS_M * alt_scale, 0, TAU, 24, Color(0.85, 0.30, 0.25), 0.07)
	# Spin marker line so rotation reads on screen.
	var m := Vector2(cos(_spin_angle), sin(_spin_angle)) * (RADIUS_M * alt_scale * 0.72)
	draw_line(Vector2.ZERO, m, Color(0.85, 0.30, 0.25, 0.85), 0.05)