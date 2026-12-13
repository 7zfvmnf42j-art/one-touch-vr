extends Node3D

const FIELD_LENGTH := 30.0
const FIELD_WIDTH := 20.0
const BALL_START := Vector3(0.0, 0.09, 5.0)
const MOVE_SPEED := 2.8
const TURN_SPEED := 1.7
const SHOP_ITEMS := ["Default Kit", "Blue Home Kit", "Red Away Kit", "Black Boots", "White Boots", "Blue Boots", "Captain Armband", "Classic Match Ball", "Neon Volt Ball", "Gold Pro Ball", "Street Black Ball", "Red Boots", "Gold Boots", "Stadium: Day", "Stadium: Night", "Stadium: Sunset", "MODE: Free Training", "MODE: 60s Shootout", "MODE: Keeper Practice", "MODE: Reset Match", "START 3-MINUTE MATCH"]

var ball: RigidBody3D
var ball_visual: MeshInstance3D
var pitch_material: StandardMaterial3D
var stand_materials: Array[StandardMaterial3D] = []
var stadium_environment: Environment
var stadium_sun: DirectionalLight3D
var left_controller: XRController3D
var right_controller: XRController3D
var previous_left := Vector3.ZERO
var previous_right := Vector3.ZERO
var left_kick_cooldown := 0.0
var right_kick_cooldown := 0.0
var score := 0
var opponent_score := 0
var match_active := true
var goal_cooldown := 0.0
var opponent_kick_cooldown := 0.0
var previous_ball_position := BALL_START
var match_time := 180.0
var game_mode := 0
var shots_taken := 0
var shots_on_target := 0
var saves_made := 0
var goalkeeper: AnimatableBody3D
var opponent: CharacterBody3D



var score_label: Label3D
var xr_active := false
var xr_origin: XROrigin3D
var xr_camera: XRCamera3D
var avatar_root: Node3D
var avatar_torso: MeshInstance3D
var avatar_head: MeshInstance3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var left_foot_visual: MeshInstance3D
var right_foot_visual: MeshInstance3D
var vr_menu: Node3D
var menu_label: Label3D
var menu_open := false
var selected_item := 0
var menu_was_pressed := false
var trigger_was_pressed := false
var last_move := Vector2.ZERO
var gait_phase := 0.0
var gait_amount := 0.0
var previous_player_world_position := Vector3.ZERO
var has_previous_player_position := false
var menu_nav_cooldown := 0.0
var shop_preview_torso: MeshInstance3D
var equipped_item := 0
var creator_open := false
var creator_selected := 0
var creator_status := "AI connection not configured yet"
const CREATOR_TYPES := ["KIT DESIGNER", "CLUB BADGE DESIGNER", "STADIUM BUILDER"]

func _ready() -> void:
	_setup_xr()
	_build_stadium()
	_build_player_rig()
	_build_ball()
	_build_goalkeeper()
	_build_opponent()
	_build_scoreboard()
	_build_vr_menu()
	# Force the avatar, starting kit and menu into their initial spawned state.
	if avatar_root:
		avatar_root.visible = true
	_update_avatar_attachment()
	_apply_selected_item()
	# Start directly in the football match; the shop is optional, not the launch screen.
	menu_open = false
	if vr_menu:
		vr_menu.visible = false
	if score_label:
		score_label.text = "ONE TOUCH  |  MATCH\nYOU  0 - 0  OPPONENT\n03:00  |  Move: left stick\nKick: swing either foot with trigger"

