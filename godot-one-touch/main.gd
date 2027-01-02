extends Node3D

const FIELD_LENGTH := 30.0 # Christmas event build validation
const FIELD_WIDTH := 20.0
const BALL_START := Vector3(0.0, 0.09, 5.0)
const MOVE_SPEED := 2.8
const TURN_SPEED := 1.7
const MAGNUS_COEFFICIENT := 0.0045 # Curving force from ball spin.
const MAX_MAGNUS_ACCELERATION := 3.5 # Keep VR shots controllable and stable.
const SHOP_ITEMS := ["PLAY", "LOCKER", "PROFILE", "ONE TOUCH RADIO", "SETTINGS", "SHOP", "BUNDLES", "TROPHY ROOM", "TUTORIAL", "MAP SELECT", "DISCUSSION ROOM", "FRIENDS", "LEAGUES", "CREATOR HUB", "MAP: LONDON STADIUM", "MAP: TRAINING GROUND", "MAP: CHRISTMAS CUP", "PLAY TRAINING", "MULTIPLAYER", "PLAYER PROFILE", "EDIT NAME", "CC BADGES", "VERIFIED BADGE", "HOW TO PLAY", "TAKE PHOTO", "CAMERA", "Default Kit", "Blue Home Kit", "Red Away Kit", "Black Boots", "White Boots", "Blue Boots", "Captain Armband", "Christmas Red Kit", "Christmas Green Kit", "Gold Christmas Boots", "White Socks", "Black Socks", "Red Boots", "Gold Boots", "CHELMSFORD CITY BADGE", "GRAPHICS: HIGH", "GRAPHICS: PERFORMANCE", "TURN COMFORT: SMOOTH", "TURN COMFORT: SNAP", "AUDIO: ON", "AUDIO: OFF", "CREATE ONLINE SERVER", "JOIN ONLINE SERVER", "CC APPLY", "ADMIN PANEL"]

var ball: RigidBody3D
var left_controller: XRController3D
var right_controller: XRController3D
var previous_left := Vector3.ZERO
var previous_right := Vector3.ZERO
var left_kick_cooldown := 0.0
var right_kick_cooldown := 0.0
var score := 0
var match_time := 180.0
var goalkeeper: AnimatableBody3D
var opponent_player: AnimatableBody3D
var opponent_kick_cooldown := 0.0
var goalkeeper_left_arm: MeshInstance3D
var goalkeeper_right_arm: MeshInstance3D
var goalkeeper_left_leg: MeshInstance3D
var goalkeeper_right_leg: MeshInstance3D
var goalkeeper_gait_phase := 0.0
var opponent_left_leg: MeshInstance3D
var opponent_right_leg: MeshInstance3D
var opponent_left_arm: MeshInstance3D
var opponent_right_arm: MeshInstance3D
var opponent_gait_phase := 0.0
var goalkeeper_dive := 0.0
var player_id := ""
var player_name := "Player"
var profile_rating := 50
var name_editor_open := false
var name_draft := ""
var name_char_index := 0
const NAME_KEYS := ["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","SPACE","DELETE","SAVE"]
var graphics_mode := "PERFORMANCE"
var snap_turn := false
var audio_enabled := true
var active_map := "LONDON STADIUM"
var snap_turn_cooldown := 0.0
var pitch_surface: MeshInstance3D
var map_decorations: Node3D
var london_stadium_shell: Node3D
var tutorial_step := -1
const TUTORIAL_STEPS := ["MOVE: push the LEFT STICK forward and sideways.", "TURN: move the RIGHT STICK left or right.", "LEGS: move each controller to move its matching virtual foot.", "DRIBBLE: use small controlled touches with either foot.", "SHOOT: swing a foot through the ball while squeezing that side trigger.", "AIM: turn toward the target before striking.", "SKILLS: practise alternating feet and changing direction quickly.", "FINISHED: press the trigger to repeat or exit to the locker."]
var score_label: Label3D
var fps_label: Label3D
var fps_update_timer := 0.0
var network_poll_timer := 0.0
var xr_active := false
var xr_origin: XROrigin3D
var xr_camera: XRCamera3D
var avatar_root: Node3D
var avatar_torso: MeshInstance3D
var avatar_head: MeshInstance3D
var avatar_shorts: MeshInstance3D
var avatar_left_sleeve: MeshInstance3D
var avatar_right_sleeve: MeshInstance3D
var avatar_left_arm: MeshInstance3D
var avatar_right_arm: MeshInstance3D
var avatar_neck: MeshInstance3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var left_thigh: MeshInstance3D
var right_thigh: MeshInstance3D
var left_knee_joint: MeshInstance3D
var right_knee_joint: MeshInstance3D
var left_foot_visual: Node3D
var right_foot_visual: Node3D
var vr_menu: Node3D
var loading_screen: Node3D
var loading_title: Label3D
var loading_detail: Label3D
var loading_progress: MeshInstance3D
var menu_label: Label3D
var vr_menu_cards: Array[MeshInstance3D] = []
var vr_menu_pointer: MeshInstance3D
var vr_menu_pointer_beam: MeshInstance3D
var pointer_hovered_item := -1
var vr_menu_card_items := ["PLAY", "MULTIPLAYER", "PLAY TRAINING", "LOCKER", "PROFILE", "SETTINGS", "SHOP", "TROPHY ROOM", "MAP SELECT", "CAMERA"]
var multiplayer_open := false
var multiplayer_selected := 0
const MULTIPLAYER_MENU_ITEMS := ["CREATE ROOM", "JOIN ROOM", "BACK"]
var map_select_open := false
var map_selected := 0
const MAP_MENU_ITEMS := ["LONDON STADIUM", "TRAINING GROUND", "CHRISTMAS CUP", "BACK"]
var menu_open := false
var selected_item := 0
var menu_was_pressed := false
var trigger_was_pressed := false
var last_move := Vector2.ZERO
var gait_phase := 0.0
var gait_amount := 0.0
var left_ankle_smoothed := Vector3(-0.13, 0.08, 0.0)
var right_ankle_smoothed := Vector3(0.13, 0.08, 0.0)
var ankles_initialised := false
var previous_player_world_position := Vector3.ZERO
var has_previous_player_position := false
var menu_nav_cooldown := 0.0
var shop_preview_torso: MeshInstance3D
var shop_preview_head: MeshInstance3D
var shop_preview_hair: MeshInstance3D
var avatar_chelmsford_badge: Sprite3D
var bundle_open := false
var selected_bundle := 0
const BUNDLE_NAMES := ["STREET AVATAR", "ELITE PLAYER", "CHRISTMAS DROP", "LEGEND EDITION"]
const BUNDLE_PRICES := ["£1.99", "£3.99", "£2.49", "£4.99"]
const BUNDLE_CONTENTS := [
	"Streetwear avatar style, custom face look, street kit and colourful boots.",
	"Elite avatar style, premium kit, gloves, profile frame and signature boots.",
	"Festive avatar style, Christmas kit, winter boots and seasonal profile frame.",
	"Legend avatar style, classic kit, gold boots and exclusive celebration."
]
var equipped_item := 0
var creator_open := false
var cc_badges_open := false
var admin_open := false
var admin_selected := 0
var owner_cosmetics_unlocked := false
var owner_badge_enabled := false
const ADMIN_ACTIONS := ["UNLOCK ALL COSMETICS", "SET RATING TO 99", "GIVE OWNER BADGE", "BACK"]
var radio_open := false
var trophy_room_open := false
var trophy_selected := 0
var trophy_room_root: Node3D
var trophy_room_stands: Array[MeshInstance3D] = []
var trophy_display_nodes: Array[Node3D] = []
var trophy_home_transforms: Array[Transform3D] = []
var held_trophy: Node3D
var held_trophy_index := -1
var held_trophy_controller: XRController3D
const TROPHY_NAMES := ["BALLON D'OR", "WORLD CUP", "CHAMPIONS CUP", "EUROPA CUP", "NATIONAL CUP", "LEAGUE TROPHY", "GOLDEN BOOT", "GOLDEN GLOVE"]
var radio_selected_artist := 0
const RADIO_ARTISTS := ["Juice WRLD", "XXXTentacion", "Drake", "Travis Scott", "Central Cee", "Dave", "Future", "21 Savage", "Lil Uzi Vert", "Polo G"]
var radio_favourites: Array[String] = []
var menu_notice := ""
var creator_selected := 0
var creator_status := "AI connection not configured yet"
const CREATOR_TYPES := ["KIT DESIGNER", "CLUB BADGE DESIGNER", "STADIUM BUILDER"]

const SUPABASE_URL := "https://ejpbnjynjghiriwgqkta.supabase.co"
const SUPABASE_KEY := "sb_publishable_1hLax6iswnXHkPS4aRwUxw_I6G6LAUm"
var online_http: HTTPRequest
var online_access_token := ""
var online_refresh_token := ""
var online_user_id := ""
var online_ready := false
var online_status := "CONNECTING"
var online_room_id := ""
var online_room_code := ""
var online_room_host := false
var online_ws := WebSocketPeer.new()
var online_topic := ""
var online_send_timer := 0.0
var online_heartbeat_timer := 0.0
var online_ws_joined := false
var remote_players: Dictionary = {}

func _ready() -> void:
	_setup_xr()
	_load_player_profile()
	_load_radio_favourites()
	_build_player_rig()
	_build_loading_screen()
	_set_loading_screen(true, "ONE TOUCH VR", "Preparing the stadium...")
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_build_stadium()
	_build_ball()
	_build_goalkeeper()
	_build_opponent_player()
	_build_scoreboard()
	_build_fps_monitor()
	_build_vr_menu()
	_apply_graphics_preset()
	_start_online_services()
	_set_loading_screen(false)
	# Force the avatar, starting kit and menu into their initial spawned state.
	if avatar_root:
		avatar_root.visible = true
	_update_avatar_attachment()
	_apply_selected_item()
	# Launch into the player hub first; training starts from the menu.
	menu_open = true
	if vr_menu:
		vr_menu.visible = true
	if score_label:
		score_label.text = "ONE TOUCH  |  PLAYER HUB\nLocker room\nChoose your kit, then start training."


func _start_online_services() -> void:
	online_http = HTTPRequest.new()
	online_http.timeout = 15.0
	add_child(online_http)
	_authenticate_online_player()

func _supabase_request(method: int, path: String, payload: Variant = null, extra_headers: PackedStringArray = PackedStringArray()) -> Dictionary:
	var headers := PackedStringArray([
		"apikey: " + SUPABASE_KEY,
		"Authorization: Bearer " + (online_access_token if not online_access_token.is_empty() else SUPABASE_KEY),
		"Content-Type: application/json"
	])
	for header in extra_headers:
		headers.append(header)
	var body := "" if payload == null else JSON.stringify(payload)
	var err := online_http.request(SUPABASE_URL + path, headers, method, body)
	if err != OK:
		return {"ok": false, "error": "Request start error %s" % err}
	var response: Array = await online_http.request_completed
	var result_code: int = response[0]
	var http_code: int = response[1]
	var raw: PackedByteArray = response[3]
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	if result_code != HTTPRequest.RESULT_SUCCESS or http_code < 200 or http_code >= 300:
		var detail := "HTTP %d" % http_code
		if parsed is Dictionary:
			detail = str(parsed.get("msg", parsed.get("message", parsed.get("error_description", detail))))
		return {"ok": false, "error": detail, "http_code": http_code}
	return {"ok": true, "data": parsed, "http_code": http_code}

func _authenticate_online_player() -> void:
	online_status = "SIGNING IN"
	var local := ConfigFile.new()
	local.load("user://player_profile.cfg")
	online_refresh_token = str(local.get_value("online", "refresh_token", ""))
	var result: Dictionary
	if not online_refresh_token.is_empty():
		result = await _supabase_request(HTTPClient.METHOD_POST, "/auth/v1/token?grant_type=refresh_token", {"refresh_token": online_refresh_token})
	else:
		result = await _supabase_request(HTTPClient.METHOD_POST, "/auth/v1/signup", {})
	if not result.get("ok", false):
		online_status = "SIGN-IN REQUIRED"
		_update_menu_text()
		return
	var session: Dictionary = result.get("data", {})
	var user: Dictionary = session.get("user", {})
	online_access_token = str(session.get("access_token", ""))
	online_refresh_token = str(session.get("refresh_token", ""))
	online_user_id = str(user.get("id", ""))
	if online_access_token.is_empty() or online_user_id.is_empty():
		online_status = "AUTH SESSION MISSING"
		_update_menu_text()
		return
	local.set_value("online", "refresh_token", online_refresh_token)
	local.save("user://player_profile.cfg")
	await _supabase_request(HTTPClient.METHOD_POST, "/rest/v1/profiles", {"id": online_user_id, "display_name": player_name}, PackedStringArray(["Prefer: return=minimal"]))
	var profile_result := await _supabase_request(HTTPClient.METHOD_GET, "/rest/v1/profiles?select=player_id&id=eq." + online_user_id)
	if profile_result.get("ok", false):
		var rows: Variant = profile_result.get("data", [])
		if rows is Array and not rows.is_empty():
			player_id = str(rows[0].get("player_id", player_id))
			local.set_value("player", "id", player_id)
			local.save("user://player_profile.cfg")
	online_ready = true
	online_status = "CONNECTED"
	_update_menu_text()

func _submit_cc_application() -> void:
	if not online_ready:
		menu_notice = "CC APPLICATION NEEDS ONLINE SIGN-IN.\nSTATUS: " + online_status
		_update_menu_text()
		return
	var payload := {"user_id": online_user_id, "player_id": player_id, "display_name": player_name, "requested_rank": "Bronze", "evidence_url": "", "status": "pending"}
	var result := await _supabase_request(HTTPClient.METHOD_POST, "/rest/v1/cc_applications", payload, PackedStringArray(["Prefer: return=minimal"]))
	if result.get("ok", false):
		menu_notice = "CC APPLICATION SENT\nPLAYER ID: %s\nSTATUS: PENDING STAFF REVIEW\nRanks: Bronze, Silver, Gold, Platinum, Diamond, Emerald.\nVerified is separate." % player_id
	else:
		menu_notice = "CC APPLICATION FAILED\n" + str(result.get("error", "Try again later."))
	_update_menu_text()

func _create_online_server() -> void:
	if not online_ready:
		menu_notice = "ONLINE SIGN-IN REQUIRED\n" + online_status
		_update_menu_text()
		return
	var code := str(randi_range(100000, 999999))
	var payload := {"room_code": code, "visibility": "public", "team_size": 11, "status": "waiting", "created_by": online_user_id}
	var result := await _supabase_request(HTTPClient.METHOD_POST, "/rest/v1/game_rooms", payload, PackedStringArray(["Prefer: return=representation"]))
	if not result.get("ok", false):
		menu_notice = "SERVER CREATE FAILED\n" + str(result.get("error", "Try again."))
		_update_menu_text()
		return
	var rows: Variant = result.get("data", [])
	if not rows is Array or rows.is_empty():
		menu_notice = "SERVER CREATED, BUT ROOM DETAILS WERE NOT RETURNED."
		_update_menu_text()
		return
	online_room_id = str(rows[0].get("id", ""))
	online_room_code = str(rows[0].get("room_code", code))
	online_room_host = true
	await _join_created_room()

func _join_online_server() -> void:
	if not online_ready:
		menu_notice = "ONLINE SIGN-IN REQUIRED\n" + online_status
		_update_menu_text()
		return
	var result := await _supabase_request(HTTPClient.METHOD_GET, "/rest/v1/game_rooms?select=id,room_code&visibility=eq.public&status=eq.waiting&order=created_at.asc&limit=1")
	if not result.get("ok", false):
		menu_notice = "SERVER LIST FAILED\n" + str(result.get("error", "Try again."))
		_update_menu_text()
		return
	var rows: Variant = result.get("data", [])
	if not rows is Array or rows.is_empty():
		menu_notice = "NO PUBLIC SERVER FOUND. Ask your friend to create one first."
		_update_menu_text()
		return
	online_room_id = str(rows[0].get("id", ""))
	online_room_code = str(rows[0].get("room_code", ""))
	online_room_host = false
	await _join_created_room()

func _join_created_room() -> void:
	var member := {"room_id": online_room_id, "user_id": online_user_id, "display_name": player_name, "team": randi_range(1, 2)}
	var joined := await _supabase_request(HTTPClient.METHOD_POST, "/rest/v1/game_room_players", member, PackedStringArray(["Prefer: return=minimal"]))
	if not joined.get("ok", false):
		menu_notice = "COULD NOT JOIN SERVER\n" + str(joined.get("error", "Try again."))
		_update_menu_text()
		return
	online_topic = "realtime:room:" + online_room_id
	online_ws = WebSocketPeer.new()
	var ws_url := "wss://ejpbnjynjghiriwgqkta.supabase.co/realtime/v1/websocket?apikey=" + SUPABASE_KEY.uri_encode() + "&vsn=1.0.0"
	var socket_error := online_ws.connect_to_url(ws_url)
	if socket_error != OK:
		online_status = "WEBSOCKET ERROR %s" % socket_error
		menu_notice = online_status
		_update_menu_text()
		return
	online_ws_joined = false
	online_heartbeat_timer = 0.0
	menu_notice = "SERVER JOINED\nROOM CODE: %s\nPLAYER ID: %s\nCONNECTING..." % [online_room_code, player_id]
	_update_menu_text()

