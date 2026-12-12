extends Node3D

const FIELD_LENGTH := 30.0
const FIELD_WIDTH := 20.0
const BALL_START := Vector3(0.0, 0.22, 5.0)

var ball: RigidBody3D
var left_controller: XRController3D
var right_controller: XRController3D
var previous_left := Vector3.ZERO
var previous_right := Vector3.ZERO
var score := 0
var score_label: Label3D
var xr_active := false

func _ready() -> void:
	_setup_xr()
	_build_stadium()
	_build_player_rig()
	_build_ball()
	_build_scoreboard()

func _setup_xr() -> void:
	var xr := XRServer.find_interface("OpenXR")
	if xr and xr.is_initialized() == false:
		xr_active = xr.initialize()
		if xr_active:
			get_viewport().use_xr = true
			print("One Touch: OpenXR started")
		else:
			push_warning("OpenXR did not initialise. Running in desktop preview mode.")
	elif xr:
		xr_active = true
		get_viewport().use_xr = true

func _build_stadium() -> void:
	var grass := _box_body("Pitch", Vector3(FIELD_WIDTH, 0.2, FIELD_LENGTH), Vector3(0, -0.12, 0), Color(0.08, 0.34, 0.13))
	_add_box_visual(grass, Vector3(FIELD_WIDTH, 0.2, FIELD_LENGTH), Color(0.08, 0.34, 0.13))
	_add_pitch_line(Vector3(0, 0.0, 0), Vector3(FIELD_WIDTH, 0.025, 0.045))
	_add_pitch_line(Vector3(0, 0.0, -FIELD_LENGTH / 2.0), Vector3(FIELD_WIDTH, 0.025, 0.045))
	_add_pitch_line(Vector3(0, 0.0, FIELD_LENGTH / 2.0), Vector3(FIELD_WIDTH, 0.025, 0.045))
	_add_pitch_line(Vector3(-FIELD_WIDTH / 2.0, 0.0, 0), Vector3(0.045, 0.025, FIELD_LENGTH))
	_add_pitch_line(Vector3(FIELD_WIDTH / 2.0, 0.0, 0), Vector3(0.045, 0.025, FIELD_LENGTH))
	_add_pitch_line(Vector3(0, 0.0, 0), Vector3(0.045, 0.025, FIELD_LENGTH))
	_build_goal(Vector3(0, 0, -FIELD_LENGTH / 2.0 + 0.65))
	_build_goal(Vector3(0, 0, FIELD_LENGTH / 2.0 - 0.65))
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.85)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_goal(center: Vector3) -> void:
	var depth := 0.12
	var post_height := 2.4
	var width := 7.3
	var frame_color := Color(0.94, 0.95, 0.9)
	for x in [-width / 2.0, width / 2.0]:
		var post := _box_body("GoalPost", Vector3(depth, post_height, depth), center + Vector3(x, post_height / 2.0, 0), frame_color)
		_add_box_visual(post, Vector3(depth, post_height, depth), frame_color)
	var bar := _box_body("Crossbar", Vector3(width + depth, depth, depth), center + Vector3(0, post_height, 0), frame_color)
	_add_box_visual(bar, Vector3(width + depth, depth, depth), frame_color)
	var back := _box_body("GoalBackStop", Vector3(width, post_height, 0.12), center + Vector3(0, post_height / 2.0, -1.5 if center.z < 0 else 1.5), Color(0.8, 0.85, 0.8, 0.25))
	_add_box_visual(back, Vector3(width, post_height, 0.12), Color(0.8, 0.85, 0.8, 0.25))

func _build_player_rig() -> void:
	var origin := XROrigin3D.new()
	origin.name = "XROrigin3D"
	origin.position = Vector3(0, 0, 9)
	add_child(origin)
	var camera := XRCamera3D.new()
	camera.name = "XRCamera3D"
	origin.add_child(camera)
	left_controller = _make_controller(origin, "LeftFootController", &"left_hand", Color(0.15, 0.35, 0.95))
	right_controller = _make_controller(origin, "RightFootController", &"right_hand", Color(0.95, 0.22, 0.12))
	if not xr_active:
		var preview_camera := Camera3D.new()
		preview_camera.position = Vector3(0, 2.0, 13)
		preview_camera.rotation_degrees = Vector3(-8, 0, 0)
		origin.add_child(preview_camera)
		preview_camera.current = true

func _make_controller(parent: Node3D, node_name: String, hand: StringName, tint: Color) -> XRController3D:
	var controller := XRController3D.new()
	controller.name = node_name
	controller.tracker = hand
	controller.pose = &"default_pose"
	parent.add_child(controller)
	var boot := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.28, 0.16, 0.42)
	boot.mesh = mesh
	boot.position = Vector3(0, -0.08, -0.12)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	boot.material_override = mat
	controller.add_child(boot)
	return controller

func _build_ball() -> void:
	ball = RigidBody3D.new()
	ball.name = "Football"
	ball.position = BALL_START
	ball.mass = 0.43
	ball.linear_damp = 0.12
	ball.angular_damp = 0.08
	ball.continuous_cd = true
	var shape := SphereShape3D.new()
	shape.radius = 0.11
	var collision := CollisionShape3D.new()
	collision.shape = shape
	ball.add_child(collision)
	var visual := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.11
	sphere.height = 0.22
	visual.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.96, 0.96, 0.91)
	mat.roughness = 0.38
	visual.material_override = mat
	ball.add_child(visual)
	add_child(ball)
	var physics := PhysicsMaterial.new()
	physics.bounce = 0.48
	physics.friction = 0.55
	ball.physics_material_override = physics

func _build_scoreboard() -> void:
	score_label = Label3D.new()
	score_label.text = "ONE TOUCH  |  TRAINING\nGOALS: 0\nMove your controllers to kick"
	score_label.position = Vector3(0, 3.2, 6.5)
	score_label.font_size = 48
	score_label.pixel_size = 0.003
	score_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(score_label)

func _physics_process(_delta: float) -> void:
	if ball == null:
		return
	_kick_from_controller(left_controller, previous_left)
	_kick_from_controller(right_controller, previous_right)
	if left_controller:
		previous_left = left_controller.global_position
	if right_controller:
		previous_right = right_controller.global_position
	if ball.position.y < -3.0:
		_reset_ball()
	if absf(ball.position.z) > FIELD_LENGTH / 2.0 - 0.65 and absf(ball.position.x) < 3.65 and ball.position.y < 2.5:
		if ball.linear_velocity.length() > 0.5:
			score += 1
			score_label.text = "ONE TOUCH  |  TRAINING\nGOALS: %d\nNice finish!" % score
			_reset_ball()

func _kick_from_controller(controller: XRController3D, previous: Vector3) -> void:
	if controller == null or previous == Vector3.ZERO:
		return
	var current := controller.global_position
	var velocity := (current - previous) / maxf(get_physics_process_delta_time(), 0.001)
	var offset := ball.global_position - current
	if offset.length() < 0.42 and velocity.length() > 1.1:
		var direction := velocity.normalized()
		var impulse := direction * clampf(velocity.length() * 0.32, 1.0, 6.5)
		impulse.y = maxf(impulse.y, 0.35)
		ball.apply_central_impulse(impulse)

func _reset_ball() -> void:
	ball.global_position = BALL_START
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO

func _box_body(node_name: String, size: Vector3, at: Vector3, tint: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _add_box_visual(parent: Node3D, size: Vector3, tint: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.82
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

func _add_pitch_line(at: Vector3, size: Vector3) -> void:
	var line := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	line.mesh = mesh
	line.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.88, 0.92, 0.82)
	line.material_override = mat
	add_child(line)