func _setup_xr() -> void:
	var xr := XRServer.find_interface("OpenXR")
	if xr and not xr.is_initialized():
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
	# Penalty areas and six-yard boxes at both ends.
	for goal_direction in [-1.0, 1.0]:
		_add_pitch_line(Vector3(0.0, 0.0, goal_direction * 10.5), Vector3(10.0, 0.025, 0.045))
		for side in [-1.0, 1.0]:
			_add_pitch_line(Vector3(side * 5.0, 0.0, goal_direction * 12.75), Vector3(0.045, 0.025, 4.5))
		_add_pitch_line(Vector3(0.0, 0.0, goal_direction * 13.1), Vector3(5.0, 0.025, 0.045))
		for side in [-1.0, 1.0]:
			_add_pitch_line(Vector3(side * 2.5, 0.0, goal_direction * 14.0), Vector3(0.045, 0.025, 2.0))
		_add_pitch_line(Vector3(0.0, 0.0, goal_direction * 15.0), Vector3(5.0, 0.025, 0.045))
	# A segmented centre circle keeps the marking lightweight on Quest.
	for segment in range(24):
		var angle := TAU * float(segment) / 24.0
		var circle_position := Vector3(cos(angle) * 2.0, 0.02, sin(angle) * 2.0)
		_add_rotated_pitch_line(circle_position, Vector3(0.045, 0.025, 0.55), -angle)
	_build_stands()
	_build_goal(Vector3(0, 0, -FIELD_LENGTH / 2.0 + 0.65))
	_build_goal(Vector3(0, 0, FIELD_LENGTH / 2.0 - 0.65))
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	stadium_environment = env
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.85)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	stadium_sun = sun
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_stands() -> void:
	# Four stepped stands form a complete bowl around the pitch.
	var stand_color := Color(0.055, 0.075, 0.12)
	var seat_colors := [Color(0.72, 0.08, 0.10), Color(0.86, 0.13, 0.12), Color(0.72, 0.08, 0.10), Color(0.86, 0.13, 0.12)]
	for side in [-1.0, 1.0]:
		for row in range(4):
			var x: float = float(side) * (11.35 + float(row) * 0.82)
			var y := 0.28 + float(row) * 0.38
			var deck_size := Vector3(2.35, 0.24, FIELD_LENGTH + 8.0)
			var deck := _box_body("SideStandTier", deck_size, Vector3(x, y, 0.0), stand_color)
			_add_box_visual(deck, deck_size, stand_color)
			var seat_size := Vector3(2.15, 0.12, FIELD_LENGTH + 7.6)
			var seats := _box_body("SideSeats", seat_size, Vector3(x, y + 0.18, 0.0), seat_colors[row])
			_add_box_visual(seats, seat_size, seat_colors[row])
		var roof := _box_visual_node(Vector3(5.2, 0.22, FIELD_LENGTH + 9.0), Vector3(side * 13.2, 4.25, 0.0), Color(0.035, 0.045, 0.07))
		add_child(roof)
	for end in [-1.0, 1.0]:
		for row in range(4):
			var z: float = float(end) * (17.0 + float(row) * 0.78)
			var deck_size := Vector3(FIELD_WIDTH + 7.0, 0.24, 2.25)
			var deck := _box_body("EndStandTier", deck_size, Vector3(0.0, 0.25 + float(row) * 0.34, z), stand_color)
			_add_box_visual(deck, deck_size, stand_color)
			var seat_size := Vector3(FIELD_WIDTH + 6.6, 0.12, 2.05)
			var seats := _box_body("EndSeats", seat_size, Vector3(0.0, 0.43 + float(row) * 0.34, z), seat_colors[row])
			_add_box_visual(seats, seat_size, seat_colors[row])
		var roof := _box_visual_node(Vector3(FIELD_WIDTH + 8.0, 0.22, 5.0), Vector3(0.0, 4.0, end * 18.5), Color(0.035, 0.045, 0.07))
		add_child(roof)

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

func _build_player_rig() -> void:
	xr_origin = XROrigin3D.new()
	xr_origin.name = "XROrigin3D"
	xr_origin.position = Vector3(0, 0, 9)
	add_child(xr_origin)
	xr_camera = XRCamera3D.new()
	xr_camera.name = "XRCamera3D"
	xr_origin.add_child(xr_camera)
	left_controller = _make_controller(xr_origin, "LeftFootController", &"left_hand", Color(0.15, 0.35, 0.95))
	right_controller = _make_controller(xr_origin, "RightFootController", &"right_hand", Color(0.95, 0.22, 0.12))
	_build_avatar()
	if not xr_active:
		var preview_camera := Camera3D.new()
		preview_camera.position = Vector3(0, 2.0, 13)
		preview_camera.rotation_degrees = Vector3(-8, 0, 0)
		xr_origin.add_child(preview_camera)
		preview_camera.current = true

func _make_controller(parent: Node3D, node_name: String, hand: StringName, tint: Color) -> XRController3D:
	var controller := XRController3D.new()
	controller.name = node_name
	controller.tracker = hand
	controller.pose = &"default_pose"
	parent.add_child(controller)
	# Controllers are tracking inputs only. The visible boots are placed on the
	# avatar's clamped virtual feet, never on the hand-tracked controller nodes.
	return controller

func _build_avatar() -> void:
	avatar_root = Node3D.new()
	avatar_root.name = "TrackedPlayerBody"
	xr_origin.add_child(avatar_root)
	avatar_torso = _capsule_visual(Vector3(0.0, -0.42, 0.0), Vector3(0.42, 0.72, 0.42), Color(0.08, 0.22, 0.78))
	avatar_root.add_child(avatar_torso)
	avatar_head = _sphere_visual(Vector3(0.0, 0.08, 0.0), 0.16, Color(0.72, 0.52, 0.38))
	avatar_root.add_child(avatar_head)
	left_leg = _capsule_visual(Vector3(-0.13, -1.02, 0.0), Vector3(0.15, 0.66, 0.15), Color(0.12, 0.12, 0.16))
	avatar_root.add_child(left_leg)
	right_leg = _capsule_visual(Vector3(0.13, -1.02, 0.0), Vector3(0.15, 0.66, 0.15), Color(0.12, 0.12, 0.16))
	avatar_root.add_child(right_leg)
	left_foot_visual = _box_visual_node(Vector3(0.17, 0.10, 0.30), Vector3(-0.13, -1.38, -0.08), Color(0.04, 0.04, 0.05))
	avatar_root.add_child(left_foot_visual)
	right_foot_visual = _box_visual_node(Vector3(0.17, 0.10, 0.30), Vector3(0.13, -1.38, -0.08), Color(0.04, 0.04, 0.05))
	avatar_root.add_child(right_foot_visual)