func _poll_online_network(delta: float) -> void:
	if online_room_id.is_empty():
		return
	online_ws.poll()
	var state := online_ws.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and not online_ws_joined:
		online_ws.send_text(JSON.stringify(["1", "1", online_topic, "phx_join", {"config": {"broadcast": {"ack": false, "self": false}, "presence": {"key": online_user_id}, "private": true}, "access_token": online_access_token}]))
		online_ws_joined = true
		online_status = "LIVE ROOM " + online_room_code
		_update_menu_text()
	elif state == WebSocketPeer.STATE_OPEN:
		online_heartbeat_timer += delta
		if online_heartbeat_timer >= 25.0:
			online_ws.send_text(JSON.stringify(["", "hb", "phoenix", "heartbeat", {}]))
			online_heartbeat_timer = 0.0
		online_send_timer += delta
		if online_ws_joined and online_send_timer >= 0.10:
			_send_online_state()
			online_send_timer = 0.0
		while online_ws.get_available_packet_count() > 0:
			var packet := online_ws.get_packet().get_string_from_utf8()
			var message: Variant = JSON.parse_string(packet)
			if message is Array and message.size() >= 5 and str(message[3]) == "broadcast":
				var envelope: Variant = message[4]
				if envelope is Dictionary:
					var event_name := str(envelope.get("event", ""))
					var event_payload: Variant = envelope.get("payload", {})
					if event_name == "player_state" and event_payload is Dictionary:
						_apply_remote_player_state(event_payload)
					elif event_name == "ball_kick" and online_room_host and event_payload is Dictionary:
						# The host is authoritative for the shared ball. A remote player's
						# kick is sent as an impulse event instead of being overwritten by
						# the next host state snapshot.
						var impulse_data: Variant = event_payload.get("impulse", [])
						if impulse_data is Array and impulse_data.size() == 3 and ball:
							var remote_impulse: Vector3 = Vector3(float(impulse_data[0]), float(impulse_data[1]), float(impulse_data[2]))
							if remote_impulse.length() > 0.01:
								ball.sleeping = false
								ball.apply_central_impulse(remote_impulse.limit_length(7.5))
	elif state == WebSocketPeer.STATE_CLOSED:
		online_ws_joined = false
		online_status = "ROOM CONNECTION CLOSED"
		_update_menu_text()

func _send_online_state() -> void:
	if not online_ws_joined or xr_origin == null or ball == null:
		return
	var p := xr_origin.global_position
	var payload := {"player_id": player_id, "position": [p.x, p.y, p.z], "yaw": xr_origin.rotation.y}
	# Replicate both tracked boot position and rotation in player-local space.
	# This keeps high kicks, wide reaches and toe direction consistent online.
	if left_foot_visual and right_foot_visual:
		var left_local := xr_origin.to_local(left_foot_visual.global_position)
		var right_local := xr_origin.to_local(right_foot_visual.global_position)
		var left_rotation := Quaternion(xr_origin.global_basis.inverse() * left_foot_visual.global_basis)
		var right_rotation := Quaternion(xr_origin.global_basis.inverse() * right_foot_visual.global_basis)
		payload["left_foot"] = [left_local.x, left_local.y, left_local.z]
		payload["right_foot"] = [right_local.x, right_local.y, right_local.z]
		payload["left_foot_rotation"] = [left_rotation.x, left_rotation.y, left_rotation.z, left_rotation.w]
		payload["right_foot_rotation"] = [right_rotation.x, right_rotation.y, right_rotation.z, right_rotation.w]
	if online_room_host:
		payload["ball_position"] = [ball.global_position.x, ball.global_position.y, ball.global_position.z]
		payload["ball_velocity"] = [ball.linear_velocity.x, ball.linear_velocity.y, ball.linear_velocity.z]
	online_ws.send_text(JSON.stringify(["1", "2", online_topic, "broadcast", {"event": "player_state", "payload": payload}]))

func _apply_remote_player_state(state: Dictionary) -> void:
	var remote_id := str(state.get("player_id", ""))
	if remote_id.is_empty() or remote_id == player_id:
		return
	if not remote_players.has(remote_id):
		var remote := Node3D.new()
		remote.name = "RemotePlayer_" + remote_id
		var torso := MeshInstance3D.new()
		var body_mesh := CapsuleMesh.new()
		body_mesh.radius = 0.24
		body_mesh.height = 0.82
		torso.mesh = body_mesh
		var body_mat := StandardMaterial3D.new()
		body_mat.albedo_color = Color(0.035, 0.20, 0.78)
		body_mat.roughness = 0.82
		torso.material_override = body_mat
		torso.position.y = 1.0
		remote.add_child(torso)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.14
		head_mesh.height = 0.28
		head.mesh = head_mesh
		head.position.y = 1.58
		var head_mat := StandardMaterial3D.new()
		head_mat.albedo_color = Color(0.68, 0.49, 0.36)
		head.material_override = head_mat
		remote.add_child(head)
		# Remote sock segments connect the player's hips directly to the
		# replicated tracked boots. There are no knee joints or gait overrides.
		for leg_data in [["LeftRemoteSock", -0.13], ["RightRemoteSock", 0.13]]:
			var sock := MeshInstance3D.new()
			sock.name = str(leg_data[0])
			var sock_mesh := CapsuleMesh.new()
			sock_mesh.radius = 0.075
			sock_mesh.height = 0.62
			sock.mesh = sock_mesh
			sock.position = Vector3(float(leg_data[1]), 0.34, 0.0)
			var sock_material := StandardMaterial3D.new()
			sock_material.albedo_color = Color(0.92, 0.93, 0.90)
			sock_material.roughness = 0.82
			sock.material_override = sock_material
			remote.add_child(sock)
		# Boot blocks are oriented by the remote controller pose, including
		# the direction of the toe during passes, shots and high kicks.
		for foot_name in ["LeftRemoteBoot", "RightRemoteBoot"]:
			var boot := MeshInstance3D.new()
			var boot_mesh := BoxMesh.new()
			boot_mesh.size = Vector3(0.19, 0.10, 0.31)
			boot.mesh = boot_mesh
			boot.material_override = _make_boot_material(Color(0.035, 0.045, 0.06))
			boot.name = foot_name
			remote.add_child(boot)
		add_child(remote)
		remote_players[remote_id] = remote
	var remote_player: Node3D = remote_players[remote_id]
	var pos: Array = state.get("position", [])
	if pos.size() == 3:
		var target_position := Vector3(float(pos[0]), float(pos[1]), float(pos[2]))
		remote_player.global_position = remote_player.global_position.lerp(target_position, 0.42)
	remote_player.rotation.y = lerp_angle(remote_player.rotation.y, float(state.get("yaw", 0.0)), 0.42)
	var left_pos: Array = state.get("left_foot", [])
	var right_pos: Array = state.get("right_foot", [])
	if left_pos.size() == 3:
		var left_target := Vector3(float(left_pos[0]), float(left_pos[1]), float(left_pos[2]))
		var left_boot := remote_player.get_node_or_null("LeftRemoteBoot") as MeshInstance3D
		if left_boot:
			left_boot.position = left_boot.position.lerp(left_target, 0.55)
		var left_sock := remote_player.get_node_or_null("LeftRemoteSock") as MeshInstance3D
		if left_sock:
			_update_remote_leg_segment(left_sock, Vector3(-0.13, 0.66, 0.0), left_target + Vector3(0.0, 0.035, 0.0))
	var left_rotation_data: Array = state.get("left_foot_rotation", [])
	if left_rotation_data.size() == 4:
		var left_rotation_boot := remote_player.get_node_or_null("LeftRemoteBoot") as MeshInstance3D
		if left_rotation_boot:
			var left_rotation_target := Quaternion(float(left_rotation_data[0]), float(left_rotation_data[1]), float(left_rotation_data[2]), float(left_rotation_data[3]))
			left_rotation_boot.quaternion = left_rotation_boot.quaternion.slerp(left_rotation_target, 0.55)
	if right_pos.size() == 3:
		var right_target := Vector3(float(right_pos[0]), float(right_pos[1]), float(right_pos[2]))
		var right_boot := remote_player.get_node_or_null("RightRemoteBoot") as MeshInstance3D
		if right_boot:
			right_boot.position = right_boot.position.lerp(right_target, 0.55)
		var right_sock := remote_player.get_node_or_null("RightRemoteSock") as MeshInstance3D
		if right_sock:
			_update_remote_leg_segment(right_sock, Vector3(0.13, 0.66, 0.0), right_target + Vector3(0.0, 0.035, 0.0))
	var right_rotation_data: Array = state.get("right_foot_rotation", [])
	if right_rotation_data.size() == 4:
		var right_rotation_boot := remote_player.get_node_or_null("RightRemoteBoot") as MeshInstance3D
		if right_rotation_boot:
			var right_rotation_target := Quaternion(float(right_rotation_data[0]), float(right_rotation_data[1]), float(right_rotation_data[2]), float(right_rotation_data[3]))
			right_rotation_boot.quaternion = right_rotation_boot.quaternion.slerp(right_rotation_target, 0.55)
	if not online_room_host and ball and state.get("ball_position", []) is Array:
		var bp: Array = state.get("ball_position", [])
		var bv: Array = state.get("ball_velocity", [])
		if bp.size() == 3:
			ball.global_position = Vector3(float(bp[0]), float(bp[1]), float(bp[2]))
		if bv.size() == 3:
			ball.linear_velocity = Vector3(float(bv[0]), float(bv[1]), float(bv[2]))


func _update_remote_leg_segment(leg: MeshInstance3D, hip: Vector3, ankle: Vector3) -> void:
	if leg == null:
		return
	var direction := ankle - hip
	var length := maxf(direction.length(), 0.16)
	var capsule := leg.mesh as CapsuleMesh
	if capsule:
		capsule.height = length + capsule.radius * 2.0
	leg.position = (hip + ankle) * 0.5
	leg.quaternion = Quaternion(Vector3.UP, direction.normalized())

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
	_build_pitch_mowing_stripes(grass)
	pitch_surface = grass.get_child(1) as MeshInstance3D
	if pitch_surface:
		pitch_surface.name = "PitchSurface"
	map_decorations = Node3D.new()
	map_decorations.name = "MapDecorations"
	add_child(map_decorations)
	_add_pitch_line(Vector3(0, 0.0, 0), Vector3(FIELD_WIDTH, 0.025, 0.045))
	_add_pitch_line(Vector3(0, 0.0, -FIELD_LENGTH / 2.0), Vector3(FIELD_WIDTH, 0.025, 0.045))
	_add_pitch_line(Vector3(0, 0.0, FIELD_LENGTH / 2.0), Vector3(FIELD_WIDTH, 0.025, 0.045))
	_add_pitch_line(Vector3(-FIELD_WIDTH / 2.0, 0.0, 0), Vector3(0.045, 0.025, FIELD_LENGTH))
	_add_pitch_line(Vector3(FIELD_WIDTH / 2.0, 0.0, 0), Vector3(0.045, 0.025, FIELD_LENGTH))
	_add_pitch_line(Vector3(0, 0.0, 0), Vector3(0.045, 0.025, FIELD_LENGTH))
	_build_stands()
	_build_crowd()
	_build_pitch_details()
	_build_advertising()
	_build_floodlights()
	_build_london_stadium_signature()
	_build_goal(Vector3(0, 0, -FIELD_LENGTH / 2.0 + 0.65))
	_build_goal(Vector3(0, 0, FIELD_LENGTH / 2.0 - 0.65))
	_build_corner_flags()
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.12
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.85)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 35.0
	add_child(sun)


func _build_london_stadium_signature() -> void:
	# Original, Quest-friendly stadium shell inspired by London's Olympic-era bowl.
	# This is procedural game geometry, not a copied architectural asset.
	london_stadium_shell = Node3D.new()
	london_stadium_shell.name = "LondonStadiumShell"
	add_child(london_stadium_shell)

	var roof_material := StandardMaterial3D.new()
	roof_material.albedo_color = Color(0.72, 0.77, 0.82)
	roof_material.metallic = 0.48
	roof_material.roughness = 0.34
	var cable_material := StandardMaterial3D.new()
	cable_material.albedo_color = Color(0.18, 0.23, 0.29)
	cable_material.metallic = 0.72
	cable_material.roughness = 0.28
	var led_material := StandardMaterial3D.new()
	led_material.albedo_color = Color(0.02, 0.24, 0.42)
	led_material.emission_enabled = true
	led_material.emission = Color(0.02, 0.18, 0.34)
	led_material.emission_energy_multiplier = 0.7

	# Elliptical roof rim and radial cable supports.
	var segments := 40
	var previous_outer := Vector3(14.7, 6.8, 0.0)
	for i in range(1, segments + 1):
		var angle := TAU * float(i) / float(segments)
		var next_outer := Vector3(cos(angle) * 14.7, 6.8, sin(angle) * 20.7)
		_add_goal_tube(london_stadium_shell, previous_outer, next_outer, 0.22, roof_material)
		previous_outer = next_outer

	for i in range(16):
		var angle := TAU * float(i) / 16.0
		var outer := Vector3(cos(angle) * 14.4, 6.65, sin(angle) * 20.2)
		var inner := Vector3(cos(angle) * 9.8, 5.35, sin(angle) * 15.2)
		_add_goal_tube(london_stadium_shell, inner, outer, 0.055, cable_material)
		var support_base := Vector3(cos(angle) * 12.2, 3.7, sin(angle) * 17.8)
		_add_goal_tube(london_stadium_shell, support_base, outer, 0.10, cable_material)

	# Four broad roof canopy panels give the bowl a continuous covered silhouette.
	for side in [-1.0, 1.0]:
		var canopy := _box_visual_node(Vector3(5.2, 0.16, 34.0), Vector3(side * 12.1, 6.35, 0.0), Color(0.58, 0.64, 0.70))
		canopy.material_override = roof_material
		london_stadium_shell.add_child(canopy)
	for end in [-1.0, 1.0]:
		var canopy := _box_visual_node(Vector3(22.0, 0.16, 4.8), Vector3(0.0, 6.25, end * 17.8), Color(0.58, 0.64, 0.70))
		canopy.material_override = roof_material
		london_stadium_shell.add_child(canopy)

	# Matchday LED fascia and a large stadium name board at the main end.
	var fascia := _box_visual_node(Vector3(0.12, 0.42, 30.0), Vector3(-10.65, 3.15, 0.0), Color(0.02, 0.20, 0.34))
	fascia.material_override = led_material
	london_stadium_shell.add_child(fascia)
	var screen := _box_visual_node(Vector3(8.0, 2.5, 0.24), Vector3(0.0, 5.0, -19.1), Color(0.012, 0.035, 0.055))
	london_stadium_shell.add_child(screen)
	var screen_text := Label3D.new()
	screen_text.text = "LONDON STADIUM"
	screen_text.font_size = 64
	screen_text.pixel_size = 0.006
	screen_text.position = Vector3(0.0, 5.05, -18.94)
	screen_text.modulate = Color(0.88, 0.94, 1.0)
	screen_text.shaded = false
	london_stadium_shell.add_child(screen_text)

func _build_corner_flags() -> void:
	# Four matchday corner flags add scale and colour without heavy geometry.
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.88, 0.90, 0.92)
	pole_material.metallic = 0.35
	pole_material.roughness = 0.32
	var blue_flag := StandardMaterial3D.new()
	blue_flag.albedo_color = Color(0.04, 0.22, 0.78)
	var red_flag := StandardMaterial3D.new()
	red_flag.albedo_color = Color(0.92, 0.10, 0.12)
	for x_side in [-1.0, 1.0]:
		for z_side in [-1.0, 1.0]:
			var flag_root := Node3D.new()
			flag_root.name = "CornerFlag"
			flag_root.position = Vector3(x_side * (FIELD_WIDTH * 0.5 - 0.18), 0.0, z_side * (FIELD_LENGTH * 0.5 - 0.18))
			add_child(flag_root)
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.018
			pole_mesh.bottom_radius = 0.025
			pole_mesh.height = 0.82
			pole.mesh = pole_mesh
			pole.position.y = 0.41
			pole.material_override = pole_material
			flag_root.add_child(pole)
			var cloth := MeshInstance3D.new()
			var cloth_mesh := BoxMesh.new()
			cloth_mesh.size = Vector3(0.34, 0.22, 0.018)
			cloth.mesh = cloth_mesh
			cloth.position = Vector3(0.17, 0.69, 0.0)
			cloth.material_override = blue_flag if x_side == z_side else red_flag
			flag_root.add_child(cloth)
			var finial := MeshInstance3D.new()
			var finial_mesh := SphereMesh.new()
			finial_mesh.radius = 0.035
			finial_mesh.height = 0.07
			finial.mesh = finial_mesh
			finial.position.y = 0.84
			finial.material_override = pole_material
			flag_root.add_child(finial)

