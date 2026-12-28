extends Node2D
## Phase 1 playtest scene (docs/roadmap.md Phase 1; odd/tasks/phase-1-disc-movement.md T5):
## 1v1 drill on the attacking half — player thrower vs one AI defender.
## The player throws toward a target zone; the defender may intercept; on a
## turnover the AI passes toward the player, who must catch it (tap-secure
## window or auto-catch fumble roll). A catch inside the target scores.
## Full 7v7 rules land in Phase 2.
##
## UI copy is Spanish (owner decision, gdd.md §12). Code/comments in English.

const ThrowInput := preload("res://scripts/rules/throw_input.gd")
const CatchLogic := preload("res://scripts/game/catch_logic.gd")
const CameraRig := preload("res://scripts/field/camera_rig.gd")
const FieldScene := preload("res://scenes/field/field.tscn")

enum Phase { PLAYER_THROW, PLAYER_FLIGHT, AI_PAUSE, AI_FLIGHT, POINT_RESET }

const DIFFICULTY := "normal"
const DEF_INTERCEPT_CHANCE := 0.35
const AI_THROW_SPEED := 16.0
## Target circle radius — widened from 2.5 for an intuitive scoring read
## (owner playtest feedback 2026-12-27: goals happened without clear feedback).
const TARGET_RADIUS_M := 3.0
const AI_PAUSE_S := 0.8
const RESET_S := 1.2

var phase := Phase.PLAYER_THROW
var goals := 0
var rng := RandomNumberGenerator.new()

var player: Athlete
var defender: DefenderAI
var disc: DiscFlyer
var target: TargetZone
var hud: Hud
var input_router: TouchInput
var aim: AimIndicator
var _phase_timer := 0.0
var _last_state_text := ""

# Catch window for the AI's incoming pass: a tap inside the window secures the
# catch; otherwise the auto-catch fumble roll decides (gdd.md §5).
var _catch_open := false
var _catch_t := 0.0
var _catch_tapped := false
var _catch_resolved := true
var _intercept_rolled := true

func _ready() -> void:
	rng.randomize()
	add_child(FieldScene.instantiate())
	var cam := Camera2D.new()
	cam.set_script(CameraRig)
	add_child(cam)
	cam.make_current()

	player = Athlete.new()
	add_child(player)
	defender = DefenderAI.new()
	add_child(defender)
	disc = DiscFlyer.new()
	disc.visible = false
	add_child(disc)
	target = TargetZone.new()
	add_child(target)
	aim = AimIndicator.new()
	player.add_child(aim)

	input_router = TouchInput.new()
	add_child(input_router)
	var joy_layer := CanvasLayer.new()
	add_child(joy_layer)
	var joy := JoystickVisual.new()
	joy.input_node = input_router
	joy_layer.add_child(joy)

	hud = Hud.new()
	add_child(hud)
	hud.set_score(0)
	hud.set_hint("Desliza en la mitad derecha para lanzar al círculo dorado · WASD/flechas para mover")

	input_router.move_input.connect(player.set_move_input)
	input_router.swipe_updated.connect(_on_swipe_updated)
	input_router.swipe_released.connect(_on_swipe_released)
	input_router.tap.connect(_on_tap)

	_start_point()

func _start_point() -> void:
	phase = Phase.PLAYER_THROW
	player.has_disc = true
	player.move.pos = Vector2(rng.randf_range(0.0, 6.0), rng.randf_range(-14.0, 14.0))
	player.move.vel = Vector2.ZERO
	player.position = player.move.pos
	defender.reset_to(Vector2(12.0, 0.0))
	_new_target()
	disc.visible = false
	disc.reset()
	_catch_open = false
	_catch_resolved = true
	_intercept_rolled = true
	hud.set_message("")

func _new_target() -> void:
	target.position = Vector2(rng.randf_range(34.0, 48.0), rng.randf_range(-15.0, 15.0))

func _physics_process(delta: float) -> void:
	_update_state_label()
	match phase:
		Phase.PLAYER_THROW:
			defender.ai_tick(delta, _marking_spot())
		Phase.PLAYER_FLIGHT:
			defender.ai_tick(delta, disc.position)
			_tick_player_flight()
		Phase.AI_PAUSE:
			defender.ai_tick(delta, defender.move.pos)
			_phase_timer -= delta
			if _phase_timer <= 0.0:
				_ai_throw()
		Phase.AI_FLIGHT:
			_tick_ai_flight(delta)
		Phase.POINT_RESET:
			_phase_timer -= delta
			if _phase_timer <= 0.0:
				_start_point()

func _marking_spot() -> Vector2:
	var to_target := target.position - player.position
	if to_target.length() < 0.01:
		return player.position
	return player.position + to_target.normalized() * 3.0