func _capsule_visual(at: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = dimensions.x * 0.5
	mesh.height = dimensions.y
	visual.mesh = mesh
	visual.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	visual.material_override = mat
	return visual

func _sphere_visual(at: Vector3, radius: float, tint: Color) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	visual.mesh = mesh
	visual.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	visual.material_override = mat
	return visual

func _build_vr_menu() -> void:
	vr_menu = Node3D.new()
	vr_menu.name = "InGameVRMenu"
	xr_camera.add_child(vr_menu)
	vr_menu.position = Vector3(0, -0.04, -1.75)
	var panel := MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(2.15, 1.55, 0.04)
	panel.mesh = panel_mesh
	var panel_mat := StandardMaterial3D.new()
	panel_mat.albedo_color = Color(0.025, 0.045, 0.08, 0.96)
	panel_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	panel_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	panel.material_override = panel_mat
	vr_menu.add_child(panel)
	menu_label = Label3D.new()
	menu_label.position = Vector3(-0.98, 0.66, -0.03)
	menu_label.font_size = 23
	menu_label.pixel_size = 0.00135
	menu_label.modulate = Color(0.95, 0.97, 1.0)
	menu_label.text = "ONE TOUCH VR\nPLAYER  |  SHOP\n\nPLAYER PREVIEW\nBlue home kit\n\nSHOP ITEMS"
	vr_menu.add_child(menu_label)
	_build_shop_preview()
	_update_menu_text()
	# Show the menu immediately on entering VR so players are never dropped
	# into an empty stadium with no way to discover the controls.
	menu_open = true
	vr_menu.visible = true

func _update_menu_text() -> void:
	if menu_label == null:
		return
	if creator_open:
		var creator_list := ""
		for i in range(CREATOR_TYPES.size()):
			var prefix := "▶ " if i == creator_selected else "   "
			creator_list += prefix + CREATOR_TYPES[i] + "\n"
		menu_label.text = "ONE TOUCH VR  |  TEAM AI CREATOR\n\nCreate designs for your own team.\nTeam ownership will be required.\n\n%s\n\nSTATUS: %s\n\nAI generation will activate\nafter the secure AI service is connected.\nLEFT STICK: browse\nMENU BUTTON: back / close" % [creator_list, creator_status]
		return
	var catalogue := ""
	var visible_count := 6
	var first_visible := clampi(selected_item - 2, 0, maxi(0, SHOP_ITEMS.size() - visible_count))
	var last_visible := mini(SHOP_ITEMS.size(), first_visible + visible_count)
	for i in range(first_visible, last_visible):
		var prefix := "▶ " if i == selected_item else "   "
		catalogue += prefix + SHOP_ITEMS[i] + "\n"
	menu_label.text = "ONE TOUCH VR  |  PLAYER + SHOP\nSelected: %s%s\n\nITEMS %d-%d OF %d\n%s\nLEFT STICK: browse\nRIGHT TRIGGER: select / equip\nMENU BUTTON: close / open" % [SHOP_ITEMS[selected_item], "  [EQUIPPED]" if equipped_item == selected_item else "", first_visible + 1, last_visible, SHOP_ITEMS.size(), catalogue]

func _build_shop_preview() -> void:
	var preview := Node3D.new()
	preview.name = "ShopPlayerPreview"
	preview.position = Vector3(0.48, -0.28, -0.10)
	vr_menu.add_child(preview)
	shop_preview_torso = _capsule_visual(Vector3(0, 0.05, 0), Vector3(0.38, 0.68, 0.38), Color(0.08, 0.22, 0.78))
	preview.add_child(shop_preview_torso)
	preview.add_child(_sphere_visual(Vector3(0, 0.48, 0), 0.14, Color(0.72, 0.52, 0.38)))
	preview.add_child(_capsule_visual(Vector3(-0.12, -0.48, 0), Vector3(0.14, 0.62, 0.14), Color(0.12, 0.12, 0.16)))
	preview.add_child(_capsule_visual(Vector3(0.12, -0.48, 0), Vector3(0.14, 0.62, 0.14), Color(0.12, 0.12, 0.16)))
	preview.add_child(_box_visual_node(Vector3(0.18, 0.09, 0.32), Vector3(-0.12, -0.82, -0.04), Color(0.04, 0.04, 0.05)))
	preview.add_child(_box_visual_node(Vector3(0.18, 0.09, 0.32), Vector3(0.12, -0.82, -0.04), Color(0.04, 0.04, 0.05)))

func _box_visual_node(size: Vector3, at: Vector3, tint: Color) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	visual.material_override = mat
	return visual

func _apply_selected_item() -> void:
	if selected_item == 16:
		game_mode = 0
		match_active = true
		match_time = 0.0
		score = 0
		opponent_score = 0
		_reset_ball()
		_update_scoreboard_text()
		_update_menu_text()
		return
	if selected_item == 17:
		game_mode = 1
		match_active = true
		match_time = 60.0
		score = 0
		opponent_score = 0
		shots_taken = 0
		shots_on_target = 0
		_reset_ball()
		_update_scoreboard_text()
		_update_menu_text()
		return
	if selected_item == 18:
		game_mode = 2
		match_active = true
		match_time = 0.0
		score = 0
		opponent_score = 0
		saves_made = 0
		_reset_ball()
		_update_scoreboard_text()
		_update_menu_text()
		return
	if selected_item == 19:
		game_mode = 0
		match_active = true
		match_time = 0.0
		score = 0
		shots_taken = 0
		shots_on_target = 0
		saves_made = 0
		_reset_ball()
		_update_scoreboard_text()
		_update_menu_text()
		return
	if selected_item == 20:
		game_mode = 3
		match_active = true
		match_time = 180.0
		score = 0
		opponent_score = 0
		shots_taken = 0
		shots_on_target = 0
		saves_made = 0
		_reset_ball()
		_update_scoreboard_text()
		_update_menu_text()
		return
	equipped_item = selected_item
	var kit_colors := [Color(0.08, 0.22, 0.78), Color(0.05, 0.22, 0.9), Color(0.8, 0.06, 0.08), Color(0.08, 0.08, 0.1), Color(0.92, 0.92, 0.88), Color(0.08, 0.3, 0.82), Color(0.08, 0.22, 0.78)]
	var boot_colors := [Color(0.04, 0.04, 0.05), Color(0.04, 0.04, 0.05), Color(0.04, 0.04, 0.05), Color(0.04, 0.04, 0.05), Color(0.04, 0.04, 0.05), Color(0.04, 0.04, 0.05), Color(0.04, 0.04, 0.05)]
	if equipped_item <= 6:
		if avatar_torso:
			var body_mat := avatar_torso.material_override as StandardMaterial3D
			body_mat.albedo_color = kit_colors[equipped_item]
		if shop_preview_torso:
			var preview_mat := shop_preview_torso.material_override as StandardMaterial3D
			preview_mat.albedo_color = kit_colors[equipped_item]
		for foot in [left_foot_visual, right_foot_visual]:
			if foot:
				var boot_mat := foot.material_override as StandardMaterial3D
				boot_mat.albedo_color = Color(0.04, 0.04, 0.05)
	elif equipped_item >= 7 and equipped_item <= 10:
		_apply_ball_skin(equipped_item - 7)
	elif equipped_item == 11 or equipped_item == 12:
		var boot_tint := Color(0.88, 0.08, 0.12) if equipped_item == 11 else Color(0.95, 0.68, 0.08)
		for foot in [left_foot_visual, right_foot_visual]:
			if foot:
				var boot_mat := foot.material_override as StandardMaterial3D
				boot_mat.albedo_color = boot_tint
	elif equipped_item >= 13 and equipped_item <= 15:
		_apply_stadium_theme(equipped_item - 13)
	_update_menu_text()


func _apply_stadium_theme(theme_index: int) -> void:
	var pitch_colors := [Color(0.08, 0.34, 0.13), Color(0.025, 0.12, 0.075), Color(0.22, 0.20, 0.12)]
	var stand_colors := [Color(0.82, 0.10, 0.12), Color(0.10, 0.22, 0.62), Color(0.88, 0.43, 0.08)]
	var sky_colors := [Color(0.40, 0.62, 0.86), Color(0.012, 0.025, 0.075), Color(0.78, 0.31, 0.12)]
	if pitch_material:
		pitch_material.albedo_color = pitch_colors[clampi(theme_index, 0, 2)]
	for mat in stand_materials:
		if mat:
			mat.albedo_color = stand_colors[clampi(theme_index, 0, 2)]
	if stadium_environment:
		stadium_environment.background_mode = Environment.BG_COLOR
		stadium_environment.background_color = sky_colors[clampi(theme_index, 0, 2)]
		stadium_environment.ambient_light_color = Color(0.68, 0.73, 0.82) if theme_index == 0 else (Color(0.20, 0.28, 0.48) if theme_index == 1 else Color(0.92, 0.58, 0.36))
	if stadium_sun:
		stadium_sun.light_energy = [1.15, 0.48, 0.82][clampi(theme_index, 0, 2)]


func _apply_ball_skin(skin_index: int) -> void:
	if ball_visual == null:
		return
	var mat := ball_visual.material_override as StandardMaterial3D
	if mat == null:
		mat = StandardMaterial3D.new()
		ball_visual.material_override = mat
	var ball_colors := [Color(0.96, 0.96, 0.91), Color(0.10, 0.92, 0.82), Color(0.96, 0.70, 0.12), Color(0.08, 0.08, 0.10)]
	mat.albedo_color = ball_colors[clampi(skin_index, 0, ball_colors.size() - 1)]
	mat.roughness = 0.38
	mat.emission_enabled = skin_index == 1
	if skin_index == 1:
		mat.emission = Color(0.03, 0.32, 0.28)


func _handle_vr_controls(delta: float) -> void:
	if not xr_active or left_controller == null or right_controller == null:
		_update_avatar_attachment()
		return
	var menu_pressed := left_controller.is_button_pressed(&"ax_button") or left_controller.is_button_pressed(&"by_button") or right_controller.is_button_pressed(&"ax_button") or right_controller.is_button_pressed(&"by_button")
	if menu_pressed and not menu_was_pressed:
		menu_open = not menu_open
		vr_menu.visible = menu_open
	menu_was_pressed = menu_pressed
	_update_avatar_attachment()
	var trigger_pressed := right_controller.get_float(&"trigger") > 0.65
	var stick := left_controller.get_vector2(&"primary")
	var turn_stick := right_controller.get_vector2(&"primary")
	if menu_open:
		menu_nav_cooldown = maxf(0.0, menu_nav_cooldown - delta)
		if menu_nav_cooldown <= 0.0 and absf(stick.y) > 0.65:
			if creator_open:
				creator_selected = posmod(creator_selected + (-1 if stick.y > 0.0 else 1), CREATOR_TYPES.size())
			else:
				selected_item = posmod(selected_item + (-1 if stick.y > 0.0 else 1), SHOP_ITEMS.size())
			menu_nav_cooldown = 0.22
			_update_menu_text()
		if trigger_pressed and not trigger_was_pressed:
			if creator_open:
				creator_status = "AI service connection required"
				_update_menu_text()
			elif selected_item == SHOP_ITEMS.size() - 1:
				menu_open = false
				vr_menu.visible = false
				score_label.text = "ONE TOUCH  |  TRAINING\nGOALS: %d\nMove: left stick  |  Turn: right stick\nSqueeze trigger and swing foot to kick.\nPress A or B to open the menu." % score
			else:
				_apply_selected_item()
		trigger_was_pressed = trigger_pressed
		return
	trigger_was_pressed = trigger_pressed
	xr_origin.rotate_y(-turn_stick.x * TURN_SPEED * delta)
	var input_dir := Vector3(stick.x, 0.0, -stick.y)
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	var head_basis := xr_camera.global_transform.basis
	var forward := -head_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := head_basis.x
	right.y = 0.0
	right = right.normalized()
	var move_dir := right * input_dir.x + forward * input_dir.z
	if move_dir.length() > 0.01:
		xr_origin.global_position += move_dir.normalized() * MOVE_SPEED * delta
	_update_avatar_attachment()

func _update_avatar_attachment() -> void:
	if avatar_root == null or xr_camera == null:
		return
	# Keep the avatar attached to the tracked headset horizontally while its
	# feet remain anchored to the XR origin's floor plane.
	var head_local := xr_origin.to_local(xr_camera.global_position)
	var head_height := clampf(head_local.y, 1.1, 2.1)
	avatar_root.position = Vector3(head_local.x, 0.0, head_local.z)
	avatar_root.rotation.y = xr_camera.global_rotation.y
	if avatar_head:
		avatar_head.position = Vector3(0.0, head_height - 0.12, 0.0)
	if avatar_torso:
		avatar_torso.position = Vector3(0.0, head_height - 0.62, 0.0)

func _animate_player_legs(stick: Vector2, delta: float) -> void:
	if avatar_root == null:
		return
	var input_strength := clampf(stick.length(), 0.0, 1.0)
	gait_amount = move_toward(gait_amount, input_strength, delta * 4.5)
	if gait_amount > 0.02:
		gait_phase = fposmod(gait_phase + delta * (5.5 + gait_amount * 3.0), TAU)
	var head_height := clampf(xr_camera.position.y, 1.1, 2.1) if xr_camera else 1.65
	var hip_height := maxf(0.35, head_height - 0.78)
	var stride := 0.23 * gait_amount
	var lift := 0.10 * gait_amount
	var left_swing := sin(gait_phase) * stride
	var right_swing := sin(gait_phase + PI) * stride
	var left_lift := maxf(0.0, cos(gait_phase)) * lift
	var right_lift := maxf(0.0, cos(gait_phase + PI)) * lift
	var left_hip := Vector3(-0.13, hip_height, 0.0)
	var right_hip := Vector3(0.13, hip_height, 0.0)
	var left_ankle := Vector3(-0.13, 0.08 + left_lift, -left_swing)
	var right_ankle := Vector3(0.13, 0.08 + right_lift, -right_swing)
	# In VR, the tracked controllers drive the visible boots directly.
	# This makes the player's hands act as their feet instead of leaving
	# the avatar legs disconnected from controller movement.
	if xr_active and left_controller and right_controller:
		if left_controller.position.length() > 0.12:
			var tracked_left := avatar_root.to_local(left_controller.global_position)
			left_ankle = Vector3(clampf(tracked_left.x, -0.85, -0.05), clampf(tracked_left.y, 0.06, 1.35), clampf(tracked_left.z, -0.9, 0.75))
		if right_controller.position.length() > 0.12:
			var tracked_right := avatar_root.to_local(right_controller.global_position)
			right_ankle = Vector3(clampf(tracked_right.x, 0.05, 0.85), clampf(tracked_right.y, 0.06, 1.35), clampf(tracked_right.z, -0.9, 0.75))
	_update_leg_segment(left_leg, left_hip, left_ankle)
	_update_leg_segment(right_leg, right_hip, right_ankle)
	if left_foot_visual:
		left_foot_visual.position = left_ankle + Vector3(0.0, -0.04, -0.08)
	if right_foot_visual:
		right_foot_visual.position = right_ankle + Vector3(0.0, -0.04, -0.08)

func _update_leg_segment(leg: MeshInstance3D, hip: Vector3, ankle: Vector3) -> void:
	if leg == null:
		return
	var direction := ankle - hip
	var length := maxf(direction.length(), 0.18)
	var capsule := leg.mesh as CapsuleMesh
	if capsule:
		capsule.height = length + capsule.radius * 2.0
	leg.position = (hip + ankle) * 0.5
	leg.quaternion = Quaternion(Vector3.UP, direction.normalized())

func _build_ball() -> void:
	ball = RigidBody3D.new()
	ball.name = "Football"
	ball.position = BALL_START
	ball.mass = 0.43
	# Keep the ball lively without making it skate forever. Rolling friction
	# comes from the contact material; modest damping handles residual motion.
	ball.linear_damp = 0.045
	ball.angular_damp = 0.045
	ball.continuous_cd = true
	var shape := SphereShape3D.new()
	shape.radius = 0.11
	var collision := CollisionShape3D.new()
	collision.shape = shape
	ball.add_child(collision)
	ball_visual = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.11
	sphere.height = 0.22
	ball_visual.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.96, 0.96, 0.91)
	mat.roughness = 0.38
	ball_visual.material_override = mat
	ball.add_child(ball_visual)
	add_child(ball)
	var physics := PhysicsMaterial.new()
	physics.bounce = 0.52
	physics.friction = 0.36
	ball.physics_material_override = physics
	previous_ball_position = ball.global_position