func _build_christmas_decorations() -> void:
	# Legacy seasonal dressing retained for optional event use.
	for side in [-1.0, 1.0]:
		for end in [-1.0, 1.0]:
			var tree := Node3D.new()
			tree.position = Vector3(side * 12.9, 0.0, end * 17.0)
			add_child(tree)
			for tier in range(3):
				var foliage := MeshInstance3D.new()
				var cone := CylinderMesh.new()
				cone.top_radius = 0.0
				cone.bottom_radius = 0.72 - float(tier) * 0.17
				cone.height = 1.0
				foliage.mesh = cone
				foliage.position.y = 0.55 + float(tier) * 0.52
				var green := StandardMaterial3D.new()
				green.albedo_color = Color(0.035, 0.28, 0.12)
				foliage.material_override = green
				tree.add_child(foliage)
			var topper := _sphere_visual(Vector3(0.0, 2.18, 0.0), 0.13, Color(1.0, 0.72, 0.12))
			tree.add_child(topper)
			for ornament_index in range(5):
				var ornament := _sphere_visual(Vector3(sin(float(ornament_index) * 1.25) * 0.48, 0.62 + float(ornament_index) * 0.28, cos(float(ornament_index) * 1.25) * 0.48), 0.075, Color(0.85, 0.08, 0.10) if ornament_index % 2 == 0 else Color(0.95, 0.78, 0.18))
				tree.add_child(ornament)
	# Snow is kept above the pitch; no snow collider is added, so ball physics stay unchanged.
	var snow := GPUParticles3D.new()
	snow.name = "ChristmasSnowfall"
	snow.amount = 260
	snow.lifetime = 7.0
	snow.position = Vector3(0.0, 7.0, 0.0)
	snow.visibility_aabb = AABB(Vector3(-22.0, -8.0, -25.0), Vector3(44.0, 18.0, 50.0))
	var particle_material := ParticleProcessMaterial.new()
	particle_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	particle_material.emission_box_extents = Vector3(21.0, 7.0, 24.0)
	particle_material.direction = Vector3(0.0, -1.0, 0.0)
	particle_material.spread = 12.0
	particle_material.initial_velocity_min = 0.35
	particle_material.initial_velocity_max = 0.8
	particle_material.gravity = Vector3(0.0, -0.18, 0.0)
	particle_material.scale_min = 0.018
	particle_material.scale_max = 0.045
	snow.process_material = particle_material
	var snow_mesh := SphereMesh.new()
	snow_mesh.radius = 0.035
	snow_mesh.height = 0.07
	snow_mesh.material = StandardMaterial3D.new()
	snow_mesh.material.albedo_color = Color(0.92, 0.97, 1.0)
	snow.draw_pass_1 = snow_mesh
	add_child(snow)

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

func _build_crowd() -> void:
	# Instanced low-poly spectators add a visible crowd without spawning thousands
	# of separate scene nodes, keeping the Quest rendering cost manageable.
	var crowd_mesh := CapsuleMesh.new()
	crowd_mesh.radius = 0.095
	crowd_mesh.height = 0.38
	var crowd_material := StandardMaterial3D.new()
	crowd_material.albedo_color = Color.WHITE
	crowd_material.vertex_color_use_as_albedo = true
	crowd_material.roughness = 0.92
	var palette := [
		Color(0.82, 0.12, 0.10), Color(0.08, 0.28, 0.78),
		Color(0.92, 0.92, 0.86), Color(0.10, 0.12, 0.17),
		Color(0.88, 0.58, 0.12), Color(0.12, 0.48, 0.30)
	]
	for side in [-1.0, 1.0]:
		for tier in range(4):
			var crowd := MultiMeshInstance3D.new()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = crowd_mesh
			var count := 54
			mm.instance_count = count
			for i in range(count):
				var z := -15.0 + float(i) * 0.57
				var x: float = float(side) * (10.95 + float(tier) * 0.82)
				var y := 0.82 + float(tier) * 0.38
				var sway := sin(float(i) * 2.13 + float(tier)) * 0.045
				var transform := Transform3D(Basis.IDENTITY, Vector3(x, y + sway, z))
				mm.set_instance_transform(i, transform)
				mm.set_instance_color(i, palette[posmod(i * 7 + tier * 3, palette.size())])
			crowd.multimesh = mm
			crowd.material_override = crowd_material
			add_child(crowd)
	for end in [-1.0, 1.0]:
		for tier in range(4):
			var crowd := MultiMeshInstance3D.new()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = crowd_mesh
			var count := 38
			mm.instance_count = count
			for i in range(count):
				var x := -10.0 + float(i) * 0.54
				var z: float = float(end) * (16.5 + float(tier) * 0.78)
				var y := 0.78 + float(tier) * 0.34
				var transform := Transform3D(Basis.IDENTITY, Vector3(x, y, z))
				mm.set_instance_transform(i, transform)
				mm.set_instance_color(i, palette[posmod(i * 5 + tier * 2, palette.size())])
			crowd.multimesh = mm
			crowd.material_override = crowd_material
			add_child(crowd)

func _build_pitch_details() -> void:
	# Subtle alternating mowing bands and proper match markings.
	for strip in range(10):
		var strip_mesh := _box_visual_node(Vector3(FIELD_WIDTH - 0.12, 0.006, FIELD_LENGTH / 10.0), Vector3(0.0, -0.012, -FIELD_LENGTH / 2.0 + (float(strip) + 0.5) * FIELD_LENGTH / 10.0), Color(0.10, 0.39, 0.16) if strip % 2 == 0 else Color(0.075, 0.32, 0.13))
		add_child(strip_mesh)
	_add_pitch_line(Vector3(0.0, 0.012, 0.0), Vector3(9.15, 0.018, 0.045))
	_add_pitch_line(Vector3(0.0, 0.012, -FIELD_LENGTH / 2.0 + 3.2), Vector3(15.0, 0.018, 0.045))
	_add_pitch_line(Vector3(0.0, 0.012, FIELD_LENGTH / 2.0 - 3.2), Vector3(15.0, 0.018, 0.045))
	_add_pitch_line(Vector3(-7.5, 0.012, -FIELD_LENGTH / 2.0 + 1.6), Vector3(0.045, 0.018, 6.4))
	_add_pitch_line(Vector3(7.5, 0.012, -FIELD_LENGTH / 2.0 + 1.6), Vector3(0.045, 0.018, 6.4))
	_add_pitch_line(Vector3(-7.5, 0.012, FIELD_LENGTH / 2.0 - 1.6), Vector3(0.045, 0.018, 6.4))
	_add_pitch_line(Vector3(7.5, 0.012, FIELD_LENGTH / 2.0 - 1.6), Vector3(0.045, 0.018, 6.4))
	var centre_ring := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 4.48
	ring.outer_radius = 4.54
	centre_ring.mesh = ring
	centre_ring.position.y = 0.015
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.9, 0.94, 0.88)
	centre_ring.material_override = ring_mat
	add_child(centre_ring)

func _build_advertising() -> void:
	# Illuminated-style perimeter boards give the stadium a broadcast-match feel.
	for side in [-1.0, 1.0]:
		for section in range(5):
			var board := _box_visual_node(Vector3(0.08, 0.72, 5.7), Vector3(side * 10.25, 0.48, -12.0 + float(section) * 6.0), Color(0.025, 0.12, 0.22))
			add_child(board)
			var stripe := _box_visual_node(Vector3(0.095, 0.055, 5.45), Vector3(side * 10.20, 0.78, -12.0 + float(section) * 6.0), Color(0.05, 0.55, 0.95))
			add_child(stripe)

func _build_floodlights() -> void:
	# Four high-mounted floodlight banks; keep light count low for Quest.
	for side in [-1.0, 1.0]:
		for end in [-1.0, 1.0]:
			var mast := _box_visual_node(Vector3(0.18, 5.4, 0.18), Vector3(side * 12.1, 6.5, end * 15.8), Color(0.12, 0.14, 0.19))
			add_child(mast)
			var bank := _box_visual_node(Vector3(1.55, 0.48, 0.22), Vector3(side * 12.1, 9.25, end * 15.8), Color(0.72, 0.84, 1.0))
			add_child(bank)
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(side * 12.1, 8.9, end * 15.8)
			lamp.light_color = Color(0.72, 0.82, 1.0)
			lamp.light_energy = 1.0
			lamp.omni_range = 19.0
			lamp.omni_attenuation = 1.4
			add_child(lamp)

func _build_goal(center: Vector3) -> void:
	# Detailed One Touch goal: rounded metal frame, braced rear supports and
	# a visible rope-style net grid. Keep the simple collision volumes stable.
	var goal_root := Node3D.new()
	goal_root.name = "DetailedGoal"
	goal_root.position = center
	add_child(goal_root)

	var width := 7.32
	var height := 2.44
	var depth := 1.85
	var post_radius := 0.06
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = Color(0.94, 0.96, 0.93)
	frame_material.metallic = 0.18
	frame_material.roughness = 0.28
	var net_material := StandardMaterial3D.new()
	net_material.albedo_color = Color(0.78, 0.88, 0.91, 0.72)
	net_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Rounded front frame and rear supports.
	_add_goal_tube(goal_root, Vector3(-width * 0.5, 0.0, 0.0), Vector3(-width * 0.5, height, 0.0), post_radius, frame_material)
	_add_goal_tube(goal_root, Vector3(width * 0.5, 0.0, 0.0), Vector3(width * 0.5, height, 0.0), post_radius, frame_material)
	_add_goal_tube(goal_root, Vector3(-width * 0.5, height, 0.0), Vector3(width * 0.5, height, 0.0), post_radius, frame_material)
	for side in [-1.0, 1.0]:
		_add_goal_tube(goal_root, Vector3(side * width * 0.5, 0.0, 0.0), Vector3(side * width * 0.5, 0.0, -depth), 0.035, frame_material)
		_add_goal_tube(goal_root, Vector3(side * width * 0.5, height, 0.0), Vector3(side * width * 0.5, height, -depth), 0.035, frame_material)
		_add_goal_tube(goal_root, Vector3(side * width * 0.5, 0.0, -depth), Vector3(side * width * 0.5, height, -depth), 0.035, frame_material)
	_add_goal_tube(goal_root, Vector3(-width * 0.5, height, -depth), Vector3(width * 0.5, height, -depth), 0.035, frame_material)
	_add_goal_tube(goal_root, Vector3(-width * 0.5, 0.0, -depth), Vector3(width * 0.5, 0.0, -depth), 0.035, frame_material)

	# Fine square net: back panel, both side panels and roof.
	for row in range(1, 13):
		var y := height * float(row) / 13.0
		_add_goal_tube(goal_root, Vector3(-width * 0.5, y, -depth), Vector3(width * 0.5, y, -depth), 0.006, net_material)
	for column in range(1, 25):
		var x := -width * 0.5 + width * float(column) / 25.0
		_add_goal_tube(goal_root, Vector3(x, 0.0, -depth), Vector3(x, height, -depth), 0.006, net_material)
	for side in [-1.0, 1.0]:
		for row in range(1, 9):
			var y := height * float(row) / 9.0
			_add_goal_tube(goal_root, Vector3(side * width * 0.5, y, 0.0), Vector3(side * width * 0.5, y, -depth), 0.006, net_material)
		for column in range(1, 7):
			var z := -depth * float(column) / 7.0
			_add_goal_tube(goal_root, Vector3(side * width * 0.5, 0.0, z), Vector3(side * width * 0.5, height, z), 0.006, net_material)
	for column in range(1, 25):
		var x := -width * 0.5 + width * float(column) / 25.0
		_add_goal_tube(goal_root, Vector3(x, height, 0.0), Vector3(x, height, -depth), 0.006, net_material)

	# Preserve the existing goal collision dimensions for reliable scoring.
	var collision_center := center
	var post_shape_size := Vector3(0.12, height, 0.12)
	for x in [-width * 0.5, width * 0.5]:
		var post_body := _box_body("GoalPostCollision", post_shape_size, collision_center + Vector3(x, height * 0.5, 0.0), Color.WHITE)
		post_body.visible = false
	var bar_body := _box_body("CrossbarCollision", Vector3(width, 0.12, 0.12), collision_center + Vector3(0.0, height, 0.0), Color.WHITE)
	bar_body.visible = false

func _add_goal_tube(parent: Node3D, from_point: Vector3, to_point: Vector3, radius: float, material: Material) -> void:
	var direction := to_point - from_point
	var length := direction.length()
	if length < 0.001:
		return
	var tube := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 8
	tube.mesh = mesh
	tube.position = (from_point + to_point) * 0.5
	tube.quaternion = Quaternion(Vector3.UP, direction.normalized())
	tube.material_override = material
	parent.add_child(tube)

func _build_player_rig() -> void:
	xr_origin = XROrigin3D.new()
	xr_origin.name = "XROrigin3D"
	xr_origin.position = Vector3(0, 0, 9) # Player kickoff spawn inside the London Stadium bowl.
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
	# OpenXR exposes the standard tracked hand pose under the name "default".
	# Using "default_pose" leaves the controller without the expected pose data.
	controller.pose = &"default"
	parent.add_child(controller)
	# Controllers are tracking inputs only; the matching virtual boot is parented
	# to this tracked pose so each hand directly controls one foot.
	return controller

func _build_avatar() -> void:
	avatar_root = Node3D.new()
	avatar_root.name = "TrackedPlayerBody"
	xr_origin.add_child(avatar_root)
	# Stylised footballer silhouette: shirt, shorts, sleeves, socks and boots.
	avatar_torso = _capsule_visual(Vector3(0.0, -0.42, 0.0), Vector3(0.48, 0.76, 0.44), Color(0.035, 0.20, 0.78))
	avatar_root.add_child(avatar_torso)
	avatar_shorts = _box_visual_node(Vector3(0.43, 0.27, 0.34), Vector3(0.0, 0.82, 0.0), Color(0.035, 0.045, 0.075))
	avatar_root.add_child(avatar_shorts)
	left_thigh = _capsule_visual(Vector3(-0.13, 0.48, 0.0), Vector3(0.19, 0.48, 0.19), Color(0.055, 0.065, 0.09))
	right_thigh = _capsule_visual(Vector3(0.13, 0.48, 0.0), Vector3(0.19, 0.48, 0.19), Color(0.055, 0.065, 0.09))
	left_leg = _capsule_visual(Vector3(-0.13, 0.16, 0.0), Vector3(0.145, 0.42, 0.145), Color(0.93, 0.94, 0.91))
	right_leg = _capsule_visual(Vector3(0.13, 0.16, 0.0), Vector3(0.145, 0.42, 0.145), Color(0.93, 0.94, 0.91))
	left_knee_joint = _sphere_visual(Vector3(-0.13, 0.30, 0.0), 0.095, Color(0.055, 0.065, 0.09))
	right_knee_joint = _sphere_visual(Vector3(0.13, 0.30, 0.0), 0.095, Color(0.055, 0.065, 0.09))
	for leg_part in [left_thigh, right_thigh, left_leg, right_leg, left_knee_joint, right_knee_joint]:
		avatar_root.add_child(leg_part)
	# Keep one continuous sock/leg per side. The knee joints and duplicate
	# thigh pieces stay hidden; the visible leg stretches directly to its boot.
	left_thigh.visible = false
	right_thigh.visible = false
	left_knee_joint.visible = false
	right_knee_joint.visible = false
	left_leg.visible = true
	right_leg.visible = true
	avatar_left_sleeve = _capsule_visual(Vector3(-0.30, 0.95, 0.0), Vector3(0.19, 0.43, 0.19), Color(0.035, 0.20, 0.78))
	avatar_left_sleeve.rotation.z = -0.28
	avatar_root.add_child(avatar_left_sleeve)
	avatar_right_sleeve = _capsule_visual(Vector3(0.30, 0.95, 0.0), Vector3(0.19, 0.43, 0.19), Color(0.035, 0.20, 0.78))
	avatar_right_sleeve.rotation.z = 0.28
	avatar_root.add_child(avatar_right_sleeve)
	avatar_left_arm = _capsule_visual(Vector3(-0.36, 0.65, 0.0), Vector3(0.105, 0.40, 0.105), Color(0.67, 0.46, 0.34))
	avatar_left_arm.rotation.z = -0.12
	avatar_root.add_child(avatar_left_arm)
	avatar_right_arm = _capsule_visual(Vector3(0.36, 0.65, 0.0), Vector3(0.105, 0.40, 0.105), Color(0.67, 0.46, 0.34))
	avatar_right_arm.rotation.z = 0.12
	avatar_root.add_child(avatar_right_arm)
	avatar_head = _sphere_visual(Vector3(0.0, 0.08, 0.0), 0.16, Color(0.72, 0.52, 0.38))
	avatar_root.add_child(avatar_head)
	avatar_neck = _capsule_visual(Vector3(0.0, 1.34, 0.0), Vector3(0.13, 0.18, 0.13), Color(0.67, 0.46, 0.34))
	avatar_root.add_child(avatar_neck)
	# HALFTIME rig: each tracked hand carries its own virtual football boot.
	# The original HALFTIME project parents the boot directly to the matching
	# XR controller with a fixed foot-height offset; no IK leg animation.
	left_foot_visual = _build_halftime_boot(left_controller)
	right_foot_visual = _build_halftime_boot(right_controller)
	# Jersey collar, front sponsor panel, chest crest and sleeve trim.
	var collar := _capsule_visual(Vector3(0.0, 0.0, -0.19), Vector3(0.17, 0.07, 0.07), Color(0.92, 0.92, 0.88))
	collar.rotation.x = PI / 2.0
	avatar_torso.add_child(collar)
	avatar_chelmsford_badge = Sprite3D.new()
	avatar_chelmsford_badge.name = "ChelmsfordCityClubCrest"
	avatar_chelmsford_badge.texture = load("res://chelmsford_city_badge.svg") as Texture2D
	avatar_chelmsford_badge.pixel_size = 0.00022
	avatar_chelmsford_badge.position = Vector3(-0.14, 0.12, -0.235)
	avatar_chelmsford_badge.shaded = false
	avatar_chelmsford_badge.visible = false
	avatar_torso.add_child(avatar_chelmsford_badge)
	var sponsor := _box_visual_node(Vector3(0.19, 0.16, 0.018), Vector3(0.055, -0.06, -0.226), Color(0.9, 0.93, 1.0))
	avatar_torso.add_child(sponsor)
	for sleeve in [avatar_left_sleeve, avatar_right_sleeve]:
		var cuff := _capsule_visual(Vector3(0.0, -0.17, 0.0), Vector3(0.195, 0.055, 0.195), Color(0.92, 0.92, 0.88))
		sleeve.add_child(cuff)
	# Hair cap and simple face details are parented to the head so they follow it.
	var hair := _sphere_visual(Vector3(0.0, 0.105, 0.0), 0.163, Color(0.12, 0.075, 0.045))
	avatar_head.add_child(hair)
	var face := _sphere_visual(Vector3(0.0, -0.015, -0.137), 0.105, Color(0.72, 0.52, 0.38))
	avatar_head.add_child(face)
	for eye_x in [-0.038, 0.038]:
		var eye := _sphere_visual(Vector3(eye_x, 0.0, -0.235), 0.012, Color(0.035, 0.025, 0.02))
		avatar_head.add_child(eye)

