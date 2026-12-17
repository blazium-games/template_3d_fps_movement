extends Node

# Scripted demo for the preview video. It loads the opener the same way Play
# does, then feeds key and mouse events through Input.parse_input_event, so
# the presenter sees the same input a player would send. Each checkpoint
# prints a CHECK line, and the run ends with "Demo done: ok=N bad=M".
# Record with:
#   blazium --path . res://tools/capture/capture.tscn --write-movie raw.avi --fixed-fps 30 --quit-after 520
# Set DEMO_NO_CAPTIONS=1 to hide the captions and the HUD for a clean frame.

const OPENER := "res://scenes/opener.tscn"

var clock := 0.0
var cursor := 0
var timeline: Array = []
var stage: Node3D
var walker: CharacterBody3D
var caption: Label
var ok_count := 0
var bad_count := 0
var mark := Vector3.ZERO
var look_step := Vector2.ZERO
var look_left := 0
var gate_stop := false
var route: Array = []
var landed_before := 0
var peak := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	caption = Label.new()
	caption.visible = OS.get_environment("DEMO_NO_CAPTIONS") != "1"
	caption.position = Vector2(32, 640)
	caption.add_theme_font_size_override("font_size", 30)
	caption.add_theme_color_override("font_outline_color", Color.BLACK)
	caption.add_theme_constant_override("outline_size", 8)
	layer.add_child(caption)
	_queue_steps()
	_load_opener.call_deferred()

func _load_opener() -> void:
	stage = load(OPENER).instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	walker = stage.get_node("Walker")

func _queue_steps() -> void:
	timeline = [
		[0.2, func(): _say("FPS Movement: a box arena, first person")],
		[0.8, func(): _say("Mouse look"); mark = walker.rotation; _look(Vector2(-12, -4), 20)],
		[1.5, func(): _check("mouse turns the walker", absf(walker.rotation.y - mark.y) > 0.3)],
		[1.5, func(): _look(Vector2(12, 4), 20)],
		[2.3, func(): _look(Vector2(0, -9000), 1)],
		[2.4, func(): _check("fast flick clamps pitch at 80 degrees, no flip", absf(rad_to_deg(stage.get_node("Walker/GazePivot").rotation.x) - 80.0) < 0.5 and absf(stage.get_node("Walker/GazePivot").rotation.z) < 0.01)],
		[2.4, func(): _look(Vector2(0, 698), 1)],
		[2.7, func(): _say("WASD walks"); _key(KEY_D, true)],
		[3.1, func(): _check("walk speed 6.0", absf(_flat_speed() - 6.0) < 0.2)],
		[3.5, func(): _key(KEY_D, false); _key(KEY_S, true)],
		[3.9, func(): _key(KEY_S, false); _key(KEY_A, true)],
		[4.7, func(): _key(KEY_A, false)],
		[4.8, func(): _say("Space leaps"); _key(KEY_SPACE, true)],
		[4.85, func(): _check("leap lifts off the floor", walker.velocity.y > 3.0)],
		[4.9, func(): _key(KEY_SPACE, false)],
		[5.8, func(): _say("Hold F or left click to crouch on the ground"); _key(KEY_F, true)],
		[6.0, func(): _check("grounded crouch shrinks to 0.6", is_equal_approx(walker.scale.y, 0.6))],
		[6.0, func(): _key(KEY_W, true)],
		[6.6, func(): _key(KEY_W, false); _key(KEY_F, false)],
		[6.7, func(): _check("crouch released stands back up", is_equal_approx(walker.scale.y, 1.0))],
		[6.8, func(): _say("Esc pauses"); _key(KEY_ESCAPE, true); _key(KEY_ESCAPE, false)],
		[6.9, func(): _check("Esc pauses the tree", get_tree().paused)],
		[7.6, func(): _key(KEY_ESCAPE, true); _key(KEY_ESCAPE, false)],
		[7.7, func(): _check("Esc resumes", not get_tree().paused)],
		[7.8, func(): _say("Shift sprints: up the ramp, then drop onto the yellow gate strip"); _key(KEY_SHIFT, true); _key(KEY_W, true); _run_route()],
		[8.1, func(): _check("sprint speed 9.6", absf(_flat_speed() - 9.6) < 0.2)],
		[11.0, func(): _check("ramp climbs to the 2 m perch", peak > 2.6)],
		[11.0, func(): _check("drop from the perch lands with a thump", stage.landings > landed_before)],
		[11.0, func(): _check("stopped on the gate strip (z < -8)", walker.global_position.z < -8.0)],
		[11.1, func(): _look(Vector2(-52, 6), 15)],
		[11.8, func(): _say("Airborne: crouch and ramp are rejected"); _key(KEY_SPACE, true)],
		[11.85, func(): _key(KEY_SPACE, false)],
		[12.0, func(): _click(true)],
		[12.1, func(): _check("airborne crouch rejected", not walker.is_on_floor() and is_equal_approx(walker.scale.y, 1.0))],
		[12.15, func(): _check("airborne click did not leave the arena", get_tree().current_scene == stage)],
		[12.2, func(): _click(false)],
		[13.2, func(): _say("Grounded on the strip: click to go to the ramp")],
		[14.0, func(): _click(true)],
		[14.1, func(): _click(false)],
		[14.6, func(): _check("grounded click loads ramp.tscn", get_tree().current_scene != null and get_tree().current_scene.name == "Follow")],
		[14.8, func(): _say("Follow-on scene: scenes/ramp.tscn")],
		[16.4, func(): _finish()],
	]