func _build_goalkeeper() -> void:
	goalkeeper = AnimatableBody3D.new()
	goalkeeper.name = "OppositionGoalkeeper"
	goalkeeper.position = Vector3(0.0, 0.0, -14.05)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.43
	shape.height = 1.85
	collision.shape = shape
	collision.position.y = 0.95
	goalkeeper.add_child(collision)
	var body := _capsule_visual(Vector3(0.0, 1.0, 0.0), Vector3(0.72, 1.55, 0.72), Color(0.92, 0.72, 0.06))
	goalkeeper.add_child(body)
	var head := _sphere_visual(Vector3(0.0, 1.92, 0.0), 0.19, Color(0.68, 0.48, 0.34))
	goalkeeper.add_child(head)
	var left_arm := _capsule_visual(Vector3(-0.43, 1.12, 0.0), Vector3(0.18, 0.82, 0.18), Color(0.92, 0.72, 0.06))
	left_arm.rotation.z = -0.45
	goalkeeper.add_child(left_arm)
	var right_arm := _capsule_visual(Vector3(0.43, 1.12, 0.0), Vector3(0.18, 0.82, 0.18), Color(0.92, 0.72, 0.06))
	right_arm.rotation.z = 0.45
	goalkeeper.add_child(right_arm)
	add_child(goalkeeper)