func _capsule_visual(at: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = dimensions.x * 0.5
	mesh.height = dimensions.y
	visual.mesh = mesh
	visual.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.72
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

func _cylinder_visual(at: Vector3, top_radius: float, bottom_radius: float, height: float, tint: Color) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 2
	visual.mesh = mesh
	visual.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.62
	visual.material_override = mat
	return visual

func _build_vr_menu() -> void:
	vr_menu = Node3D.new()
	vr_menu.name = "WorldSpaceVRHub"
	add_child(vr_menu)
	vr_menu.global_transform = xr_camera.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, -0.04, -1.75))
	_build_vr_lobby_environment()
	var panel := MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(3.45, 4.0, 0.05)
	panel.mesh = panel_mesh
	var panel_mat := StandardMaterial3D.new()
	panel_mat.albedo_color = Color(0.012, 0.026, 0.044, 0.985)
	panel_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	panel_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	panel.material_override = panel_mat
	vr_menu.add_child(panel)
	for edge in [-1.0, 1.0]:
		var trim := _box_visual_node(Vector3(0.025, 3.8, 0.018), Vector3(edge * 1.69, 0.0, -0.045), Color(0.025, 0.48, 0.88))
		vr_menu.add_child(trim)
	var header_backplate := _box_visual_node(Vector3(3.12, 0.48, 0.025), Vector3(0.0, 1.39, -0.052), Color(0.025, 0.075, 0.12))
	vr_menu.add_child(header_backplate)
	var header_line := _box_visual_node(Vector3(3.05, 0.018, 0.02), Vector3(0.0, 1.12, -0.055), Color(0.10, 0.62, 0.92))
	vr_menu.add_child(header_line)
	var logo := Sprite3D.new()
	logo.name = "OneTouchVRLogo"
	logo.texture = load("res://one_touch_logo.svg") as Texture2D
	logo.pixel_size = 0.00135
	logo.position = Vector3(-1.36, 1.43, -0.065)
	logo.shaded = false
	vr_menu.add_child(logo)
	var brand := Label3D.new()
	brand.name = "OneTouchMenuBrand"
	brand.text = "ONE TOUCH"
	brand.font_size = 42
	brand.pixel_size = 0.0015
	brand.position = Vector3(-0.82, 1.43, -0.07)
	brand.modulate = Color(0.96, 0.98, 1.0)
	brand.shaded = false
	vr_menu.add_child(brand)
	var subtitle := Label3D.new()
	subtitle.name = "OneTouchMenuSubtitle"
	subtitle.text = "VR FOOTBALL  •  PLAYER HUB"
	subtitle.font_size = 19
	subtitle.pixel_size = 0.00145
	subtitle.position = Vector3(-1.42, 1.20, -0.07)
	subtitle.modulate = Color(0.42, 0.72, 0.92)
	subtitle.shaded = false
	vr_menu.add_child(subtitle)
	menu_label = Label3D.new()
	menu_label.name = "OneTouchMenuStatus"
	menu_label.position = Vector3(-1.43, 0.91, -0.11)
	menu_label.font_size = 23
	menu_label.pixel_size = 0.0015
	menu_label.modulate = Color(0.91, 0.95, 1.0)
	menu_label.shaded = false
	menu_label.no_depth_test = true
	vr_menu.add_child(menu_label)
	_build_physical_menu_cards()
	_build_trophy_room_display()
	_update_menu_text()
	menu_open = true
	vr_menu.visible = true



func _build_trophy_room_display() -> void:
	# Original low-poly football awards built from Godot primitives.
	# These are original One Touch designs, not exact branded trophy replicas.
	trophy_room_root = Node3D.new()
	trophy_room_root.name = "OneTouchTrophyRoom"
	trophy_room_root.position = Vector3(0.0, 0.0, 0.10)
	vr_menu.add_child(trophy_room_root)
	var columns := [-1.22, -0.41, 0.41, 1.22]
	var rows := [0.12, -0.78]
	for i in range(TROPHY_NAMES.size()):
		var row := int(i / 4)
		var column := i % 4
		var display := Node3D.new()
		display.name = "Award_" + str(i + 1)
		display.position = Vector3(columns[column], rows[row], 0.0)
		trophy_room_root.add_child(display)
		trophy_display_nodes.append(display)
		trophy_home_transforms.append(display.transform)
		var gold := Color(0.92, 0.66, 0.16) if i != 3 else Color(0.78, 0.82, 0.88)
		var metal := StandardMaterial3D.new()
		metal.albedo_color = gold
		metal.metallic = 0.82
		metal.roughness = 0.24
		var dark_metal := StandardMaterial3D.new()
		dark_metal.albedo_color = Color(0.055, 0.075, 0.10)
		dark_metal.metallic = 0.42
		dark_metal.roughness = 0.38
		var podium := MeshInstance3D.new()
		podium.name = "DisplayStand"
		var podium_mesh := BoxMesh.new()
		podium_mesh.size = Vector3(0.36, 0.085, 0.25)
		podium.mesh = podium_mesh
		podium.position = Vector3(0.0, -0.29, 0.0)
		podium.material_override = dark_metal
		display.add_child(podium)
		trophy_room_stands.append(podium)
		var trim := MeshInstance3D.new()
		var trim_mesh := BoxMesh.new()
		trim_mesh.size = Vector3(0.35, 0.018, 0.26)
		trim.mesh = trim_mesh
		trim.position = Vector3(0.0, -0.235, 0.0)
		trim.material_override = metal
		display.add_child(trim)
		if i == 0:
			# Ballon d'Or-inspired golden football on a sculpted pedestal.
			var stem_mesh := CylinderMesh.new()
			stem_mesh.top_radius = 0.045
			stem_mesh.bottom_radius = 0.075
			stem_mesh.height = 0.18
			var stem := MeshInstance3D.new()
			stem.mesh = stem_mesh
			stem.position.y = -0.095
			stem.material_override = metal
			display.add_child(stem)
			var ball_mesh := SphereMesh.new()
			ball_mesh.radius = 0.13
			ball_mesh.height = 0.26
			var ball_piece := MeshInstance3D.new()
			ball_piece.mesh = ball_mesh
			ball_piece.position.y = 0.075
			ball_piece.material_override = metal
			display.add_child(ball_piece)
			for seam in range(5):
				var seam_piece := MeshInstance3D.new()
				var seam_mesh := BoxMesh.new()
				seam_mesh.size = Vector3(0.008, 0.16, 0.012)
				seam_piece.mesh = seam_mesh
				seam_piece.position = Vector3(sin(float(seam) * TAU / 5.0) * 0.09, 0.075, cos(float(seam) * TAU / 5.0) * 0.09)
				seam_piece.rotation.y = float(seam) * TAU / 5.0
				seam_piece.material_override = dark_metal
				display.add_child(seam_piece)
		elif i == 6:
			# Golden Boot: a simple boot silhouette on a small plinth.
			var heel := MeshInstance3D.new()
			var heel_mesh := BoxMesh.new()
			heel_mesh.size = Vector3(0.12, 0.13, 0.13)
			heel.mesh = heel_mesh
			heel.position = Vector3(0.0, -0.09, 0.055)
			heel.material_override = metal
			display.add_child(heel)
			var toe := MeshInstance3D.new()
			var toe_mesh := SphereMesh.new()
			toe_mesh.radius = 0.105
			toe_mesh.height = 0.14
			toe.mesh = toe_mesh
			toe.scale = Vector3(0.72, 0.72, 1.45)
			toe.position = Vector3(0.0, -0.13, -0.065)
			toe.material_override = metal
			display.add_child(toe)
			var ankle := MeshInstance3D.new()
			var ankle_mesh := BoxMesh.new()
			ankle_mesh.size = Vector3(0.12, 0.18, 0.11)
			ankle.mesh = ankle_mesh
			ankle.position = Vector3(0.0, 0.015, 0.085)
			ankle.material_override = metal
			display.add_child(ankle)
		elif i == 7:
			# Golden Glove: palm and four raised fingers plus thumb.
			var palm := MeshInstance3D.new()
			var palm_mesh := BoxMesh.new()
			palm_mesh.size = Vector3(0.19, 0.18, 0.075)
			palm.mesh = palm_mesh
			palm.position.y = 0.0
			palm.material_override = metal
			display.add_child(palm)
			for finger in range(4):
				var finger_piece := MeshInstance3D.new()
				var finger_mesh := CylinderMesh.new()
				finger_mesh.top_radius = 0.022
				finger_mesh.bottom_radius = 0.027
				finger_mesh.height = 0.16 + (0.025 if finger == 1 or finger == 2 else 0.0)
				finger_piece.mesh = finger_mesh
				finger_piece.position = Vector3(-0.07 + float(finger) * 0.047, 0.16, 0.0)
				finger_piece.material_override = metal
				display.add_child(finger_piece)
			var thumb := MeshInstance3D.new()
			var thumb_mesh := BoxMesh.new()
			thumb_mesh.size = Vector3(0.055, 0.13, 0.07)
			thumb.mesh = thumb_mesh
			thumb.position = Vector3(-0.13, 0.035, 0.0)
			thumb.rotation.z = deg_to_rad(-32.0)
			thumb.material_override = metal
			display.add_child(thumb)
		else:
			# Original cup silhouette with handles, stem and a stepped base.
			var cup_mesh := CylinderMesh.new()
			cup_mesh.top_radius = 0.14 if i != 1 else 0.12
			cup_mesh.bottom_radius = 0.075
			cup_mesh.height = 0.19
			var cup := MeshInstance3D.new()
			cup.mesh = cup_mesh
			cup.position.y = 0.105
			cup.material_override = metal
			display.add_child(cup)
			var stem_mesh := CylinderMesh.new()
			stem_mesh.top_radius = 0.045
			stem_mesh.bottom_radius = 0.06
			stem_mesh.height = 0.13
			var stem := MeshInstance3D.new()
			stem.mesh = stem_mesh
			stem.position.y = -0.055
			stem.material_override = metal
			display.add_child(stem)
			var foot_mesh := CylinderMesh.new()
			foot_mesh.top_radius = 0.095
			foot_mesh.bottom_radius = 0.11
			foot_mesh.height = 0.055
			var foot := MeshInstance3D.new()
			foot.mesh = foot_mesh
			foot.position.y = -0.145
			foot.material_override = metal
			display.add_child(foot)
			var handle_mesh := TorusMesh.new()
			handle_mesh.inner_radius = 0.052
			handle_mesh.outer_radius = 0.075
			handle_mesh.rings = 12
			handle_mesh.ring_segments = 8
			for side in [-1.0, 1.0]:
				var handle := MeshInstance3D.new()
				handle.mesh = handle_mesh
				handle.position = Vector3(side * 0.14, 0.13, 0.0)
				handle.scale = Vector3(0.78, 1.0, 0.72)
				handle.material_override = metal
				display.add_child(handle)
		var nameplate := Label3D.new()
		nameplate.text = TROPHY_NAMES[i]
		nameplate.font_size = 11
		nameplate.pixel_size = 0.00125
		nameplate.position = Vector3(-0.17, -0.22, 0.14)
		nameplate.modulate = Color(0.94, 0.96, 1.0)
		nameplate.shaded = false
		display.add_child(nameplate)
	trophy_room_root.visible = false
	_update_trophy_room_display()

func _update_trophy_room_display() -> void:
	for i in range(trophy_room_stands.size()):
		var stand := trophy_room_stands[i]
		var material := stand.material_override as StandardMaterial3D
		if material:
			material.emission_enabled = i == trophy_selected
			material.emission = Color(0.025, 0.24, 0.42) if i == trophy_selected else Color.BLACK


