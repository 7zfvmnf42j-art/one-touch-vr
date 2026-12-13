extends Node
## Firebase Realtime Database REST bridge for One Touch lobby metadata.
## This is for accounts/lobbies/presence only, NOT real-time VR movement or ball physics.

signal backend_status(message: String)

var database_url := ""
var auth_token := ""
var _http: HTTPRequest

func _ready() -> void:
	database_url = str(ProjectSettings.get_setting("one_touch/firebase_database_url", "")).strip_edges().trim_suffix("/")
	auth_token = str(ProjectSettings.get_setting("one_touch/firebase_auth_token", "")).strip_edges()
	_http = HTTPRequest.new()
	_http.timeout = 12.0
	add_child(_http)
	if database_url.is_empty():
		backend_status.emit("Firebase not configured: add your Realtime Database URL.")

func is_configured() -> bool:
	return not database_url.is_empty() and database_url.begins_with("https://")

func create_lobby(lobby_id: String, host_id: String, lobby_name: String = "One Touch Match", max_players: int = 11) -> Dictionary:
	if not _valid_key(lobby_id) or not _valid_key(host_id):
		return {"ok": false, "error": "Lobby and host IDs may only contain letters, numbers, hyphens and underscores."}
	var now := int(Time.get_unix_time_from_system())
	var lobby := {
		"name": lobby_name,
		"host_id": host_id,
		"status": "waiting",
		"created_at": now,
		"max_players": clampi(max_players, 2, 22),
		"players": {host_id: {"joined_at": now, "ready": false}}
	}
	return await _request_json("PUT", "lobbies/%s" % lobby_id, lobby)

func get_lobby(lobby_id: String) -> Dictionary:
	if not _valid_key(lobby_id):
		return {"ok": false, "error": "Invalid lobby ID."}
	return await _request_json("GET", "lobbies/%s" % lobby_id)

func join_lobby(lobby_id: String, player_id: String) -> Dictionary:
	if not _valid_key(lobby_id) or not _valid_key(player_id):
		return {"ok": false, "error": "Invalid lobby or player ID."}
	var now := int(Time.get_unix_time_from_system())
	return await _request_json("PATCH", "lobbies/%s/players/%s" % [lobby_id, player_id], {"joined_at": now, "ready": false})

func set_lobby_status(lobby_id: String, status: String) -> Dictionary:
	if not _valid_key(lobby_id) or status not in ["waiting", "starting", "in_match", "finished"]:
		return {"ok": false, "error": "Invalid lobby ID or status."}
	return await _request_json("PATCH", "lobbies/%s" % lobby_id, {"status": status})

func leave_lobby(lobby_id: String, player_id: String) -> Dictionary:
	if not _valid_key(lobby_id) or not _valid_key(player_id):
		return {"ok": false, "error": "Invalid lobby or player ID."}
	return await _request_json("DELETE", "lobbies/%s/players/%s" % [lobby_id, player_id], null)

func list_lobbies() -> Dictionary:
	return await _request_json("GET", "lobbies")

func _valid_key(value: String) -> bool:
	var regex := RegEx.new()
	regex.compile("^[A-Za-z0-9_-]{1,64}$")
	return regex.search(value) != null

func _request_json(method: String, path: String, payload: Variant = null) -> Dictionary:
	if not is_configured():
		var message := "Firebase is not configured. Set one_touch/firebase_database_url in project settings."
		backend_status.emit(message)
		return {"ok": false, "error": message}
	if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return {"ok": false, "error": "A Firebase request is already in progress. Try again shortly."}

	var url := "%s/%s.json" % [database_url, path]
	if not auth_token.is_empty():
		url += "?auth=" + auth_token.uri_encode()
	var headers := PackedStringArray(["Content-Type: application/json"])
	var body := "" if payload == null else JSON.stringify(payload)
	var http_method := HTTPClient.METHOD_GET
	match method:
		"PUT": http_method = HTTPClient.METHOD_PUT
		"PATCH": http_method = HTTPClient.METHOD_PATCH
		"DELETE": http_method = HTTPClient.METHOD_DELETE
	var request_error := _http.request(url, headers, http_method, body)
	if request_error != OK:
		var message := "Firebase request could not start (error %s)." % request_error
		backend_status.emit(message)
		return {"ok": false, "error": message}

	var response: Array = await _http.request_completed
	var result_code: int = response[0]
	var response_code: int = response[1]
	var response_body: PackedByteArray = response[3]
	if result_code != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		var message := "Firebase request failed (HTTP %s, result %s)." % [response_code, result_code]
		backend_status.emit(message)
		return {"ok": false, "error": message, "http_code": response_code}
	var parsed: Variant = JSON.parse_string(response_body.get_string_from_utf8())
	backend_status.emit("Firebase connected.")
	return {"ok": true, "data": parsed, "http_code": response_code}
