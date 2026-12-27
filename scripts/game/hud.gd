class_name Hud
extends CanvasLayer
## Minimal Phase 1 HUD. Spanish copy (owner decision, gdd.md §12).

var _score: Label
var _message: Label
var _hint: Label

func _ready() -> void:
	_score = _make_label(HORIZONTAL_ALIGNMENT_CENTER)
	_score.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_score.offset_top = 8.0
	_score.offset_bottom = 64.0
	_score.add_theme_font_size_override("font_size", 40)
	add_child(_score)

	_message = _make_label(HORIZONTAL_ALIGNMENT_CENTER)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_message.offset_left = -400.0
	_message.offset_right = 400.0
	_message.offset_top = -150.0
	_message.offset_bottom = -90.0
	_message.add_theme_font_size_override("font_size", 34)
	_message.modulate = Color(1.0, 0.9, 0.3)
	add_child(_message)

	_hint = _make_label(HORIZONTAL_ALIGNMENT_CENTER)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -56.0
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.modulate = Color(1, 1, 1, 0.75)
	add_child(_hint)

func _make_label(align: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

func set_score(n: int) -> void:
	_score.text = "Goles: %d" % n

func set_message(text: String) -> void:
	_message.text = text

func set_hint(text: String) -> void:
	_hint.text = text