func _update_trophy_grab() -> void:
	# Grip either controller to lift the closest award; release to put it back.
	if held_trophy != null:
		var grip_value := held_trophy_controller.get_float(&"grip") if held_trophy_controller != null else 0.0
		if grip_value < 0.35:
			held_trophy.reparent(trophy_room_root, true)
			if held_trophy_index >= 0 and held_trophy_index < trophy_home_transforms.size():
				held_trophy.transform = trophy_home_transforms[held_trophy_index]
			held_trophy = null
			held_trophy_controller = null
			held_trophy_index = -1
		return
	var left_grip := left_controller.get_float(&"grip")
	var right_grip := right_controller.get_float(&"grip")
	if left_grip < 0.65 and right_grip < 0.65:
		return
	var controller: XRController3D = left_controller if left_grip >= right_grip else right_controller
	var nearest_index := -1
	var nearest_distance := 0.38
	for i in range(trophy_display_nodes.size()):
		var candidate := trophy_display_nodes[i]
		if candidate == null or not is_instance_valid(candidate):
			continue
		var distance := candidate.global_position.distance_to(controller.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = i
	if nearest_index < 0:
		return
	held_trophy_index = nearest_index
	held_trophy = trophy_display_nodes[nearest_index]
	held_trophy_controller = controller
	held_trophy.reparent(controller, true)
	held_trophy.position = Vector3(0.0, -0.04, -0.20)
	held_trophy.rotation = Vector3.ZERO
	held_trophy.scale = Vector3.ONE * 0.82

func _build_halftime_boot(controller: XRController3D) -> Node3D:
	# A controller-tracked boot with a rounded upper, shaped toe, heel,
	# visible laces and lightweight studs. The whole boot follows its controller.
	var boot_root := Node3D.new()
	boot_root.name = "TrackedVirtualBoot"
	boot_root.position = Vector3(0.0, -0.72, -0.12)
	controller.add_child(boot_root)
	var boot_material := _make_boot_material(Color(0.035, 0.045, 0.06))
	var upper := MeshInstance3D.new()
	var upper_mesh := CapsuleMesh.new()
	upper_mesh.radius = 0.078
	upper_mesh.height = 0.30
	upper.mesh = upper_mesh
	upper.rotation_degrees.x = 90.0
	upper.position = Vector3(0.0, 0.005, -0.035)
	upper.material_override = boot_material
	boot_root.add_child(upper)
	var toe := MeshInstance3D.new()
	var toe_mesh := SphereMesh.new()
	toe_mesh.radius = 0.083
	toe_mesh.height = 0.12
	toe.mesh = toe_mesh
	toe.scale = Vector3(1.0, 0.72, 1.15)
	toe.position = Vector3(0.0, -0.005, -0.145)
	toe.material_override = boot_material
	boot_root.add_child(toe)
	var heel := MeshInstance3D.new()
	var heel_mesh := SphereMesh.new()
	heel_mesh.radius = 0.067
	heel_mesh.height = 0.12
	heel.mesh = heel_mesh
	heel.scale = Vector3(1.0, 0.85, 0.9)
	heel.position = Vector3(0.0, 0.0, 0.095)
	heel.material_override = boot_material
	boot_root.add_child(heel)
	for lace_index in range(4):
		var lace := _box_visual_node(Vector3(0.075, 0.008, 0.012), Vector3(0.0, 0.067, -0.105 + float(lace_index) * 0.04), Color(0.82, 0.85, 0.88))
		boot_root.add_child(lace)
	var sole := MeshInstance3D.new()
	var sole_mesh := BoxMesh.new()
	sole_mesh.size = Vector3(0.18, 0.035, 0.31)
	sole.mesh = sole_mesh
	sole.position = Vector3(0.0, -0.065, -0.035)
	sole.material_override = _make_boot_material(Color(0.10, 0.11, 0.13))
	boot_root.add_child(sole)
	# Contrasting side detailing gives the tracked boot a cleaner football-boot silhouette.
	var side_trim_material := _make_boot_material(Color(0.06, 0.48, 0.92))
	for side in [-1.0, 1.0]:
		var side_trim := MeshInstance3D.new()
		var side_trim_mesh := BoxMesh.new()
		side_trim_mesh.size = Vector3(0.012, 0.018, 0.19)
		side_trim.mesh = side_trim_mesh
		side_trim.position = Vector3(side * 0.076, 0.018, -0.045)
		side_trim.material_override = side_trim_material
		boot_root.add_child(side_trim)
	for stud_index in range(5):
		var stud := MeshInstance3D.new()
		var stud_mesh := CylinderMesh.new()
		stud_mesh.top_radius = 0.009
		stud_mesh.bottom_radius = 0.014
		stud_mesh.height = 0.025
		stud_mesh.radial_segments = 8
		stud.mesh = stud_mesh
		stud.position = Vector3(0.0 if stud_index % 2 == 0 else 0.045, -0.091, -0.13 + float(stud_index) * 0.052)
		stud.material_override = _make_boot_material(Color(0.035, 0.04, 0.05))
		boot_root.add_child(stud)
	# Return the boot root, not just the upper mesh. All tracking, leg anchoring,
	# network replication and kick collision checks now use the same foot origin.
	return boot_root

func _build_loading_screen() -> void:
	if xr_camera == null:
		return
	loading_screen = Node3D.new()
	loading_screen.name = "OneTouchLoadingScreen"
	loading_screen.position = Vector3(0.0, 0.0, -1.35)
	xr_camera.add_child(loading_screen)
	var panel := _box_visual_node(Vector3(2.5, 1.35, 0.045), Vector3.ZERO, Color(0.008, 0.018, 0.035))
	loading_screen.add_child(panel)
	var accent := _box_visual_node(Vector3(2.35, 0.025, 0.02), Vector3(0.0, 0.57, -0.035), Color(0.035, 0.48, 0.88))
	loading_screen.add_child(accent)
	loading_title = Label3D.new()
	loading_title.text = "ONE TOUCH VR"
	loading_title.font_size = 42
	loading_title.pixel_size = 0.0017
	loading_title.position = Vector3(-1.08, 0.20, -0.045)
	loading_title.modulate = Color(0.96, 0.98, 1.0)
	loading_title.shaded = false
	loading_screen.add_child(loading_title)
	loading_detail = Label3D.new()
	loading_detail.text = "Preparing the stadium..."
	loading_detail.font_size = 22
	loading_detail.pixel_size = 0.0015
	loading_detail.position = Vector3(-1.08, -0.16, -0.045)
	loading_detail.modulate = Color(0.58, 0.76, 0.9)
	loading_detail.shaded = false
	loading_screen.add_child(loading_detail)
	var track := _box_visual_node(Vector3(1.65, 0.055, 0.025), Vector3(0.0, -0.48, -0.04), Color(0.07, 0.12, 0.18))
	loading_screen.add_child(track)
	loading_progress = _box_visual_node(Vector3(1.48, 0.035, 0.012), Vector3(-0.085, -0.48, -0.058), Color(0.04, 0.52, 0.95))
	loading_screen.add_child(loading_progress)
	loading_screen.visible = false

func _set_loading_screen(is_visible: bool, title: String = "LOADING", detail: String = "Please wait...") -> void:
	if loading_screen == null:
		return
	loading_screen.visible = is_visible
	if loading_title:
		loading_title.text = title
	if loading_detail:
		loading_detail.text = detail
	if loading_progress:
		loading_progress.visible = is_visible

func _make_boot_material(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.68
	return material



func _capture_photo() -> void:
	# Save a clean in-game viewpoint capture inside One Touch app storage.
	# Quest Gallery export still requires a native Android MediaStore bridge.
	var was_visible := vr_menu.visible
	vr_menu.visible = false
	await RenderingServer.frame_post_draw
	var photo := get_viewport().get_texture().get_image()
	var folder := "user://photos"
	var dir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if dir_error != OK and dir_error != ERR_ALREADY_EXISTS:
		creator_status = "PHOTO SAVE FAILED"
		menu_notice = "PHOTO SAVE FAILED. Please try again."
	else:
		var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
		var path := folder + "/OneTouch_" + stamp + ".png"
		var save_error := photo.save_png(path)
		if save_error == OK:
			creator_status = "PHOTO SAVED: " + path
			menu_notice = "PHOTO SAVED INSIDE ONE TOUCH VR\n" + path
		else:
			creator_status = "PHOTO SAVE FAILED"
			menu_notice = "PHOTO SAVE FAILED. Please try again."
	vr_menu.visible = was_visible
	menu_open = was_visible
	_update_menu_text()

func _build_vr_lobby_environment() -> void:
	# A small physical changing-room space around the hub; these are world
	# objects, not a screen overlay, so players can look around them in VR.
	var floor := _box_visual_node(Vector3(5.2, 0.12, 4.2), Vector3(0, -1.12, 0.85), Color(0.035, 0.055, 0.075))
	floor.name = "VRLobbyFloor"
	vr_menu.add_child(floor)
	var back_wall := _box_visual_node(Vector3(5.2, 3.2, 0.12), Vector3(0, 0.48, 1.95), Color(0.018, 0.035, 0.06))
	back_wall.name = "VRLobbyBackWall"
	vr_menu.add_child(back_wall)
	var left_wall := _box_visual_node(Vector3(0.12, 3.2, 4.0), Vector3(-2.55, 0.48, 0.0), Color(0.025, 0.045, 0.07))
	vr_menu.add_child(left_wall)
	var right_wall := _box_visual_node(Vector3(0.12, 3.2, 4.0), Vector3(2.55, 0.48, 0.0), Color(0.025, 0.045, 0.07))
	vr_menu.add_child(right_wall)
	var floor_line := _box_visual_node(Vector3(4.8, 0.018, 0.035), Vector3(0, -1.045, -0.35), Color(0.04, 0.42, 0.72))
	vr_menu.add_child(floor_line)
	var ceiling_strip := _box_visual_node(Vector3(3.4, 0.035, 0.12), Vector3(0, 1.72, 0.65), Color(0.05, 0.48, 0.82))
	vr_menu.add_child(ceiling_strip)
func _build_physical_menu_cards() -> void:
	# Eight large, physical menu tiles arranged as a two-row VR control deck.
	var card_positions := [
		Vector3(-0.83, 0.43, -0.075), Vector3(0.83, 0.43, -0.075),
		Vector3(-0.83, -0.12, -0.075), Vector3(0.83, -0.12, -0.075),
		Vector3(-0.83, -0.67, -0.075), Vector3(0.83, -0.67, -0.075),
		Vector3(-0.83, -1.22, -0.075), Vector3(0.83, -1.22, -0.075),
		Vector3(-0.83, -1.77, -0.075), Vector3(0.83, -1.77, -0.075)
	]
	for i in range(vr_menu_card_items.size()):
		var card := MeshInstance3D.new()
		var card_mesh := BoxMesh.new()
		card_mesh.size = Vector3(1.55, 0.45, 0.055)
		card.mesh = card_mesh
		card.position = card_positions[i]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.018, 0.043, 0.070)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		card.material_override = mat
		vr_menu.add_child(card)
		var card_accent := _box_visual_node(Vector3(0.035, 0.34, 0.018), Vector3(-0.735, 0.0, -0.039), Color(0.08, 0.58, 0.88))
		card.add_child(card_accent)
		var text_label := Label3D.new()
		text_label.text = "›  " + vr_menu_card_items[i]
		text_label.font_size = 40
		text_label.pixel_size = 0.00165
		text_label.position = Vector3(-0.72, -0.11, -0.036)
		text_label.modulate = Color(0.96, 0.98, 1.0)
		card.add_child(text_label)
		vr_menu_cards.append(card)
	vr_menu_pointer = MeshInstance3D.new()
	var pointer_mesh := SphereMesh.new()
	pointer_mesh.radius = 0.035
	pointer_mesh.height = 0.07
	vr_menu_pointer.mesh = pointer_mesh
	var pointer_mat := StandardMaterial3D.new()
	pointer_mat.albedo_color = Color(0.15, 0.85, 1.0)
	pointer_mat.emission_enabled = true
	pointer_mat.emission = Color(0.05, 0.55, 0.9)
	vr_menu_pointer.material_override = pointer_mat
	vr_menu_pointer.visible = false
	vr_menu.add_child(vr_menu_pointer)
	vr_menu_pointer_beam = MeshInstance3D.new()
	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.004
	beam_mesh.bottom_radius = 0.006
	beam_mesh.height = 1.0
	vr_menu_pointer_beam.mesh = beam_mesh
	var beam_mat := StandardMaterial3D.new()
	beam_mat.albedo_color = Color(0.12, 0.78, 1.0, 0.82)
	beam_mat.emission_enabled = true
	beam_mat.emission = Color(0.04, 0.35, 0.65)
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vr_menu_pointer_beam.material_override = beam_mat
	vr_menu_pointer_beam.visible = false
	vr_menu.add_child(vr_menu_pointer_beam)

func _update_vr_menu_pointer() -> void:
	pointer_hovered_item = -1
	if not menu_open or right_controller == null or vr_menu_cards.is_empty():
		if vr_menu_pointer:
			vr_menu_pointer.visible = false
		if vr_menu_pointer_beam:
			vr_menu_pointer_beam.visible = false
		return
	# Cast from the right controller's forward axis onto the front face of the
	# menu tiles. The beam and end-dot are both drawn in menu-local space.
	var local_origin := vr_menu.to_local(right_controller.global_position)
	var local_direction := vr_menu.global_basis.inverse() * (-right_controller.global_transform.basis.z)
	if absf(local_direction.z) < 0.0001:
		vr_menu_pointer.visible = false
		vr_menu_pointer_beam.visible = false
		return
	var distance := (-0.105 - local_origin.z) / local_direction.z
	if distance <= 0.0:
		vr_menu_pointer.visible = false
		vr_menu_pointer_beam.visible = false
		return
	var hit := local_origin + local_direction * distance
	var panel_hit := hit.x >= -1.62 and hit.x <= 1.62 and hit.y >= -1.98 and hit.y <= 1.92
	vr_menu_pointer.position = Vector3(hit.x, hit.y, -0.125)
	vr_menu_pointer.visible = panel_hit
	vr_menu_pointer_beam.visible = panel_hit
	if panel_hit:
		var beam_vector := Vector3(hit.x, hit.y, -0.105) - local_origin
		var beam_length := beam_vector.length()
		vr_menu_pointer_beam.position = local_origin + beam_vector * 0.5
		vr_menu_pointer_beam.basis = Basis(Quaternion(Vector3.UP, beam_vector.normalized()))
		vr_menu_pointer_beam.scale = Vector3.ONE * Vector3(1.0, beam_length, 1.0)
	var card_positions := [
		Vector3(-0.83, 0.43, 0), Vector3(0.83, 0.43, 0),
		Vector3(-0.83, -0.12, 0), Vector3(0.83, -0.12, 0),
		Vector3(-0.83, -0.67, 0), Vector3(0.83, -0.67, 0),
		Vector3(-0.83, -1.22, 0), Vector3(0.83, -1.22, 0),
		Vector3(-0.83, -1.77, 0), Vector3(0.83, -1.77, 0)
	]
	for i in range(card_positions.size()):
		var p: Vector3 = card_positions[i]
		var over := panel_hit and absf(hit.x - p.x) <= 0.775 and absf(hit.y - p.y) <= 0.225
		if over and vr_menu_cards[i].visible:
			pointer_hovered_item = i
			if map_select_open:
				map_selected = i
			elif multiplayer_open:
				multiplayer_selected = i
			else:
				selected_item = SHOP_ITEMS.find(vr_menu_card_items[i])
				if selected_item < 0:
					selected_item = 0
	_refresh_menu_cards()

func _build_locker_display() -> void:
	# Compact 3D changing-room dressing around the floating menu.
	var locker_body := _box_visual_node(Vector3(0.48, 1.28, 0.30), Vector3(1.18, 0.02, 0.16), Color(0.035, 0.055, 0.09))
	vr_menu.add_child(locker_body)
	var locker_door := _box_visual_node(Vector3(0.40, 1.18, 0.035), Vector3(1.18, 0.02, -0.015), Color(0.07, 0.12, 0.19))
	vr_menu.add_child(locker_door)
	var locker_trim := _box_visual_node(Vector3(0.025, 1.18, 0.045), Vector3(0.98, 0.02, -0.04), Color(0.04, 0.52, 0.95))
	vr_menu.add_child(locker_trim)
	var handle := _box_visual_node(Vector3(0.025, 0.16, 0.035), Vector3(1.34, 0.02, -0.06), Color(0.78, 0.84, 0.92))
	vr_menu.add_child(handle)
	var club_badge := Sprite3D.new()
	club_badge.name = "ChelmsfordCityLockerBadge"
	club_badge.texture = load("res://chelmsford_city_badge.svg") as Texture2D
	club_badge.pixel_size = 0.00052
	club_badge.position = Vector3(1.18, 0.48, -0.045)
	club_badge.shaded = false
	vr_menu.add_child(club_badge)
	var bench := _box_visual_node(Vector3(0.78, 0.10, 0.28), Vector3(-0.92, -0.69, 0.12), Color(0.10, 0.13, 0.18))
	vr_menu.add_child(bench)
	var bench_leg_a := _box_visual_node(Vector3(0.07, 0.34, 0.07), Vector3(-1.22, -0.91, 0.12), Color(0.055, 0.065, 0.08))
	vr_menu.add_child(bench_leg_a)
	var bench_leg_b := _box_visual_node(Vector3(0.07, 0.34, 0.07), Vector3(-0.62, -0.91, 0.12), Color(0.055, 0.065, 0.08))
	vr_menu.add_child(bench_leg_b)

func _load_player_profile() -> void:
	var profile := ConfigFile.new()
	if profile.load("user://player_profile.cfg") == OK:
		player_id = str(profile.get_value("player", "id", ""))
		player_name = str(profile.get_value("player", "name", "Player"))
		profile_rating = int(profile.get_value("player", "rating", 50))
	if player_id.is_empty():
		player_id = "OT-" + str(randi_range(100000, 999999))
		profile.set_value("player", "id", player_id)
		profile.set_value("player", "name", player_name)
		profile.set_value("player", "rating", profile_rating)
		profile.save("user://player_profile.cfg")


func _apply_graphics_preset() -> void:
	var performance := graphics_mode == "PERFORMANCE"
	for node in find_children("*", "MultiMeshInstance3D", true, false):
		var crowd := node as MultiMeshInstance3D
		if crowd and crowd.multimesh:
			crowd.multimesh.visible_instance_count = maxi(12, int(crowd.multimesh.instance_count * (0.35 if performance else 1.0)))
	for node in find_children("*", "OmniLight3D", true, false):
		var lamp := node as OmniLight3D
		if lamp:
			lamp.visible = not performance
	for node in find_children("*", "DirectionalLight3D", true, false):
		var sun := node as DirectionalLight3D
		if sun:
			sun.shadow_enabled = not performance
	for node in find_children("*", "GPUParticles3D", true, false):
		var particles := node as GPUParticles3D
		if particles:
			particles.amount = 55 if performance else 180
func _apply_map_selection(map_name: String) -> void:
	_set_loading_screen(true, "CHANGING STADIUM", "Loading " + map_name + "...")
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	active_map = map_name
	if london_stadium_shell:
		london_stadium_shell.visible = map_name != "TRAINING GROUND"
	if pitch_surface and pitch_surface.material_override is StandardMaterial3D:
		var pitch_mat := pitch_surface.material_override as StandardMaterial3D
		pitch_mat.albedo_color = Color(0.08, 0.34, 0.13) if map_name != "CHRISTMAS CUP" else Color(0.78, 0.84, 0.88)
	for section in find_children("*", "StaticBody3D", true, false):
		if section.name in ["SideStandTier", "SideSeats", "EndStandTier", "EndSeats"]:
			section.visible = map_name != "TRAINING GROUND"
	if map_decorations:
		for child in map_decorations.get_children():
			child.queue_free()
		if map_name == "CHRISTMAS CUP":
			for side in [-1.0, 1.0]:
				for z in [-10.0, -5.0, 0.0, 5.0, 10.0]:
					var tree := _cylinder_visual(Vector3(side * 11.4, 1.0, z), 0.08, 0.55, 2.0, Color(0.025, 0.28, 0.10))
					map_decorations.add_child(tree)
					var topper := _sphere_visual(Vector3(side * 11.4, 2.12, z), 0.12, Color(0.92, 0.72, 0.12))
					map_decorations.add_child(topper)
					var light := _sphere_visual(Vector3(side * 11.4, 1.45, z + 0.2), 0.07, Color(0.9, 0.08, 0.08) if int(absf(z)) % 2 == 0 else Color(0.95, 0.82, 0.18))
					map_decorations.add_child(light)
			var snow := GPUParticles3D.new()
			snow.name = "ChristmasSnowfall"
			snow.amount = 55 if graphics_mode == "PERFORMANCE" else 180
			snow.lifetime = 6.0
			snow.position = Vector3(0.0, 6.0, 0.0)
			snow.visibility_aabb = AABB(Vector3(-14.0, -6.0, -19.0), Vector3(28.0, 14.0, 38.0))
			var snow_material := ParticleProcessMaterial.new()
			snow_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			snow_material.emission_box_extents = Vector3(13.0, 5.0, 18.0)
			snow_material.direction = Vector3(0.0, -1.0, 0.0)
			snow_material.spread = 10.0
			snow_material.initial_velocity_min = 0.3
			snow_material.initial_velocity_max = 0.7
			snow_material.gravity = Vector3(0.0, -0.12, 0.0)
			snow_material.scale_min = 0.018
			snow_material.scale_max = 0.04
			snow.process_material = snow_material
			map_decorations.add_child(snow)
	elif map_name == "TRAINING GROUND":
		# A separate practice layout: equipment lanes and mini-goals replace the stadium dressing.
		for lane in range(3):
			var lane_x := -5.0 + float(lane) * 5.0
			for cone_index in range(5):
				var cone_z := -7.0 + float(cone_index) * 3.5
				var cone := _cylinder_visual(Vector3(lane_x + (0.65 if cone_index % 2 == 0 else -0.65), 0.18, cone_z), 0.035, 0.16, 0.36, Color(1.0, 0.32, 0.035))
				map_decorations.add_child(cone)
		for goal_z in [-11.0, 11.0]:
			for post_x in [-1.2, 1.2]:
				var mini_post := _box_visual_node(Vector3(0.10, 1.35, 0.10), Vector3(post_x, 0.675, goal_z), Color(0.94, 0.95, 0.9))
				map_decorations.add_child(mini_post)
			var mini_bar := _box_visual_node(Vector3(2.5, 0.10, 0.10), Vector3(0.0, 1.35, goal_z), Color(0.94, 0.95, 0.9))
			map_decorations.add_child(mini_bar)
	menu_notice = "MAP SELECTED: " + active_map + "\nThe selected pitch theme is now active."
	_update_menu_text()
	_set_loading_screen(false)

func _load_radio_favourites() -> void:
	var config := ConfigFile.new()
	if config.load("user://player_profile.cfg") == OK:
		var saved: Variant = config.get_value("radio", "favourites", [])
		if saved is Array:
			for artist in saved:
				if str(artist) in RADIO_ARTISTS and not radio_favourites.has(str(artist)):
					radio_favourites.append(str(artist))

func _save_radio_favourites() -> void:
	var config := ConfigFile.new()
	config.load("user://player_profile.cfg")
	config.set_value("radio", "favourites", radio_favourites)
	config.save("user://player_profile.cfg")

func _position_vr_menu_in_front_of_camera() -> void:
	if vr_menu == null or xr_camera == null:
		return
	# The Quest camera pose can become valid after _ready(). Reposition the
	# hub from the live headset transform so it never stays stranded at origin.
	vr_menu.global_transform = xr_camera.global_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, -0.02, -1.65))
	# Keep the complete hub inside a comfortable Quest field of view. The old\n	# 3.45 x 4 metre panel filled the view and made its cards/text overlap.\n	vr_menu.scale = Vector3(0.48, 0.48, 0.48)
	vr_menu.visible = true

