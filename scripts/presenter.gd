extends Node3D

const Rules = preload("res://scripts/rules.gd")
const STEP_SOUNDS := [preload("res://assets/pixelboy_ninja_adventure/step_a.ogg"), preload("res://assets/pixelboy_ninja_adventure/step_b.ogg")]
const LEAP_SOUND := preload("res://assets/pixelboy_ninja_adventure/leap.ogg")
const LAND_SOUND := preload("res://assets/pixelboy_ninja_adventure/land.ogg")
const REJECT_SOUND := preload("res://assets/obsydianx_interface_sfx/reject.ogg")
const CONFIRM_SOUND := preload("res://assets/obsydianx_interface_sfx/confirm.ogg")
# Feel only: none of these change the rules in rules.gd.
const BOB_PER_METER := 1.6
const BOB_DEPTH := 0.05
const FOV_REST := 75.0
const FOV_DASH := 84.0

var rules = Rules.new()
var gaze := 0.2
var bob_phase := 0.0
var land_dip := 0.0
var shake := 0.0
var was_grounded := true
var fall_speed := 0.0
var on_gate := false
var leaving := false
var landings := 0
var footfalls := 0

@onready var walker: CharacterBody3D = $Walker
@onready var gaze_pivot: Node3D = $Walker/GazePivot
@onready var eye: Camera3D = $Walker/GazePivot/GazeEye
@onready var hud: CanvasLayer = $Hud
@onready var gate_mark: MeshInstance3D = $GateMark
var voices := {}

func _ready() -> void:
	if not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.notice("Walk to the yellow strip by the north wall")

func _process(_delta: float) -> void:
	if get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		rules.release_gaze()
	elif not OS.has_feature("web") and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not leaving:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not rules.gaze_accepted(gaze):
		push_error("Gaze amount is outside the accepted range.")
	_pulse_gate()

func _input(event: InputEvent) -> void:
	# Browsers accept pointer lock only during a user gesture.
	if OS.has_feature("web") and not get_tree().paused and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if not rules.gaze_accepted(gaze):
			return
		walker.rotate_y(-event.relative.x * gaze * 0.01)
		# Clamp the pitch value itself. rotate_x past 90 degrees flips the euler read-back on a fast flick.
		var pitch: float = gaze_pivot.rotation.x - event.relative.y * gaze * 0.01
		gaze_pivot.rotation.x = clampf(pitch, deg_to_rad(-80.0), deg_to_rad(80.0))

func _physics_process(delta: float) -> void:
	var wish := Vector2(
		Input.get_action_strength("stride_east") - Input.get_action_strength("stride_west"),
		Input.get_action_strength("stride_south") - Input.get_action_strength("stride_north")
	)
	var dashing := Input.is_key_pressed(KEY_SHIFT)
	var step := rules.planar_step(wish, dashing)
	var facing := walker.global_transform.basis
	var planar := facing * Vector3(step.x, 0, step.y)
	walker.velocity.x = planar.x
	walker.velocity.z = planar.z
	var grounded := walker.is_on_floor()
	if Input.is_action_just_pressed("leap"):
		walker.velocity.y = rules.leap_push(walker.velocity.y, grounded)
		if grounded:
			_play(LEAP_SOUND, -12.0)
		else:
			hud.notice("A leap only starts from the ground", "reject")
	if not grounded:
		walker.velocity.y -= 12.0 * delta
		fall_speed = minf(fall_speed, walker.velocity.y)
	walker.move_and_slide()
	var airborne := not walker.is_on_floor()
	if Input.is_action_pressed("primary") and rules.crouch_height(airborne):
		walker.scale.y = 0.6
	elif not Input.is_action_pressed("primary"):
		walker.scale.y = 1.0
	_check_gate(airborne)
	var speed := Vector2(walker.velocity.x, walker.velocity.z).length()
	_feel(delta, speed, dashing and speed > 0.1, airborne)

func _check_gate(airborne: bool) -> void:
	var near_gate := walker.global_position.z < -8.0
	if near_gate and not on_gate:
		hud.notice("Ramp gate: click or press F while on the ground")
	on_gate = near_gate
	if not Input.is_action_just_pressed("primary") or leaving:
		return
	if not near_gate:
		if airborne:
			_reject("Crouch needs the ground")
		return
	if rules.crouch_height(airborne) and rules.may_ramp(airborne):
		_go("res://scenes/ramp.tscn")
	else:
		_reject("Land first: the ramp gate only opens on the ground")

# Head bob, footsteps, sprint FOV, landing dip and a small shake. Camera only.
func _feel(delta: float, speed: float, dashing: bool, airborne: bool) -> void:
	if not airborne and speed > 0.1:
		var before := int(bob_phase / PI)
		bob_phase += speed * delta * BOB_PER_METER
		if int(bob_phase / PI) != before:
			footfalls += 1
			_play(STEP_SOUNDS[footfalls % 2], -20.0, randf_range(0.9, 1.1))
	else:
		bob_phase = lerpf(bob_phase, roundf(bob_phase / PI) * PI, minf(1.0, delta * 8.0))
	if not airborne and not was_grounded:
		_landed()
	was_grounded = not airborne
	if not airborne:
		fall_speed = 0.0
	land_dip = lerpf(land_dip, 0.0, minf(1.0, delta * 7.0))
	shake = maxf(shake - delta * 2.5, 0.0)
	var depth := BOB_DEPTH * (1.4 if dashing else 1.0)
	eye.position = Vector3(sin(bob_phase) * depth * 0.6, absf(sin(bob_phase)) * depth - depth - land_dip, 0)
	eye.rotation = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake * shake * 0.03
	eye.fov = lerpf(eye.fov, FOV_DASH if dashing else FOV_REST, minf(1.0, delta * 6.0))
	hud.set_pace(speed, dashing)

func _landed() -> void:
	var hit := -fall_speed
	if hit < 2.0:
		return
	landings += 1
	land_dip = clampf(hit * 0.025, 0.05, 0.3)
	shake = clampf(hit * 0.08, 0.2, 0.8)
	_play(LAND_SOUND, -16.0 + minf(hit, 8.0), randf_range(0.9, 1.05))

func _pulse_gate() -> void:
	var mat := gate_mark.mesh.surface_get_material(0) as StandardMaterial3D
	if mat:
		mat.emission_energy_multiplier = 0.5 + 0.4 * sin(Time.get_ticks_msec() * 0.004) + (0.3 if on_gate else 0.0)

func _reject(text: String) -> void:
	hud.notice(text, "reject")
	_play(REJECT_SOUND, -16.0)

# One player per sound, so a footstep never cuts off a landing.
func _play(stream: AudioStream, volume_db: float, pitch := 1.0) -> void:
	if not voices.has(stream):
		voices[stream] = AudioStreamPlayer.new()
		voices[stream].stream = stream
		add_child(voices[stream])
	var voice: AudioStreamPlayer = voices[stream]
	voice.volume_db = volume_db
	voice.pitch_scale = pitch
	voice.play()

func _go(next_path: String) -> void:
	leaving = true
	# This player lives on the root, so the confirm tone keeps playing across the scene change.
	var tone := AudioStreamPlayer.new()
	tone.stream = CONFIRM_SOUND
	tone.volume_db = -12.0
	tone.finished.connect(tone.queue_free)
	get_tree().root.add_child(tone)
	tone.play()
	hud.fade_out(0.15)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await get_tree().create_timer(0.15).timeout
	get_tree().change_scene_to_file(next_path)