func _update_goalkeeper(delta: float) -> void:
	if goalkeeper == null or ball == null:
		return
	var target_x := 0.0
	if ball.global_position.z < -5.0:
		target_x = clampf(ball.global_position.x, -3.0, 3.0)
		# Read the ball's current travel and move toward where it will reach
		# the goal line, rather than simply following its present position.
		if ball.linear_velocity.z < -0.1:
			var goal_plane := -FIELD_LENGTH / 2.0 + 0.65
			var eta := clampf((goal_plane - ball.global_position.z) / ball.linear_velocity.z, 0.0, 0.8)
			target_x = clampf(ball.global_position.x + ball.linear_velocity.x * eta, -3.0, 3.0)
	goalkeeper.position.x = move_toward(goalkeeper.position.x, target_x, 6.0 * delta)

func _build_opponent() -> void:
	opponent = CharacterBody3D.new()
	opponent.name = "AIOutfieldOpponent"
	opponent.position = Vector3(0.0, 0.0, -4.0)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.85
	opponent.add_child(collision)
	var shirt := _capsule_visual(Vector3(0.0, 0.92, 0.0), Vector3(0.64, 1.12, 0.64), Color(0.78, 0.08, 0.10))
	opponent.add_child(shirt)
	opponent.add_child(_sphere_visual(Vector3(0.0, 1.62, 0.0), 0.17, Color(0.66, 0.47, 0.34)))
	add_child(opponent)