func _update_menu_text() -> void:
	if menu_label == null:
		return
	if trophy_room_open:
		menu_label.position = Vector3(-1.43, 0.91, -0.11)
		menu_label.font_size = 23
		menu_label.pixel_size = 0.0015
		menu_label.text = "ONE TOUCH  |  FOOTBALL AWARDS HALL\n\n%s\nDISPLAY %d / %d\n\nGRIP: LIFT / RELEASE TROPHY\nLEFT STICK: BROWSE AWARDS\nRIGHT TRIGGER: BACK TO HUB" % [TROPHY_NAMES[trophy_selected], trophy_selected + 1, TROPHY_NAMES.size()]
		return
	if admin_open:
		var admin_lines := ""
		for i in range(ADMIN_ACTIONS.size()):
			admin_lines += ("▶ " if i == admin_selected else "   ") + ADMIN_ACTIONS[i] + "\n"
		menu_label.position = Vector3(-1.46, 0.94, -0.105)
		menu_label.font_size = 27
		menu_label.text = "ONE TOUCH  |  OWNER PANEL\n\nOWNER ID: A-001\nSIGNED-IN PLAYER: %s\n\n%s\n\nLOCAL PROFILE TOOLS ONLY.\nONLINE GIFTING NEEDS SERVER-SIDE OWNER VERIFICATION." % [player_id, admin_lines]
		return
	if bundle_open:
		var bundle_lines := ""
		for i in range(BUNDLE_NAMES.size()):
			bundle_lines += ("▶ " if i == selected_bundle else "   ") + BUNDLE_NAMES[i] + "  " + BUNDLE_PRICES[i] + "\n"
		var bundle_colour: Color = [Color(0.08, 0.24, 0.32), Color(0.12, 0.18, 0.48), Color(0.58, 0.045, 0.08), Color(0.55, 0.38, 0.08)][selected_bundle]
		if shop_preview_torso and shop_preview_torso.material_override is StandardMaterial3D:
			(shop_preview_torso.material_override as StandardMaterial3D).albedo_color = bundle_colour
		if shop_preview_head and shop_preview_head.material_override is StandardMaterial3D:
			(shop_preview_head.material_override as StandardMaterial3D).albedo_color = [Color(0.66, 0.43, 0.30), Color(0.72, 0.52, 0.38), Color(0.48, 0.31, 0.23), Color(0.78, 0.58, 0.43)][selected_bundle]
		if shop_preview_hair and shop_preview_hair.material_override is StandardMaterial3D:
			(shop_preview_hair.material_override as StandardMaterial3D).albedo_color = [Color(0.035, 0.03, 0.025), Color(0.12, 0.075, 0.045), Color(0.035, 0.035, 0.04), Color(0.78, 0.62, 0.22)][selected_bundle]
		menu_label.position = Vector3(-1.46, 0.94, -0.105)
		menu_label.font_size = 27
		menu_label.pixel_size = 0.00155
		menu_label.text = "ONE TOUCH  |  BUNDLE STORE\n\n%s\n\n%s\n\nCONTENTS\n%s\n\nLEFT STICK: browse bundles\nRIGHT TRIGGER: view checkout\n\nSTORE CHECKOUT: NOT CONNECTED" % [bundle_lines, BUNDLE_NAMES[selected_bundle] + "  " + BUNDLE_PRICES[selected_bundle], BUNDLE_CONTENTS[selected_bundle]]
		return
	if radio_open:
		var artist_lines := ""
		for i in range(RADIO_ARTISTS.size()):
			var artist: String = RADIO_ARTISTS[i]
			var favourite := radio_favourites.has(artist)
			artist_lines += ("▶ " if i == radio_selected_artist else "   ") + artist + ("  ★" if favourite else "") + "\n"
		menu_label.position = Vector3(-1.46, 0.94, -0.105)
		menu_label.font_size = 30
		menu_label.pixel_size = 0.00165
		menu_label.text = "ONE TOUCH RADIO\n\nFAVOURITE ARTISTS\n%s\nTRIGGER: add / remove favourite\n\nAPPLE MUSIC: NOT CONNECTED\nQuest playback integration still needs a supported native bridge." % artist_lines
		return
	if map_select_open:
		var map_lines := ""
		for i in range(MAP_MENU_ITEMS.size()):
			map_lines += ("▶ " if i == map_selected else "   ") + MAP_MENU_ITEMS[i] + "\n"
		var map_descriptions := {
			"MAIN STADIUM": "Full stadium bowl, crowd and match goals.",
			"TRAINING GROUND": "Open practice space with cones and mini-goals.",
			"CHRISTMAS CUP": "Winter pitch theme with festive decorations and snow."
		}
		var preview_name: String = MAP_MENU_ITEMS[map_selected]
		menu_label.position = Vector3(-1.46, 0.94, -0.105)
		menu_label.font_size = 27
		menu_label.text = "ONE TOUCH  |  MAP SELECT\n\n%s\n\nPREVIEW: %s\n%s\n\nLEFT STICK: choose  •  TRIGGER: load map" % [map_lines, preview_name, str(map_descriptions.get(preview_name, "Return to the player hub."))]
		_refresh_menu_cards()
		return
	if multiplayer_open:
		var multiplayer_lines := ""
		for i in range(MULTIPLAYER_MENU_ITEMS.size()):
			multiplayer_lines += ("▶ " if i == multiplayer_selected else "   ") + MULTIPLAYER_MENU_ITEMS[i] + "\n"
		menu_label.position = Vector3(-1.46, 0.94, -0.105)
		menu_label.font_size = 29
		menu_label.text = "ONE TOUCH  |  MULTIPLAYER\n\nPLAY WITH YOUR FRIENDS\n\n%s\nONLINE: %s\n\nCreate a room first. Your friend selects JOIN ROOM to enter the waiting room.\n\nLEFT STICK: choose  •  TRIGGER: select" % [multiplayer_lines, online_status]
		_refresh_menu_cards()
		return
	if name_editor_open:
		var key_list := ""
		for i in range(NAME_KEYS.size()):
			key_list += ("▶ " if i == name_char_index else "   ") + NAME_KEYS[i] + ("   " if i % 4 != 3 else "\n")
		menu_label.text = "ONE TOUCH  |  EDIT PLAYER NAME\n\nNAME: %s_\n\n%s\n\nLEFT STICK: choose key\nRIGHT TRIGGER: enter key\nSAVE to finish" % [name_draft, key_list]
		return
	if cc_badges_open:
		menu_label.text = "ONE TOUCH  |  CREATOR BADGES\n\nBRONZE  |  SILVER  |  GOLD\nPLATINUM  |  DIAMOND  |  EMERALD\n\nApply for CC review using your Player ID.\nStaff review every application.\nVERIFIED is separate from CC.\nRIGHT TRIGGER: back"
		return
	if not menu_notice.is_empty():
		menu_label.text = "ONE TOUCH  |  INFORMATION\n\n" + menu_notice + "\n\nRIGHT TRIGGER: back"
		return
	if tutorial_step >= 0:
		var step_index := clampi(tutorial_step, 0, TUTORIAL_STEPS.size() - 1)
		menu_label.text = "ONE TOUCH  |  HOW TO PLAY\nPLAYER ID: %s\n\nSTEP %d / %d\n%s\n\nRIGHT TRIGGER: next step\nMENU BUTTON: exit tutorial" % [player_id, step_index + 1, TUTORIAL_STEPS.size(), TUTORIAL_STEPS[step_index]]
		return
	if creator_open:
		var creator_list := ""
		for i in range(CREATOR_TYPES.size()):
			var prefix := "▶ " if i == creator_selected else "   "
			creator_list += prefix + CREATOR_TYPES[i] + "\n"
		menu_label.text = "ONE TOUCH VR  |  TEAM AI CREATOR\n\nCreate designs for your own team.\nTeam ownership will be required.\n\n%s\n\nSTATUS: %s\n\nAI generation will activate\nafter the secure AI service is connected.\nLEFT STICK: browse\nMENU BUTTON: back / close" % [creator_list, creator_status]
		return
	var current_item: String = SHOP_ITEMS[selected_item]
	menu_label.position = Vector3(-1.43, 0.91, -0.11)
	menu_label.font_size = 22
	menu_label.pixel_size = 0.0015
	menu_label.position = Vector3(-1.43, 0.91, -0.11)
	var current_section := current_item
	if current_item in ["Default Kit", "Blue Home Kit", "Red Away Kit", "Black Boots", "White Boots", "Blue Boots", "Captain Armband", "Christmas Red Kit", "Christmas Green Kit", "Gold Christmas Boots", "White Socks", "Black Socks", "Red Boots", "Gold Boots"]:
		current_section = "LOCKER / SHOP"
	elif current_item.begins_with("GRAPHICS:") or current_item.begins_with("TURN COMFORT:") or current_item.begins_with("AUDIO:"):
		current_section = "SETTINGS"
	elif current_item.begins_with("MAP:"):
		current_section = "MAP SELECT"
	menu_label.text = "%s  •  %d OVR\n%s  |  %s" % [player_name.to_upper(), profile_rating, player_id, current_section]
	_refresh_menu_cards()

func _refresh_menu_cards() -> void:
	if vr_menu_cards.is_empty():
		return
	var active_card := -1
	if map_select_open:
		active_card = map_selected
	elif multiplayer_open:
		active_card = multiplayer_selected
	elif selected_item >= 0 and selected_item < SHOP_ITEMS.size():
		active_card = vr_menu_card_items.find(SHOP_ITEMS[selected_item])
	for i in range(vr_menu_cards.size()):
		var card := vr_menu_cards[i]
		var material := card.material_override as StandardMaterial3D
		if material == null:
			continue
		var is_active := i == active_card
		var is_hovered := i == pointer_hovered_item
		material.albedo_color = Color(0.06, 0.48, 0.68) if is_hovered else (Color(0.035, 0.26, 0.40) if is_active else Color(0.018, 0.052, 0.082))
		material.emission_enabled = is_active or is_hovered
		material.emission = Color(0.015, 0.13, 0.20) if is_active or is_hovered else Color.BLACK

func _build_shop_preview() -> void:
	var preview := Node3D.new()
	preview.name = "ShopPlayerPreview"
	preview.position = Vector3(0.48, -0.28, -0.10)
	vr_menu.add_child(preview)
	shop_preview_torso = _capsule_visual(Vector3(0, 0.05, 0), Vector3(0.38, 0.68, 0.38), Color(0.08, 0.22, 0.78))
	preview.add_child(shop_preview_torso)
	shop_preview_head = _sphere_visual(Vector3(0, 0.48, 0), 0.14, Color(0.72, 0.52, 0.38))
	preview.add_child(shop_preview_head)
	shop_preview_hair = _sphere_visual(Vector3(0, 0.585, 0), 0.145, Color(0.12, 0.075, 0.045))
	preview.add_child(shop_preview_hair)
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
	var item_name: String = SHOP_ITEMS[selected_item]
	if item_name in ["PLAYER PROFILE", "HOW TO PLAY", "TAKE PHOTO", "CAMERA", "START TRAINING", "PLAY TRAINING", "MULTIPLAYER", "CC BADGES", "VERIFIED BADGE", "TROPHY ROOM"]:
		return
	equipped_item = selected_item
	var kit_colors := {
		"Default Kit": Color(0.035, 0.20, 0.78),
		"Blue Home Kit": Color(0.05, 0.22, 0.9),
		"Red Away Kit": Color(0.8, 0.06, 0.08),
		"Christmas Red Kit": Color(0.78, 0.035, 0.07),
		"Christmas Green Kit": Color(0.035, 0.38, 0.16)
	}
	var boot_colors := {
		"Black Boots": Color(0.025, 0.03, 0.045),
		"White Boots": Color(0.92, 0.92, 0.88),
		"Blue Boots": Color(0.06, 0.3, 0.9),
		"Gold Christmas Boots": Color(0.82, 0.62, 0.12),
		"Red Boots": Color(0.85, 0.035, 0.055),
		"Gold Boots": Color(0.95, 0.68, 0.12)
	}
	if kit_colors.has(item_name):
		if avatar_torso:
			var body_mat := avatar_torso.material_override as StandardMaterial3D
			body_mat.albedo_color = kit_colors[item_name]
		if shop_preview_torso:
			var preview_mat := shop_preview_torso.material_override as StandardMaterial3D
			preview_mat.albedo_color = kit_colors[item_name]
	elif boot_colors.has(item_name):
		for foot in [left_foot_visual, right_foot_visual]:
			if foot:
				var boot_mat := foot.material_override as StandardMaterial3D
				boot_mat.albedo_color = boot_colors[item_name]
	elif item_name == "White Socks" or item_name == "Black Socks":
		var sock_colour := Color(0.94, 0.94, 0.9) if item_name == "White Socks" else Color(0.035, 0.04, 0.055)
		for sock in [left_leg, right_leg]:
			if sock:
				var sock_mat := sock.material_override as StandardMaterial3D
				sock_mat.albedo_color = sock_colour
	elif item_name == "CHELMSFORD CITY BADGE":
		if avatar_chelmsford_badge:
			avatar_chelmsford_badge.visible = true
		creator_status = "CHELMSFORD CITY BADGE EQUIPPED"
	elif item_name == "Captain Armband":
		creator_status = "CAPTAIN ARMBAND EQUIPPED"
	_update_menu_text()

