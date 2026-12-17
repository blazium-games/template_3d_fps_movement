extends CanvasLayer

# On-screen layer for the opener: title card, speed line, notice line for
# every rule and reject, crosshair, pause veil, and the fade out to the ramp.
# The presenter calls notice() and set_pace(). Set DEMO_NO_CAPTIONS=1 to hide it.

const FONT := preload("res://assets/font_m5x7/m5x7.ttf")
const BASE := Color("#231C37")
const ACCENT := Color("#AD41DE")
const PAUSE_TONE := preload("res://assets/obsydianx_interface_sfx/pause.ogg")

var notice_label: Label
var pace_label: Label
var veil: ColorRect
var fade: ColorRect
var tone: AudioStreamPlayer
var notice_tween: Tween
var was_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	visible = OS.get_environment("DEMO_NO_CAPTIONS") != "1"
	_build_card()
	pace_label = _label("", 32, Vector2(24, 100))
	notice_label = _label("", 32, Vector2(0, 520))
	notice_label.size = Vector2(1280, 40)
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.modulate.a = 0.0
	var made := _label("Made with Blazium", 16, Vector2(1100, 690))
	made.modulate = Color(1, 1, 1, 0.7)
	_build_crosshair()
	_build_veil()
	fade = ColorRect.new()
	fade.color = Color(BASE, 0.0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	tone = AudioStreamPlayer.new()
	tone.stream = PAUSE_TONE
	tone.volume_db = -14.0
	add_child(tone)

func _process(_delta: float) -> void:
	var paused := get_tree().paused
	if paused != was_paused:
		was_paused = paused
		veil.visible = paused
		tone.play()

# Shows one line in the middle of the screen. kind is "info" or "reject".
func notice(text: String, kind := "info") -> void:
	notice_label.text = text
	notice_label.add_theme_color_override("font_color", Color(1, 0.55, 0.55) if kind == "reject" else Color(1, 0.88, 0.5))
	if notice_tween:
		notice_tween.kill()
	notice_label.modulate.a = 1.0
	notice_label.scale = Vector2(1.06, 1.06)
	notice_label.pivot_offset = notice_label.size * 0.5
	notice_tween = create_tween()
	notice_tween.tween_property(notice_label, "scale", Vector2.ONE, 0.15)
	notice_tween.tween_interval(1.6)
	notice_tween.tween_property(notice_label, "modulate:a", 0.0, 0.5)

func set_pace(speed: float, dashing: bool) -> void:
	pace_label.text = "%.1f m/s%s" % [speed, "  SPRINT" if dashing else ""]

func fade_out(seconds: float) -> void:
	create_tween().tween_property(fade, "color:a", 1.0, seconds)

func _build_card() -> void:
	var panel := ColorRect.new()
	panel.color = Color(BASE, 0.88)
	panel.position = Vector2(16, 16)
	panel.size = Vector2(440, 76)
	add_child(panel)
	var bar := ColorRect.new()
	bar.color = ACCENT
	bar.size = Vector2(6, 76)
	panel.add_child(bar)
	_label("FPS Movement", 32, Vector2(20, 4), panel)
	var keys := _label("WASD walk  Shift sprint  Space leap  F crouch  Esc pause", 16, Vector2(20, 44), panel)
	keys.modulate = Color(1, 1, 1, 0.8)

func _build_crosshair() -> void:
	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.85)
	dot.size = Vector2(4, 4)
	dot.position = Vector2(638, 358)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dot)

func _build_veil() -> void:
	veil = ColorRect.new()
	veil.color = Color(BASE, 0.7)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.visible = false
	add_child(veil)
	var title := _label("Paused", 48, Vector2(0, 300), veil)
	title.size = Vector2(1280, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hint := _label("Esc to resume", 32, Vector2(0, 360), veil)
	hint.size = Vector2(1280, 40)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", ACCENT.lightened(0.3))

func _label(text: String, size_px: int, at: Vector2, parent: Node = null) -> Label:
	var item := Label.new()
	item.text = text
	item.position = at
	item.add_theme_font_override("font", FONT)
	item.add_theme_font_size_override("font_size", size_px)
	item.add_theme_color_override("font_outline_color", BASE)
	item.add_theme_constant_override("outline_size", 6)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent else self).add_child(item)
	return item