func _update_opponent(delta: float) -> void:
	if opponent == null or ball == null or not match_active or menu_open:
		return
	opponent_kick_cooldown = maxf(0.0, opponent_kick_cooldown - delta)
	var target := ball.global_position
	target.y = 0.0
	var here := opponent.global_position
	here.y = 0.0
	var direction := target - here
	if direction.length() > 0.65:
		opponent.velocity = direction.normalized() * 2.15
	else:
		opponent.velocity = Vector3.ZERO
	opponent.move_and_slide()
	if opponent_kick_cooldown <= 0.0 and opponent.global_position.distance_to(ball.global_position) < 0.72 and ball.global_position.y < 0.65:
		var toward_goal := (Vector3(0.0, 0.0, FIELD_LENGTH / 2.0) - ball.global_position).normalized()
		ball.apply_central_impulse((toward_goal + Vector3.UP * 0.10) * 1.75)
		opponent_kick_cooldown = 0.9

func _build_scoreboard() -> void:
	score_label = Label3D.new()
	score_label.text = "ONE TOUCH  |  TRAINING\nGOALS: 0\nLeft stick: move  |  Options: menu"
	score_label.position = Vector3(0, 3.2, 6.5)
	score_label.font_size = 48
	score_label.pixel_size = 0.003
	score_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(score_label)