func _handle_vr_controls(delta: float) -> void:
	if not xr_active or left_controller == null or right_controller == null:
		_update_avatar_attachment()
		return
	var menu_pressed := left_controller.is_button_pressed(&"ax_button") or left_controller.is_button_pressed(&"by_button") or right_controller.is_button_pressed(&"ax_button") or right_controller.is_button_pressed(&"by_button")
	if menu_pressed and not menu_was_pressed:
		if menu_open and bundle_open:
			bundle_open = false
		if menu_open and radio_open:
			radio_open = false
			_update_menu_text()
		menu_open = not menu_open
		if menu_open:
			_position_vr_menu_in_front_of_camera()
		vr_menu.visible = menu_open
	menu_was_pressed = menu_pressed
	_update_avatar_attachment()
	_update_vr_menu_pointer()
	var trigger_pressed := right_controller.get_float(&"trigger") > 0.65
	if menu_open and trophy_room_open:
		_update_trophy_grab()
	var stick := left_controller.get_vector2(&"primary")
	var turn_stick := right_controller.get_vector2(&"primary")
	if menu_open:
		menu_nav_cooldown = maxf(0.0, menu_nav_cooldown - delta)
		if menu_nav_cooldown <= 0.0 and admin_open and absf(stick.y) > 0.65:
			admin_selected = posmod(admin_selected + (-1 if stick.y > 0.0 else 1), ADMIN_ACTIONS.size())
			menu_nav_cooldown = 0.22
			_update_menu_text()
		elif menu_nav_cooldown <= 0.0 and bundle_open and absf(stick.y) > 0.65:
			selected_bundle = posmod(selected_bundle + (-1 if stick.y > 0.0 else 1), BUNDLE_NAMES.size())
			menu_nav_cooldown = 0.22
			_update_menu_text()
		elif menu_nav_cooldown <= 0.0 and radio_open and absf(stick.y) > 0.65:
			radio_selected_artist = posmod(radio_selected_artist + (-1 if stick.y > 0.0 else 1), RADIO_ARTISTS.size())
			menu_nav_cooldown = 0.22
			_update_menu_text()
		elif menu_nav_cooldown <= 0.0 and name_editor_open and (absf(stick.x) > 0.65 or absf(stick.y) > 0.65):
			name_char_index = posmod(name_char_index + (1 if stick.x > 0.65 or stick.y > 0.65 else -1), NAME_KEYS.size())
			menu_nav_cooldown = 0.18
			_update_menu_text()
		elif menu_nav_cooldown <= 0.0 and trophy_room_open and absf(stick.y) > 0.65:
			trophy_selected = posmod(trophy_selected + (-1 if stick.y > 0.0 else 1), TROPHY_NAMES.size())
			menu_nav_cooldown = 0.22
			_update_trophy_room_display()
			_update_menu_text()
		elif menu_nav_cooldown <= 0.0 and map_select_open and absf(stick.y) > 0.65:
			map_selected = posmod(map_selected + (-1 if stick.y > 0.0 else 1), MAP_MENU_ITEMS.size())
			menu_nav_cooldown = 0.22
			_update_menu_text()
		elif menu_nav_cooldown <= 0.0 and multiplayer_open and absf(stick.y) > 0.65:
			multiplayer_selected = posmod(multiplayer_selected + (-1 if stick.y > 0.0 else 1), MULTIPLAYER_MENU_ITEMS.size())
			menu_nav_cooldown = 0.22
			_update_menu_text()
		elif menu_nav_cooldown <= 0.0 and absf(stick.y) > 0.65:
			if creator_open:
				creator_selected = posmod(creator_selected + (-1 if stick.y > 0.0 else 1), CREATOR_TYPES.size())
			else:
				selected_item = posmod(selected_item + (-1 if stick.y > 0.0 else 1), SHOP_ITEMS.size())
			menu_nav_cooldown = 0.22
			_update_menu_text()
		if trigger_pressed and not trigger_was_pressed and (trophy_room_open or not vr_menu_pointer.visible or pointer_hovered_item >= 0):
			if pointer_hovered_item >= 0:
				if map_select_open:
					map_selected = pointer_hovered_item
				elif multiplayer_open:
					multiplayer_selected = pointer_hovered_item
				else:
					selected_item = SHOP_ITEMS.find(vr_menu_card_items[pointer_hovered_item])
			if trophy_room_open:
				if held_trophy != null:
					held_trophy.reparent(trophy_room_root, true)
					if held_trophy_index >= 0 and held_trophy_index < trophy_home_transforms.size():
						held_trophy.transform = trophy_home_transforms[held_trophy_index]
					held_trophy = null
					held_trophy_controller = null
					held_trophy_index = -1
				trophy_room_open = false
				if trophy_room_root:
					trophy_room_root.visible = false
				vr_menu_card_items = ["PLAY", "MULTIPLAYER", "PLAY TRAINING", "LOCKER", "PROFILE", "SETTINGS", "SHOP", "TROPHY ROOM", "MAP SELECT", "CAMERA"]
				for i in range(vr_menu_cards.size()):
					(vr_menu_cards[i].get_child(0) as Label3D).text = vr_menu_card_items[i]
					vr_menu_cards[i].visible = true
				_update_menu_text()
			elif map_select_open:
				var chosen_map_item: String = MAP_MENU_ITEMS[map_selected]
				map_select_open = false
				vr_menu_card_items = ["PLAY", "MULTIPLAYER", "PLAY TRAINING", "LOCKER", "PROFILE", "SETTINGS", "SHOP", "TROPHY ROOM", "MAP SELECT", "CAMERA"]
				for i in range(vr_menu_cards.size()):
					(vr_menu_cards[i].get_child(0) as Label3D).text = vr_menu_card_items[i]
					vr_menu_cards[i].visible = true
				if chosen_map_item != "BACK":
					_apply_map_selection(chosen_map_item)
				else:
					_update_menu_text()
			elif multiplayer_open:
				var chosen_multiplayer_item = str(MULTIPLAYER_MENU_ITEMS[multiplayer_selected])
				multiplayer_open = false
				vr_menu_card_items = ["PLAY", "MULTIPLAYER", "PLAY TRAINING", "LOCKER", "PROFILE", "SETTINGS", "SHOP", "TROPHY ROOM", "MAP SELECT", "CAMERA"]
				for i in range(vr_menu_cards.size()):
					(vr_menu_cards[i].get_child(0) as Label3D).text = vr_menu_card_items[i]
					vr_menu_cards[i].visible = true
				if chosen_multiplayer_item == "CREATE ROOM":
					_create_online_server()
				elif chosen_multiplayer_item == "JOIN ROOM":
					_join_online_server()
				else:
					_update_menu_text()
			elif admin_open:
				var admin_action: String = ADMIN_ACTIONS[admin_selected]
				match admin_action:
					"UNLOCK ALL COSMETICS":
						owner_cosmetics_unlocked = true
						var admin_profile := ConfigFile.new()
						admin_profile.load("user://player_profile.cfg")
						admin_profile.set_value("owner", "all_cosmetics_unlocked", true)
						admin_profile.save("user://player_profile.cfg")
						menu_notice = "ALL COSMETICS MARKED AS UNLOCKED ON THIS DEVICE."
					"SET RATING TO 99":
						profile_rating = 99
						var rating_save := ConfigFile.new()
						rating_save.load("user://player_profile.cfg")
						rating_save.set_value("player", "rating", 99)
						rating_save.save("user://player_profile.cfg")
						menu_notice = "PLAYER RATING SET TO 99 ON THIS DEVICE."
					"GIVE OWNER BADGE":
						owner_badge_enabled = true
						var badge_save := ConfigFile.new()
						badge_save.load("user://player_profile.cfg")
						badge_save.set_value("owner", "badge", true)
						badge_save.save("user://player_profile.cfg")
						menu_notice = "OWNER BADGE ENABLED ON THIS DEVICE."
					"BACK":
						admin_open = false
						menu_notice = ""
				_update_menu_text()
			elif bundle_open:
				menu_notice = "PURCHASES ARE NOT ENABLED YET.\nNo money has been taken. The bundle is preview-only until a secure platform store checkout is connected."
				_update_menu_text()
			elif radio_open:
				var artist: String = RADIO_ARTISTS[radio_selected_artist]
				if radio_favourites.has(artist):
					radio_favourites.erase(artist)
				else:
					radio_favourites.append(artist)
				_save_radio_favourites()
				_update_menu_text()
			elif name_editor_open:
				var key: String = NAME_KEYS[name_char_index]
				if key == "SAVE":
					player_name = name_draft.strip_edges()
					if player_name.is_empty(): player_name = "Player"
					var saved_profile := ConfigFile.new()
					saved_profile.load("user://player_profile.cfg")
					saved_profile.set_value("player", "name", player_name)
					saved_profile.save("user://player_profile.cfg")
					name_editor_open = false
				elif key == "SPACE":
					if name_draft.length() < 14: name_draft += " "
				elif key == "DELETE":
					name_draft = name_draft.substr(0, max(0, name_draft.length() - 1))
				else:
					if name_draft.length() < 14: name_draft += key
				_update_menu_text()
			elif cc_badges_open or not menu_notice.is_empty():
				cc_badges_open = false
				menu_notice = ""
				_update_menu_text()
			elif tutorial_step >= 0:
				tutorial_step += 1
				if tutorial_step >= TUTORIAL_STEPS.size():
					tutorial_step = -1
				_update_menu_text()
			elif creator_open:
				creator_status = "AI service connection required"
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "TROPHY ROOM":
				trophy_room_open = true
				trophy_selected = 0
				if trophy_room_root:
					trophy_room_root.visible = true
				for i in range(vr_menu_cards.size()):
					vr_menu_cards[i].visible = false
				pointer_hovered_item = -1
				_update_trophy_room_display()
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "BUNDLES":
				bundle_open = true
				selected_bundle = 0
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "ONE TOUCH RADIO":
				radio_open = true
				radio_selected_artist = 0
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "PLAYER PROFILE" or SHOP_ITEMS[selected_item] == "PROFILE":
				menu_notice = "PLAYER: %s\nPLAYER ID: %s\nRATING: %d\nGOALS: %d\nChoose EDIT NAME to change your name." % [player_name, player_id, profile_rating, score]
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "EDIT NAME":
				name_draft = player_name
				name_char_index = 0
				name_editor_open = true
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "SETTINGS":
				selected_item = SHOP_ITEMS.find("GRAPHICS: HIGH")
				menu_notice = ""
				_update_menu_text()
			elif SHOP_ITEMS[selected_item].begins_with("MAP: "):
				_apply_map_selection(SHOP_ITEMS[selected_item].trim_prefix("MAP: "))
			elif SHOP_ITEMS[selected_item] == "GRAPHICS: HIGH" or SHOP_ITEMS[selected_item] == "GRAPHICS: PERFORMANCE":
				graphics_mode = "HIGH" if SHOP_ITEMS[selected_item] == "GRAPHICS: HIGH" else "PERFORMANCE"
				_apply_graphics_preset()
				menu_notice = "Graphics preset changed to " + graphics_mode + ". Performance mode reduces crowd detail, particles and dynamic lighting."
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "TURN COMFORT: SMOOTH" or SHOP_ITEMS[selected_item] == "TURN COMFORT: SNAP":
				snap_turn = SHOP_ITEMS[selected_item] == "TURN COMFORT: SNAP"
				menu_notice = "Turn comfort set to " + ("SNAP" if snap_turn else "SMOOTH") + "."
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "AUDIO: ON" or SHOP_ITEMS[selected_item] == "AUDIO: OFF":
				audio_enabled = not audio_enabled
				menu_notice = "Audio preference set to " + ("ON" if audio_enabled else "OFF") + ". Audio controls will apply when sound is added."
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "CC BADGES":
				cc_badges_open = true
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "VERIFIED BADGE":
				menu_notice = "VERIFIED IS STAFF-REVIEWED. It is separate from CC status and is not automatically awarded."
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "MULTIPLAYER":
				multiplayer_open = true
				multiplayer_selected = 0
				vr_menu_card_items = ["CREATE ROOM", "JOIN ROOM", "BACK", "", "", "", "", "", "", ""]
				for i in range(vr_menu_cards.size()):
					var card_label := vr_menu_cards[i].get_child(0) as Label3D
					card_label.text = vr_menu_card_items[i]
					vr_menu_cards[i].visible = i < 3
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "DISCUSSION ROOM":
				menu_notice = "ONE TOUCH DISCUSSION ROOM\n\nIN-GAME CHAT HUB\nGeneral chat, match talk, competitions, suggestions and announcements.\n\nCHAT SERVICE: NOT CONNECTED YET\nModeration, reports and player safety controls must be connected before live chat is enabled."
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "FRIENDS":
				menu_notice = "ONE TOUCH FRIENDS\n\nInvite friends using a room code and join their match.\n\nFRIEND LIST / INVITES: NOT CONNECTED YET\nUse MULTIPLAYER to create or join an available room."
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "LEAGUES":
				menu_notice = "ONE TOUCH LEAGUES\n\nPlayer rankings, teams, fixtures, results and league tables.\n\nLEAGUE SERVICE: NOT CONNECTED YET\nRanked results must be server-verified before they count."
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "CREATOR HUB":
				creator_open = true
				creator_selected = 0
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "CREATE ONLINE SERVER":
				_create_online_server()
			elif SHOP_ITEMS[selected_item] == "JOIN ONLINE SERVER":
				_join_online_server()
			elif SHOP_ITEMS[selected_item] == "CC APPLY":
				_submit_cc_application()
			elif SHOP_ITEMS[selected_item] == "ADMIN PANEL":
				if player_id == "A-001":
					admin_open = true
					admin_selected = 0
					_update_menu_text()
				else:
					menu_notice = "OWNER PANEL LOCKED. A-001 IS RESERVED FOR THE VERIFIED OWNER ACCOUNT."
					_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "HOW TO PLAY":
				tutorial_step = 0
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "TAKE PHOTO" or SHOP_ITEMS[selected_item] == "CAMERA":
				_capture_photo()
			elif SHOP_ITEMS[selected_item] == "PLAY":
				menu_open = false
				vr_menu.visible = false
				match_time = 180.0
				_reset_ball()
				score_label.text = "ONE TOUCH  |  KICK-OFF\nMove with the left stick. Turn with the right stick.\nMove each controller to move its matching foot.\nSqueeze that controller's trigger while swinging to kick."
			elif SHOP_ITEMS[selected_item] == "LOCKER":
				selected_item = SHOP_ITEMS.find("Default Kit")
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "SHOP":
				bundle_open = true
				selected_bundle = 0
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "Default Kit":
				selected_item = SHOP_ITEMS.find("Default Kit")
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "SETTINGS":
				selected_item = SHOP_ITEMS.find("GRAPHICS: HIGH")
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "MAP SELECT":
				map_select_open = true
				map_selected = MAP_MENU_ITEMS.find(active_map)
				if map_selected < 0:
					map_selected = 0
				vr_menu_card_items = ["", "", "", "", "", "", "", "", "", ""]
				for i in range(MAP_MENU_ITEMS.size()):
					vr_menu_card_items[i] = MAP_MENU_ITEMS[i]
				for i in range(vr_menu_cards.size()):
					var map_card_label := vr_menu_cards[i].get_child(0) as Label3D
					map_card_label.text = vr_menu_card_items[i]
					vr_menu_cards[i].visible = i < MAP_MENU_ITEMS.size()
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "TUTORIAL":
				tutorial_step = 0
				_update_menu_text()
			elif SHOP_ITEMS[selected_item] == "PLAY TRAINING" or SHOP_ITEMS[selected_item] == "START TRAINING":
				menu_open = false
				vr_menu.visible = false
				score_label.text = "ONE TOUCH  |  TRAINING\nGOALS: %d\nMove: left stick  |  Turn: right stick\nSqueeze trigger and swing foot to kick.\nPress A or B to open the menu." % score
			else:
				_apply_selected_item()
		trigger_was_pressed = trigger_pressed
		return
	trigger_was_pressed = trigger_pressed
	# Left stick moves; right stick turns. Ignore controller drift.
	var move_input := stick
	if move_input.length() < 0.18:
		move_input = Vector2.ZERO
	elif move_input.length() > 1.0:
		move_input = move_input.normalized()

	# Turn around the headset's floor position rather than the XR origin's
	# fixed start point. This prevents unwanted sideways movement while turning.
	var turn_amount := 0.0
	if snap_turn:
		snap_turn_cooldown = maxf(0.0, snap_turn_cooldown - delta)
		if absf(turn_stick.x) > 0.72 and snap_turn_cooldown <= 0.0:
			turn_amount = -signf(turn_stick.x) * deg_to_rad(45.0)
			snap_turn_cooldown = 0.28
	else:
		var turn_axis := turn_stick.x
		if absf(turn_axis) < 0.18:
			turn_axis = 0.0
		turn_amount = -turn_axis * TURN_SPEED * delta
	if absf(turn_amount) > 0.000001:
		var head_position_before_turn := xr_camera.global_position
		xr_origin.rotate_y(turn_amount)
		var head_position_after_turn := xr_camera.global_position
		var keep_head_position := head_position_before_turn - head_position_after_turn
		keep_head_position.y = 0.0
		xr_origin.global_position += keep_head_position

	# OpenXR thumbstick Y is positive when pushed forward. Preserve analog speed.
	var input_dir := Vector3(move_input.x, 0.0, move_input.y)
	var head_basis := xr_camera.global_transform.basis
	var forward := -head_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := head_basis.x
	right.y = 0.0
	right = right.normalized()
	var move_dir := right * input_dir.x + forward * input_dir.z
	if move_dir.length() > 0.01:
		xr_origin.global_position += move_dir * MOVE_SPEED * delta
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
		avatar_head.visible = false
		avatar_head.position = Vector3(0.0, head_height - 0.12, 0.0)
	if avatar_torso:
		avatar_torso.position = Vector3(0.0, head_height - 0.62, 0.0)
	if avatar_shorts:
		avatar_shorts.position = Vector3(0.0, head_height - 0.91, 0.0)
	# VRFS-style controller legs: each hand controller is the foot tracker.
	# Hip anchors follow the avatar's tracked head height and sit just below
	# the shorts. No knee joints, gait animation, or ankle reach clamps.
	# The boots remain parented directly to their controllers for free placement.
	# Use the boot-root origin so the sock meets the heel/ankle, not the upper-mesh centre.
	var left_hip := Vector3(-0.13, head_height - 1.0, 0.0)
	var right_hip := Vector3(0.13, head_height - 1.0, 0.0)
	if left_foot_visual and left_leg:
		var left_ankle := avatar_root.to_local(left_foot_visual.global_position)
		_update_leg_segment(left_leg, left_hip, left_ankle)
	if right_foot_visual and right_leg:
		var right_ankle := avatar_root.to_local(right_foot_visual.global_position)
		_update_leg_segment(right_leg, right_hip, right_ankle)
	if left_thigh:
		left_thigh.visible = false
	if right_thigh:
		right_thigh.visible = false
	if left_knee_joint:
		left_knee_joint.visible = false
	if right_knee_joint:
		right_knee_joint.visible = false
	# In this control scheme the real controller arms drive the virtual legs.
	# Hide the avatar's rendered arms so they do not appear as duplicate limbs.
	if avatar_left_sleeve:
		avatar_left_sleeve.visible = false
		avatar_left_sleeve.position = Vector3(-0.30, head_height - 0.62, 0.0)
	if avatar_right_sleeve:
		avatar_right_sleeve.visible = false
		avatar_right_sleeve.position = Vector3(0.30, head_height - 0.62, 0.0)
	if avatar_left_arm:
		avatar_left_arm.visible = false
		avatar_left_arm.position = Vector3(-0.36, head_height - 0.90, 0.0)
	if avatar_right_arm:
		avatar_right_arm.visible = false
		avatar_right_arm.position = Vector3(0.36, head_height - 0.90, 0.0)
	if avatar_neck:
		avatar_neck.visible = false
		avatar_neck.position = Vector3(0.0, head_height - 0.20, 0.0)

func _limit_ankle_reach(hip: Vector3, ankle: Vector3, max_reach: float) -> Vector3:
	var offset := ankle - hip
	var distance := offset.length()
	if distance > max_reach:
		return hip + offset.normalized() * max_reach
	return ankle

func _update_leg_segment(leg: MeshInstance3D, hip: Vector3, ankle: Vector3) -> void:
	if leg == null:
		return
	var direction := ankle - hip
	var length := maxf(direction.length(), 0.18)
	var capsule := leg.mesh as CapsuleMesh
	if capsule:
		capsule.height = length + capsule.radius * 2.0
	var cylinder := leg.mesh as CylinderMesh
	if cylinder:
		cylinder.height = length
	leg.position = (hip + ankle) * 0.5
	leg.quaternion = Quaternion(Vector3.UP, direction.normalized())

func _build_ball() -> void:
	ball = RigidBody3D.new()
	ball.name = "Football"
	ball.position = BALL_START
	# Regulation size-5 style ball: approximately 22 cm across and 430 g.
	ball.mass = 0.43
	# A little air resistance and stronger spin damping help it settle
	# naturally instead of rolling endlessly across the pitch.
	ball.linear_damp = 0.18
	ball.angular_damp = 0.42 # Retain visible shot spin while still settling naturally.
	ball.gravity_scale = 1.0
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
	mat.albedo_color = Color(0.96, 0.96, 0.93)
	mat.roughness = 0.72
	visual.material_override = mat
	ball.add_child(visual)
	# Classic white football with dark pentagonal panels.
	var panel_mesh := _create_pentagon_patch()
	var panel_mat := StandardMaterial3D.new()
	panel_mat.albedo_color = Color(0.025, 0.028, 0.035)
	panel_mat.roughness = 0.82
	var panel_normals := [
		Vector3(0, 1, 0), Vector3(0, -1, 0),
		Vector3(1, 0, 0), Vector3(-1, 0, 0),
		Vector3(0, 0, 1), Vector3(0, 0, -1),
		Vector3(0.58, 0.58, 0.58).normalized(), Vector3(-0.58, 0.58, 0.58).normalized(),
		Vector3(0.58, -0.58, 0.58).normalized(), Vector3(-0.58, -0.58, 0.58).normalized(),
		Vector3(0.58, 0.58, -0.58).normalized(), Vector3(-0.58, 0.58, -0.58).normalized()
	]
	for normal in panel_normals:
		var patch := MeshInstance3D.new()
		patch.mesh = panel_mesh
		patch.material_override = panel_mat
		patch.position = normal * 0.108
		patch.quaternion = Quaternion(Vector3.FORWARD, normal)
		visual.add_child(patch)
	add_child(ball)
	var physics := PhysicsMaterial.new()
	# More grip and a moderate rebound: controlled touches, not a sticky ball.
	physics.bounce = 0.36
	physics.friction = 0.78
	ball.physics_material_override = physics