func _process(delta: float) -> void:
	clock += delta
	if look_left > 0:
		look_left -= 1
		_nudge(look_step)
	if not route.is_empty() and is_instance_valid(walker):
		peak = maxf(peak, walker.global_position.y)
		_steer()
	# Let go of the sprint keys once the walker is on the strip, short of the wall.
	if gate_stop and is_instance_valid(walker) and walker.global_position.z < -8.5:
		gate_stop = false
		route.clear()
		_key(KEY_SHIFT, false)
		_key(KEY_W, false)
	while cursor < timeline.size() and clock >= timeline[cursor][0]:
		timeline[cursor][1].call()
		cursor += 1

# Waypoints: east to the ramp foot, north up the ramp and across the perch, then off its north edge onto the strip.
func _run_route() -> void:
	print("ROUTE start pos=%s" % walker.global_position)
	landed_before = stage.landings
	gate_stop = true
	route = [Vector2(5.5, 0.3), Vector2(7.5, -1.5), Vector2(7.5, -6.5), Vector2(7.5, -9.0)]

# Turns toward the next waypoint with mouse motion, the same input a player sends.
func _steer() -> void:
	var here := Vector2(walker.global_position.x, walker.global_position.z)
	var goal: Vector2 = route[0]
	if here.distance_to(goal) < 1.0 and route.size() > 1:
		route.pop_front()
		goal = route[0]
	var to := goal - here
	var want := atan2(-to.x, -to.y)
	var turn := wrapf(want - walker.rotation.y, -PI, PI)
	_nudge(Vector2(clampf(-turn / 0.002, -150.0, 150.0), 0))

func _say(text: String) -> void:
	caption.text = text
	print("STEP %.1fs %s" % [clock, text])

func _check(label: String, passed: bool) -> void:
	if passed:
		ok_count += 1
	else:
		bad_count += 1
	var where := walker.global_position if is_instance_valid(walker) else Vector3.ZERO
	print("CHECK %s %s pos=%s" % ["ok " if passed else "BAD", label, where])

func _flat_speed() -> float:
	return Vector2(walker.velocity.x, walker.velocity.z).length()

func _key(code: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)

func _click(down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.position = Vector2(640, 360)
	Input.parse_input_event(ev)

# Spreads a mouse move over several frames so the turn reads on video.
func _look(step: Vector2, count: int) -> void:
	if count <= 1:
		_nudge(step)
		return
	look_step = step
	look_left = count

func _nudge(step: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.relative = step
	ev.position = Vector2(640, 360)
	Input.parse_input_event(ev)

func _finish() -> void:
	print("Demo done: ok=%d bad=%d" % [ok_count, bad_count])
	get_tree().quit(bad_count)