func _physics_process(delta: float) -> void:
	if ball == null:
		return
	left_kick_cooldown = maxf(0.0, left_kick_cooldown - delta)
	right_kick_cooldown = maxf(0.0, right_kick_cooldown - delta)
	# Do not let menu-selection presses kick the ball. A short cooldown also
	# prevents one held trigger from applying a fresh impulse every physics frame.
	if not menu_open and match_active:
		if _kick_from_foot(left_foot_visual, previous_left, left_controller, left_kick_cooldown):
			left_kick_cooldown = 0.22
		if _kick_from_foot(right_foot_visual, previous_right, right_controller, right_kick_cooldown):
			right_kick_cooldown = 0.22
	if left_foot_visual:
		previous_left = left_foot_visual.global_position
	if right_foot_visual:
		previous_right = right_foot_visual.global_position
	goal_cooldown = maxf(0.0, goal_cooldown - delta)
	_apply_ball_aerodynamics()
	if ball.global_position.y < -3.0:
		_reset_ball()
	else:
		_check_goal_crossing()
	if absf(ball.global_position.x) > FIELD_WIDTH / 2.0 + 3.0 or absf(ball.global_position.z) > FIELD_LENGTH / 2.0 + 4.0:
		_reset_ball()

func _process(delta: float) -> void:
	_handle_vr_controls(delta)
	_update_legs_from_player_motion(delta)
	_update_goalkeeper(delta)
	_update_opponent(delta)
	if not menu_open and match_time > 0.0:
		match_time = maxf(0.0, match_time - delta)
		if score_label:
			score_label.text = "ONE TOUCH  |  MATCH\nYOU  %d - %d  OPPONENT\n%02d:%02d\nBeat the red-shirt opponent and goalkeeper!" % [score, opponent_score, int(match_time) / 60, int(match_time) % 60]
		if match_time <= 0.0 and game_mode in [1, 3]:
			match_active = false
			score_label.text = "FULL TIME\nYOU  %d - %d  OPPONENT\n%s\nPress A/B to open the menu" % [score, opponent_score, "YOU WIN!" if score > opponent_score else ("DRAW!" if score == opponent_score else "OPPONENT WINS!")]

func _update_scoreboard_text() -> void:
	if score_label == null:
		return
	if game_mode == 1:
		score_label.text = "ONE TOUCH | 60s SHOOTOUT\nGOALS: %d  SHOTS: %d  ON TARGET: %d\nTIME: %02d:%02d" % [score, shots_taken, shots_on_target, int(match_time) / 60, int(match_time) % 60]
	elif game_mode == 3:
		score_label.text = "ONE TOUCH | MATCH\nYOU %d - %d OPPONENT\nTIME: %02d:%02d" % [score, opponent_score, int(match_time) / 60, int(match_time) % 60]
	elif game_mode == 2:
		score_label.text = "ONE TOUCH | KEEPER PRACTICE\nSAVES: %d\nShoot towards the goal to test the keeper." % saves_made
	else:
		score_label.text = "ONE TOUCH | FREE TRAINING\nGOALS: %d\nMove: left stick | Turn: right stick\nSwing foot + squeeze trigger to shoot." % score