func _create_pentagon_patch() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	vertices.append(Vector3.ZERO)
	for i in range(5):
		var angle := -PI * 0.5 + float(i) * TAU / 5.0
		vertices.append(Vector3(cos(angle) * 0.033, sin(angle) * 0.033, 0.0))
	for i in range(5):
		indices.append(0)
		indices.append(i + 1)
		indices.append(((i + 1) % 5) + 1)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

func _create_star_patch() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	vertices.append(Vector3.ZERO)
	for i in range(10):
		var angle := -PI * 0.5 + float(i) * PI / 5.0
		var radius := 0.031 if i % 2 == 0 else 0.014
		vertices.append(Vector3(cos(angle) * radius, sin(angle) * radius, 0.0))
	for i in range(10):
		indices.append(0)
		indices.append(i + 1)
		indices.append(((i + 1) % 10) + 1)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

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
	goalkeeper_left_leg = _capsule_visual(Vector3(-0.17, 0.30, 0.0), Vector3(0.18, 0.62, 0.18), Color(0.08, 0.08, 0.1))
	goalkeeper.add_child(goalkeeper_left_leg)
	goalkeeper_right_leg = _capsule_visual(Vector3(0.17, 0.30, 0.0), Vector3(0.18, 0.62, 0.18), Color(0.08, 0.08, 0.1))
	goalkeeper.add_child(goalkeeper_right_leg)
	var left_arm := _capsule_visual(Vector3(-0.43, 1.12, 0.0), Vector3(0.18, 0.82, 0.18), Color(0.92, 0.72, 0.06))
	left_arm.rotation.z = -0.45
	goalkeeper.add_child(left_arm)
	goalkeeper_left_arm = left_arm
	var right_arm := _capsule_visual(Vector3(0.43, 1.12, 0.0), Vector3(0.18, 0.82, 0.18), Color(0.92, 0.72, 0.06))
	right_arm.rotation.z = 0.45
	goalkeeper.add_child(right_arm)
	goalkeeper_right_arm = right_arm
	add_child(goalkeeper)

func _build_opponent_player() -> void:
	opponent_player = AnimatableBody3D.new()
	opponent_player.name = "AIOutfieldOpponent"
	opponent_player.position = Vector3(0.0, 0.0, -7.0)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.83
	opponent_player.add_child(collision)
	var shirt := _capsule_visual(Vector3(0.0, 0.92, 0.0), Vector3(0.62, 1.05, 0.62), Color(0.78, 0.08, 0.10))
	opponent_player.add_child(shirt)
	var head := _sphere_visual(Vector3(0.0, 1.65, 0.0), 0.16, Color(0.68, 0.48, 0.34))
	opponent_player.add_child(head)
	opponent_left_arm = _capsule_visual(Vector3(-0.39, 0.98, 0.0), Vector3(0.15, 0.68, 0.15), Color(0.78, 0.08, 0.10))
	opponent_left_arm.rotation.z = -0.18
	opponent_player.add_child(opponent_left_arm)
	opponent_right_arm = _capsule_visual(Vector3(0.39, 0.98, 0.0), Vector3(0.15, 0.68, 0.15), Color(0.78, 0.08, 0.10))
	opponent_right_arm.rotation.z = 0.18
	opponent_player.add_child(opponent_right_arm)
	var left_leg_mesh := _capsule_visual(Vector3(-0.14, 0.28, 0.0), Vector3(0.16, 0.62, 0.16), Color(0.08, 0.08, 0.1))
	opponent_player.add_child(left_leg_mesh)
	opponent_left_leg = left_leg_mesh
	var right_leg_mesh := _capsule_visual(Vector3(0.14, 0.28, 0.0), Vector3(0.16, 0.62, 0.16), Color(0.08, 0.08, 0.1))
	opponent_player.add_child(right_leg_mesh)
	opponent_right_leg = right_leg_mesh
	add_child(opponent_player)

func _update_opponent_player(delta: float) -> void:
	if opponent_player == null or ball == null or match_time <= 0.0:
		return
	opponent_kick_cooldown = maxf(0.0, opponent_kick_cooldown - delta)
	var predicted_ball := ball.global_position + ball.linear_velocity * 0.22
	var target := Vector3(clampf(predicted_ball.x, -FIELD_WIDTH * 0.42, FIELD_WIDTH * 0.42), 0.0, clampf(predicted_ball.z + 1.15, -10.0, 10.0))
	var distance := opponent_player.global_position.distance_to(target)
	var speed := 2.25 if distance > 1.0 else 0.8
	opponent_player.global_position = opponent_player.global_position.move_toward(target, speed * delta)
	opponent_gait_phase = fposmod(opponent_gait_phase + delta * (3.8 + speed), TAU)
	var gait_weight := clampf(distance / 1.2, 0.0, 1.0)
	if opponent_left_leg:
		opponent_left_leg.rotation.x = sin(opponent_gait_phase) * 0.52 * gait_weight
	if opponent_right_leg:
		opponent_right_leg.rotation.x = sin(opponent_gait_phase + PI) * 0.52 * gait_weight
	if opponent_left_arm:
		opponent_left_arm.rotation.x = sin(opponent_gait_phase + PI) * 0.38 * gait_weight
	if opponent_right_arm:
		opponent_right_arm.rotation.x = sin(opponent_gait_phase) * 0.38 * gait_weight
	if opponent_player:
		opponent_player.position.y = absf(sin(opponent_gait_phase * 2.0)) * 0.035 * gait_weight
	var look_target := Vector3(ball.global_position.x, opponent_player.global_position.y, ball.global_position.z)
	if opponent_player.global_position.distance_to(look_target) > 0.05:
		opponent_player.look_at(look_target, Vector3.UP)
	if opponent_player.global_position.distance_to(ball.global_position) < 0.78 and opponent_kick_cooldown <= 0.0:
		var shot := Vector3(-ball.global_position.x * 0.18, 0.16, 1.0).normalized()
		ball.apply_central_impulse(shot * 3.2)
		opponent_kick_cooldown = 1.4

func _update_goalkeeper(delta: float) -> void:
	if goalkeeper == null or ball == null:
		return
	var predicted_x := ball.global_position.x
	var approaching_goal := ball.global_position.z < -8.0 and ball.linear_velocity.z < -0.8
	if approaching_goal:
		var time_to_line := clampf((-14.0 - ball.global_position.z) / ball.linear_velocity.z, 0.0, 0.9)
		predicted_x += ball.linear_velocity.x * time_to_line
	var target_x := clampf(predicted_x, -3.0, 3.0) if approaching_goal else 0.0
	goalkeeper.position.x = move_toward(goalkeeper.position.x, target_x, 3.2 * delta)
	var side := signf(predicted_x - goalkeeper.position.x)
	var threat := approaching_goal and ball.linear_velocity.length() > 2.0 and (absf(predicted_x - goalkeeper.position.x) > 0.42 or ball.global_position.y > 1.25)
	goalkeeper_dive = move_toward(goalkeeper_dive, 1.0 if threat else 0.0, delta * (4.5 if threat else 1.8))
	if goalkeeper_left_arm:
		goalkeeper_left_arm.rotation.z = lerpf(-0.45, -1.55, goalkeeper_dive)
		goalkeeper_left_arm.rotation.x = lerpf(0.0, side * 0.8, goalkeeper_dive)
	if goalkeeper_right_arm:
		goalkeeper_right_arm.rotation.z = lerpf(0.45, 1.55, goalkeeper_dive)
		goalkeeper_right_arm.rotation.x = lerpf(0.0, side * 0.8, goalkeeper_dive)
	if goalkeeper_left_leg:
		goalkeeper_left_leg.rotation.x = lerpf(0.0, -0.5, goalkeeper_dive)
	if goalkeeper_right_leg:
		goalkeeper_right_leg.rotation.x = lerpf(0.0, 0.5, goalkeeper_dive)
	goalkeeper.rotation.z = lerpf(0.0, -side * 0.48, goalkeeper_dive)
	goalkeeper.position.y = lerpf(0.0, 0.22, goalkeeper_dive)
	goalkeeper_gait_phase = fposmod(goalkeeper_gait_phase + delta * 5.0, TAU)

func _build_scoreboard() -> void:
	score_label = Label3D.new()
	score_label.text = "ONE TOUCH  |  TRAINING\nGOALS: 0\nLeft stick: move  |  Options: menu"
	score_label.position = Vector3(0, 3.2, 6.5)
	score_label.font_size = 48
	score_label.pixel_size = 0.003
	score_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(score_label)

func _build_fps_monitor() -> void:
	# A small headset-locked performance readout makes real Quest frame rate visible.
	if xr_camera == null:
		return
	fps_label = Label3D.new()
	fps_label.name = "OneTouchFPSMonitor"
	fps_label.text = "FPS: --"
	fps_label.position = Vector3(0.72, 0.42, -1.35)
	fps_label.font_size = 26
	fps_label.pixel_size = 0.0011
	fps_label.modulate = Color(0.48, 0.96, 0.72)
	fps_label.shaded = false
	fps_label.no_depth_test = true
	xr_camera.add_child(fps_label)

func _update_fps_monitor(delta: float) -> void:
	if fps_label == null:
		return
	fps_update_timer += delta
	if fps_update_timer < 0.5:
		return
	fps_update_timer = 0.0
	var current_fps := Engine.get_frames_per_second()
	var frame_ms := 1000.0 / maxf(float(current_fps), 1.0)
	fps_label.text = "FPS: %d  |  %.1f ms" % [current_fps, frame_ms]

func _reset_ball() -> void:
	# Reset the existing physics body after a goal or if it falls out of the pitch.
	if ball == null:
		return
	ball.global_position = BALL_START
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO
	ball.sleeping = false

func _physics_process(delta: float) -> void:
	if ball == null:
		return
	_apply_ball_aerodynamics()
	left_kick_cooldown = maxf(0.0, left_kick_cooldown - delta)
	right_kick_cooldown = maxf(0.0, right_kick_cooldown - delta)
	# Do not let menu-selection presses kick the ball. A short cooldown also
	# prevents one held trigger from applying a fresh impulse every physics frame.
	if not menu_open:
		if _kick_from_foot(left_foot_visual, previous_left, left_controller, left_kick_cooldown, delta):
			left_kick_cooldown = 0.22
		if _kick_from_foot(right_foot_visual, previous_right, right_controller, right_kick_cooldown, delta):
			right_kick_cooldown = 0.22
	if left_foot_visual:
		previous_left = left_foot_visual.global_position
	if right_foot_visual:
		previous_right = right_foot_visual.global_position
	if ball.position.y < -3.0:
		_reset_ball()
	if absf(ball.position.z) > FIELD_LENGTH / 2.0 - 0.65 and absf(ball.position.x) < 3.54 and ball.position.y < 2.29:
		if ball.linear_velocity.length() > 0.5:
			score += 1
			profile_rating = mini(99, 50 + score)
			var rating_profile := ConfigFile.new()
			rating_profile.load("user://player_profile.cfg")
			rating_profile.set_value("player", "rating", profile_rating)
			rating_profile.save("user://player_profile.cfg")
			score_label.text = "ONE TOUCH  |  MATCH\nYOU  %d - 0  OPPONENT\nGOAL!" % score
			_reset_ball()

func _process(delta: float) -> void:
	_update_fps_monitor(delta)
	_handle_vr_controls(delta)
	if menu_open:
		_position_vr_menu_in_front_of_camera()
	_update_legs_from_player_motion(delta)
	if not menu_open:
		_update_goalkeeper(delta)
		_update_opponent_player(delta)
	if not online_room_id.is_empty():
		network_poll_timer += delta
		if network_poll_timer >= 0.05:
			_poll_online_network(network_poll_timer)
			network_poll_timer = 0.0
	if not menu_open and match_time > 0.0:
		match_time = maxf(0.0, match_time - delta)
		if score_label:
			score_label.text = "ONE TOUCH  |  MATCH\nYOU  %d - 0  OPPONENT\n%02d:%02d\nMove: left stick  |  Turn: right stick\nSwing foot + squeeze trigger to shoot" % [score, int(match_time) / 60, int(match_time) % 60]
		if match_time <= 0.0:
			score_label.text = "FULL TIME\nYOU  %d - 0  OPPONENT\nPress A/B to open the menu" % score

func _update_legs_from_player_motion(delta: float) -> void:
	# The player's legs are not gait-animated. Each boot is positioned only
	# from its matching tracked controller pose.
	_animate_player_legs(Vector2.ZERO, delta)

func _animate_player_legs(_stick: Vector2, _delta: float) -> void:
	# HALFTIME-style controller boots are parented directly to their controllers.
	# No automatic gait, knee solver or procedural leg animation is used.
	pass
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
	mesh_instance.name = "PitchSurface" if parent.name == "Pitch" else "StadiumMesh"
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.82
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

func _build_pitch_mowing_stripes(parent: Node3D) -> void:
	# Subtle alternating turf cuts add depth without expensive textures or shaders.
	var stripe_count := 10
	var stripe_length := FIELD_LENGTH / float(stripe_count)
	for i in range(stripe_count):
		var stripe := MeshInstance3D.new()
		stripe.name = "TurfMowingStripe_%02d" % i
		var stripe_mesh := BoxMesh.new()
		stripe_mesh.size = Vector3(FIELD_WIDTH - 0.08, 0.006, stripe_length + 0.012)
		stripe.mesh = stripe_mesh
		stripe.position = Vector3(0.0, -0.009, -FIELD_LENGTH * 0.5 + stripe_length * (float(i) + 0.5))
		var stripe_material := StandardMaterial3D.new()
		stripe_material.albedo_color = Color(0.095, 0.37, 0.15) if i % 2 == 0 else Color(0.065, 0.30, 0.12)
		stripe_material.roughness = 0.94
		stripe.material_override = stripe_material
		parent.add_child(stripe)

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
func _apply_ball_aerodynamics() -> void:
	# Add a bounded Magnus force so a spinning shot bends through the air.
	# Godot's angular_velocity is in world space, so this cross product also
	# works when the player turns or strikes the ball from different angles.
	if ball == null or ball.sleeping:
		return
	var velocity := ball.linear_velocity
	var speed := velocity.length()
	if speed < 1.0:
		return
	var spin := ball.angular_velocity
	if spin.length_squared() < 4.0:
		return
	var magnus_acceleration := spin.cross(velocity) * MAGNUS_COEFFICIENT
	magnus_acceleration = magnus_acceleration.limit_length(MAX_MAGNUS_ACCELERATION)
	ball.apply_central_force(magnus_acceleration * ball.mass)

func _kick_from_foot(foot: Node3D, previous: Vector3, controller: XRController3D, cooldown: float, delta: float) -> bool:
	if foot == null or controller == null or cooldown > 0.0 or delta <= 0.0:
		return false
	var current := foot.global_position
	if previous == Vector3.ZERO:
		return false
	# Measure the tracked boot's actual world velocity rather than using a
	# per-frame distance threshold, which changes with headset frame rate.
	var movement := current - previous
	var foot_velocity := movement / delta
	var foot_speed := foot_velocity.length()
	if foot_speed < 0.45:
		return false
	# Test the swept path as well as the current position so a fast boot cannot
	# pass through the ball between physics ticks without registering contact.
	var closest_point := Geometry3D.get_closest_point_to_segment(ball.global_position, previous, current)
	var contact_offset_world := closest_point - ball.global_position
	var contact_distance := contact_offset_world.length()
	if contact_distance > 0.31:
		return false
	# The boot swing supplies the kick direction and power. Squeezing the
	# trigger adds a deliberate power boost, but is no longer required to kick.
	var power_multiplier := 1.0
	if controller.is_button_pressed(&"trigger_click"):
		power_multiplier = 1.3
	var impulse_strength := clampf(foot_speed * ball.mass * 2.2 * power_multiplier, 0.8, 7.5)
	var kick_direction := foot_velocity.normalized()
	ball.sleeping = false
	var kick_impulse := kick_direction * impulse_strength
	# An off-centre boot strike naturally transfers spin to the ball.
	# Keep the contact offset in the ball's local space for RigidBody3D.
	var local_contact_offset := ball.global_basis.inverse() * contact_offset_world
	ball.apply_impulse(kick_impulse, local_contact_offset)
	ball.angular_velocity = ball.angular_velocity.limit_length(38.0)
	# Clients predict their own kick locally, then tell the room host to apply
	# the same bounded impulse to the authoritative shared ball.
	if not online_room_id.is_empty() and online_ws_joined and not online_room_host:
		var kick_payload := {
			"player_id": player_id,
			"impulse": [kick_impulse.x, kick_impulse.y, kick_impulse.z]
		}
		online_ws.send_text(JSON.stringify(["1", "3", online_topic, "broadcast", {"event": "ball_kick", "payload": kick_payload}]))
	return true