func _tick_player_flight() -> void:
	# Defender interception: one roll per flight, when the disc enters reach.
	if not _intercept_rolled and disc.position.distance_to(defender.position) < defender.CATCH_RADIUS_M:
		_intercept_rolled = true
		if rng.randf() < DEF_INTERCEPT_CHANCE:
			hud.set_message("¡Interceptado! La IA tiene el disco…")
			phase = Phase.AI_PAUSE
			_phase_timer = AI_PAUSE_S
			return
	# Target reached at catchable altitude → goal.
	var st := disc.state()
	if st != null and disc.position.distance_to(target.position) < TARGET_RADIUS_M and st.height < 2.2:
		_on_goal()
		return
	if disc.is_landed():
		hud.set_message("Pase incompleto — recuperas la posesión")
		_to_reset()

func _on_goal() -> void:
	goals += 1
	hud.set_score(goals)
	hud.flash_goal()
	hud.set_message("Punto para ti — el punto se reinicia…")
	_to_reset()

func _to_reset() -> void:
	phase = Phase.POINT_RESET
	_phase_timer = RESET_S

func _ai_throw() -> void:
	# Pass toward a spot ahead of the player (lead by velocity + jitter).
	var lead := player.position + player.move.vel * 0.45 \
		+ Vector2(rng.randf_range(-2.5, 2.5), rng.randf_range(-2.5, 2.5))
	var dir := lead - defender.position
	if dir.length() < 0.01:
		dir = Vector2.RIGHT
	disc.visible = true
	disc.launch(defender.position, dir.normalized(), AI_THROW_SPEED, rng.randf_range(-0.4, 0.4))
	_catch_open = false
	_catch_t = 0.0
	_catch_tapped = false
	_catch_resolved = false
	phase = Phase.AI_FLIGHT
	hud.set_message("¡Atrapa! (toque dentro del radio = asegurar)")

func _tick_ai_flight(delta: float) -> void:
	# Catch window while the disc is in reach.
	if not _catch_resolved:
		var d := disc.position.distance_to(player.position)
		if d < player.CATCH_RADIUS_M:
			if not _catch_open:
				_catch_open = true
				_catch_t = 0.0
				_catch_tapped = false
		elif _catch_open and not _catch_tapped:
			# Disc left reach without a tap → auto-catch roll.
			_resolve_catch(false)
		if _catch_open and not _catch_tapped:
			_catch_t += delta
			if _catch_t >= CatchLogic.CATCH_WINDOW_S:
				_resolve_catch(false)
	# The disc touching the ground ends the point.
	if disc.is_landed():
		if phase == Phase.AI_FLIGHT:
			if not _catch_resolved:
				hud.set_message("Pase incompleto — la IA recupera")
				_catch_resolved = true
				_catch_open = false
			_to_reset()

func _on_tap(_pos: Vector2) -> void:
	if phase == Phase.AI_FLIGHT and _catch_open and not _catch_tapped and not _catch_resolved:
		_catch_tapped = true
		_resolve_catch(true)

func _resolve_catch(tapped: bool) -> void:
	_catch_resolved = true
	_catch_open = false
	var r: Dictionary = CatchLogic.resolve(DIFFICULTY, tapped, rng)
	if r.caught:
		player.has_disc = true
		disc.visible = false
		_new_target()
		hud.set_message("¡Atrapado! Tu posesión")
		phase = Phase.PLAYER_THROW
	else:
		hud.set_message("¡Se cayó! El disco sigue volando…")

func _on_swipe_updated(points: Array) -> void:
	if phase == Phase.PLAYER_THROW and player.has_disc:
		aim.set_aim(ThrowInput.parse(points))

func _on_swipe_released(points: Array) -> void:
	aim.clear_aim()
	if phase != Phase.PLAYER_THROW or not player.has_disc:
		return
	var parsed := ThrowInput.parse(points)
	if not parsed.valid:
		return
	disc.visible = true
	disc.launch(player.position, parsed.direction, parsed.speed, parsed.spin)
	player.has_disc = false
	_intercept_rolled = false
	phase = Phase.PLAYER_FLIGHT

## Turn/possession readout (owner brief): one clear line about who has the
## disc and what the player should do, refreshed on phase change.
func _update_state_label() -> void:
	var text := ""
	match phase:
		Phase.PLAYER_THROW:
			text = "TU TURNO — lanza al círculo dorado" if player.has_disc else "Recupera el disco…"
		Phase.PLAYER_FLIGHT:
			text = "Disco en vuelo…"
		Phase.AI_PAUSE:
			text = "La IA tiene el disco…"
		Phase.AI_FLIGHT:
			text = "¡Atrapa el pase! (toque dentro del radio = asegurar)"
		Phase.POINT_RESET:
			text = "Nuevo punto…"
	if text != _last_state_text:
		_last_state_text = text
		hud.set_state(text)
	# Possession ring on whoever holds the disc.
	defender.has_disc = phase == Phase.AI_PAUSE