func _update_legs_from_player_motion(delta: float) -> void:
	if xr_camera == null:
		return
	var player_position := xr_camera.global_position
	if not has_previous_player_position:
		previous_player_world_position = player_position
		has_previous_player_position = true
		_animate_player_legs(Vector2.ZERO, delta)
		return
	var movement := player_position - previous_player_world_position
	previous_player_world_position = player_position
	movement.y = 0.0
	var speed := movement.length() / maxf(delta, 0.001)
	# Ignore tiny headset sway, but animate from either stick locomotion or
	# real room-scale movement because both change the tracked camera position.
	var movement_amount := clampf((speed - 0.12) / maxf(MOVE_SPEED, 0.1), 0.0, 1.0)
	_animate_player_legs(Vector2(0.0, movement_amount), delta)

func _kick_from_foot(foot: MeshInstance3D, previous: Vector3, controller: XRController3D, cooldown: float) -> bool:
	if foot == null or previous == Vector3.ZERO or controller == null or cooldown > 0.0:
		return false
	# A kick only happens while the player deliberately squeezes that foot's trigger.
	if controller.get_float(&"trigger") < 0.65:
		return false
	var current := foot.global_position
	var velocity := (current - previous) / maxf(get_physics_process_delta_time(), 0.001)
	var offset := ball.global_position - current
	if offset.length() < 0.48 and velocity.length() > 0.55:
		var kick_strength := clampf(velocity.length() * 0.42, 0.8, 4.8)
		var impulse := velocity.normalized() * kick_strength
		impulse.y = maxf(impulse.y, 0.38)
		ball.apply_central_impulse(impulse)
		# Off-centre contact adds sidespin/topspin so shots can bend in flight.
		var side_spin := clampf(-offset.x * kick_strength * 3.0, -1.25, 1.25)
		var back_spin := clampf(offset.y * kick_strength * 2.0, -0.85, 0.85)
		ball.apply_torque_impulse(Vector3(back_spin, side_spin, 0.0))
		if game_mode == 1 or game_mode == 3:
			shots_taken += 1
		return true
	return false

func _apply_ball_aerodynamics() -> void:
	if ball == null:
		return
	# A small Magnus force makes sidespin visibly curve the ball. The force is
	# capped to keep the effect controllable and suitable for standalone VR.
	if ball.linear_velocity.length() > 0.25 and ball.angular_velocity.length() > 0.1:
		var magnus_force := ball.angular_velocity.cross(ball.linear_velocity) * 0.006
		if magnus_force.length() > 0.9:
			magnus_force = magnus_force.normalized() * 0.9
		ball.apply_central_force(magnus_force)

func _check_goal_crossing() -> void:
	var current := ball.global_position
	if goal_cooldown > 0.0:
		previous_ball_position = current
		return
	var goal_line := FIELD_LENGTH / 2.0 - 0.65
	var player_goal_crossed := previous_ball_position.z > -goal_line and current.z <= -goal_line
	var own_goal_crossed := previous_ball_position.z < goal_line and current.z >= goal_line
	if player_goal_crossed or own_goal_crossed:
		var plane_z := -goal_line if player_goal_crossed else goal_line
		var travel_z := current.z - previous_ball_position.z
		var fraction := (plane_z - previous_ball_position.z) / travel_z if absf(travel_z) > 0.0001 else 0.0
		var crossing := previous_ball_position.lerp(current, clampf(fraction, 0.0, 1.0))
		# Score only if the whole ball passes between the posts and below the bar.
		if absf(crossing.x) <= 3.54 and crossing.y >= 0.11 and crossing.y <= 2.29:
			if player_goal_crossed:
				score += 1
			else:
				opponent_score += 1
			_reset_ball()
			goal_cooldown = 1.2
			if opponent:
				opponent.global_position = Vector3(0.0, 0.0, -4.0)
			_update_scoreboard_text()
			return
	previous_ball_position = current

func _reset_ball() -> void:
	ball.global_position = BALL_START
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO
	previous_ball_position = BALL_START

func _box_body(node_name: String, size: Vector3, at: Vector3, _tint: Color) -> StaticBody3D:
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
	if parent.name == "Pitch":
		pitch_material = mat
	elif parent.name.contains("Seats"):
		stand_materials.append(mat)
	parent.add_child(mesh_instance)


func _add_rotated_pitch_line(at: Vector3, size: Vector3, rotation_y: float) -> void:
	var line := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	line.mesh = mesh
	line.position = at
	line.rotation.y = rotation_y
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.88, 0.92, 0.82)
	line.material_override = mat
	add_child(line)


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
