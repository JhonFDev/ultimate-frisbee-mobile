class_name Hud
extends CanvasLayer
## Minimal Phase 1 HUD. Spanish copy (owner decision, gdd.md §12).
## Layout: score band on top, big goal flash in the center, message band under
## it, FPS readout top-right (helps the 60 fps playtest gate), hint band at the
## bottom — all bands sit on the grass margins around the centered field.

const FLASH_S := 1.0
const PULSE_S := 0.8

var _score: Label
var _state: Label
var _message: Label
var _hint: Label
var _flash: Label
var _fps: Label
var _flash_t := 0.0
var _pulse_t := 0.0
var _fps_t := 0.0

func _ready() -> void:
	_score = _make_label(HORIZONTAL_ALIGNMENT_CENTER)
	_score.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_score.offset_top = 10.0
	_score.offset_bottom = 70.0
	_score.add_theme_font_size_override("font_size", 40)
	add_child(_score)

	# Turn/possession state readout, top-left (owner brief: make the game state
	# clear on screen — whose turn, disc in flight, AI possession, catch ready).
	_state = _make_label(HORIZONTAL_ALIGNMENT_LEFT)
	_state.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_state.offset_left = 16.0
	_state.offset_right = 430.0
	_state.offset_top = 14.0
	_state.offset_bottom = 52.0
	_state.add_theme_font_size_override("font_size", 22)
	_state.modulate = Color(1, 1, 1, 0.85)
	add_child(_state)

	_flash = _make_label(HORIZONTAL_ALIGNMENT_CENTER)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_flash.offset_left = -500.0
	_flash.offset_right = 500.0
	_flash.offset_top = -230.0
	_flash.offset_bottom = -130.0
	_flash.add_theme_font_size_override("font_size", 84)
	_flash.modulate = Color(1.0, 0.85, 0.2)
	_flash.visible = false
	add_child(_flash)

	_message = _make_label(HORIZONTAL_ALIGNMENT_CENTER)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_message.offset_left = -420.0
	_message.offset_right = 420.0
	_message.offset_top = -80.0
	_message.offset_bottom = -20.0
	_message.add_theme_font_size_override("font_size", 30)
	_message.modulate = Color(1.0, 0.95, 0.6)
	add_child(_message)

	_fps = _make_label(HORIZONTAL_ALIGNMENT_RIGHT)
	_fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_fps.offset_left = -160.0
	_fps.offset_right = -12.0
	_fps.offset_top = 12.0
	_fps.offset_bottom = 44.0
	_fps.add_theme_font_size_override("font_size", 20)
	_fps.modulate = Color(1, 1, 1, 0.6)
	add_child(_fps)

	_hint = _make_label(HORIZONTAL_ALIGNMENT_CENTER)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -64.0
	_hint.offset_bottom = -10.0
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.modulate = Color(1, 1, 1, 0.8)
	add_child(_hint)

func _process(delta: float) -> void:
	# FPS readout, refreshed twice per second (playtest gate helper).
	_fps_t += delta
	if _fps_t >= 0.5:
		_fps_t = 0.0
		_fps.text = "%d fps" % roundi(Engine.get_frames_per_second())
	if _flash.visible:
		_flash_t -= delta
		if _flash_t <= 0.0:
			_flash.visible = false
	if _pulse_t > 0.0:
		_pulse_t -= delta
		_score.modulate = Color(1.0, 0.85, 0.2) if fmod(_pulse_t, 0.4) > 0.2 else Color.WHITE
		if _pulse_t <= 0.0:
			_score.modulate = Color.WHITE

func _make_label(align: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

func set_score(n: int) -> void:
	_score.text = "Goles: %d" % n

func set_state(text: String) -> void:
	_state.text = text

## Big immediate goal confirmation (owner playtest feedback 2026-12-27:
## scoring happened without clear visual feedback).
func flash_goal() -> void:
	_flash.text = "¡GOL!"
	_flash.visible = true
	_flash_t = FLASH_S
	_pulse_t = PULSE_S

func set_message(text: String) -> void:
	_message.text = text

func set_hint(text: String) -> void:
	_hint.text = text