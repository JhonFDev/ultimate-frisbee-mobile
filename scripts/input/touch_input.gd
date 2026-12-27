class_name TouchInput
extends Node
## Input router (docs/gdd.md §5): left half of the screen = virtual joystick
## (touch drag or mouse drag); right half = swipe (throw) or tap (catch-secure).
## Keyboard mirrors movement (WASD/arrows) and the mouse mirrors touch so the
## prototype is testable on desktop. Pure routing: it emits signals and exposes
## joystick state; visuals live in scripts/input/joystick_visual.gd.

signal move_input(dir: Vector2)
signal swipe_started(start: Vector2)
signal swipe_updated(points: Array)
signal swipe_released(points: Array)
signal tap(pos: Vector2)

const JOY_RADIUS_PX := 70.0
const TAP_MAX_MOVE_PX := 14.0
const TAP_MAX_MS := 250

var _joy_active := false
var _joy_id := -1
var _joy_origin := Vector2.ZERO
var _joy_current := Vector2.ZERO

var _swipe_active := false
var _swipe_id := -1
var _swipe_points: Array = []
var _swipe_start_time := 0
var _swipe_start_pos := Vector2.ZERO

var _mouse_down := false
var _kb := Vector2.ZERO

func joystick_active() -> bool:
	return _joy_active

func joystick_origin() -> Vector2:
	return _joy_origin

func joystick_radius_px() -> float:
	return JOY_RADIUS_PX

## Normalized joystick vector (0..1 magnitude), used by the visual and by
## move_input emissions.
func joystick_vector() -> Vector2:
	var v := _joy_current - _joy_origin
	if v.length() > JOY_RADIUS_PX:
		v = v.normalized() * JOY_RADIUS_PX
	return v / JOY_RADIUS_PX

func _unhandled_input(event: InputEvent) -> void:
	var vp_size := get_viewport().get_visible_rect().size
	var half_x := vp_size.x * 0.5

	# Keyboard movement mirror (pressed AND released: _keyboard_dir() reads the
	# live key state, so a release event recomputes the direction correctly).
	if event is InputEventKey and not event.echo:
		_kb = _keyboard_dir()
		move_input.emit(_kb)

	# Touch.
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < half_x and not _joy_active:
				_joy_active = true
				_joy_id = event.index
				_joy_origin = event.position
				_joy_current = event.position
			elif not _swipe_active:
				_swipe_active = true
				_swipe_id = event.index
				_swipe_points = [event.position]
				_swipe_start_time = Time.get_ticks_msec()
				_swipe_start_pos = event.position
				swipe_started.emit(event.position)
		else:
			if _joy_active and event.index == _joy_id:
				_joy_active = false
				move_input.emit(Vector2.ZERO)
			elif _swipe_active and event.index == _swipe_id:
				_swipe_active = false
				_end_gesture(event.position)
	if event is InputEventScreenDrag:
		if _joy_active and event.index == _joy_id:
			_joy_current = event.position
			move_input.emit(joystick_vector())
		elif _swipe_active and event.index == _swipe_id:
			_swipe_points.append(event.position)
			swipe_updated.emit(_swipe_points)

	# Mouse mirror for desktop testing.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_mouse_down = true
			if event.position.x < half_x:
				_joy_active = true
				_joy_origin = event.position
				_joy_current = event.position
			elif not _swipe_active:
				_swipe_active = true
				_swipe_points = [event.position]
				_swipe_start_time = Time.get_ticks_msec()
				_swipe_start_pos = event.position
				swipe_started.emit(event.position)
		else:
			_mouse_down = false
			if _joy_active:
				_joy_active = false
				move_input.emit(Vector2.ZERO)
			elif _swipe_active:
				_swipe_active = false
				_end_gesture(event.position)
	if event is InputEventMouseMotion and _mouse_down:
		if _joy_active:
			_joy_current = event.position
			move_input.emit(joystick_vector())
		elif _swipe_active:
			_swipe_points.append(event.position)
			swipe_updated.emit(_swipe_points)

## A right-half gesture ending is either a tap (catch-secure) or a swipe (throw).
func _end_gesture(end_pos: Vector2) -> void:
	var moved := end_pos.distance_to(_swipe_start_pos)
	var elapsed := Time.get_ticks_msec() - _swipe_start_time
	if moved < TAP_MAX_MOVE_PX and elapsed <= TAP_MAX_MS:
		tap.emit(end_pos)
	else:
		swipe_released.emit(_swipe_points)

func _keyboard_dir() -> Vector2:
	var d := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		d.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		d.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		d.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		d.y += 1.0
	return d