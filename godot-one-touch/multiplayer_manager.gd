extends Node
## Native Quest multiplayer transport foundation.
## ENet direct-connect requires a reachable host/relay; it is not NAT traversal.
signal connection_status_changed(message: String)
signal remote_player_state_received(peer_id: int, position: Vector3, yaw: float)
signal shared_ball_state_received(position: Vector3, rotation: Quaternion, linear_velocity: Vector3, angular_velocity: Vector3)
signal peer_arrived(peer_id: int)
signal peer_departed(peer_id: int)

const DEFAULT_PORT := 2456
const MAX_PLAYERS := 12
var peer: ENetMultiplayerPeer
var connected := false
var _send_clock := 0.0
var _last_ball_send := 0.0

func host_match(port: int = DEFAULT_PORT) -> Error:
	_close_peer()
	var new_peer := ENetMultiplayerPeer.new()
	var result := new_peer.create_server(port, MAX_PLAYERS - 1)
	if result != OK:
		connection_status_changed.emit("Could not host: %s" % error_string(result))
		return result
	peer = new_peer
	multiplayer.multiplayer_peer = peer
	_connect_peer_signals()
	connected = true
	connection_status_changed.emit("Hosting match on port %d" % port)
	return OK

func join_match(address: String, port: int = DEFAULT_PORT) -> Error:
	_close_peer()
	if address.strip_edges().is_empty():
		connection_status_changed.emit("Enter the host address")
		return ERR_INVALID_PARAMETER
	var new_peer := ENetMultiplayerPeer.new()
	var result := new_peer.create_client(address.strip_edges(), port)
	if result != OK:
		connection_status_changed.emit("Could not connect: %s" % error_string(result))
		return result
	peer = new_peer
	multiplayer.multiplayer_peer = peer
	_connect_peer_signals()
	connection_status_changed.emit("Connecting to match...")
	return OK

func leave_match() -> void:
	_close_peer()
	connection_status_changed.emit("Disconnected")

func is_in_match() -> bool:
	return connected and multiplayer.multiplayer_peer != null

func _connect_peer_signals() -> void:
	if not multiplayer.peer_connected.is_connected(_on_peer_connected):
		multiplayer.peer_connected.connect(_on_peer_connected)
	if not multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	if not multiplayer.connected_to_server.is_connected(_on_connected_to_server):
		multiplayer.connected_to_server.connect(_on_connected_to_server)
	if not multiplayer.connection_failed.is_connected(_on_connection_failed):
		multiplayer.connection_failed.connect(_on_connection_failed)
	if not multiplayer.server_disconnected.is_connected(_on_server_disconnected):
		multiplayer.server_disconnected.connect(_on_server_disconnected)

func _close_peer() -> void:
	connected = false
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	peer = null

func _on_peer_connected(id: int) -> void:
	peer_arrived.emit(id)
	connection_status_changed.emit("Player %d joined" % id)

func _on_peer_disconnected(id: int) -> void:
	peer_departed.emit(id)
	connection_status_changed.emit("Player %d left" % id)

func _on_connected_to_server() -> void:
	connected = true
	connection_status_changed.emit("Connected to match")

func _on_connection_failed() -> void:
	_close_peer()
	connection_status_changed.emit("Connection failed")

func _on_server_disconnected() -> void:
	_close_peer()
	connection_status_changed.emit("Host disconnected")

## Call from the local player update loop at around 15-20 Hz.
func publish_player_state(position: Vector3, yaw: float) -> void:
	if not is_in_match():
		return
	if multiplayer.is_server():
		remote_player_state_received.emit(1, position, yaw)
		rpc("receive_player_state", 1, position, yaw)
	else:
		rpc_id(1, "receive_player_state", multiplayer.get_unique_id(), position, yaw)

@rpc("any_peer", "call_remote", "unreliable_ordered")
func receive_player_state(peer_id: int, position: Vector3, yaw: float) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender != 0 and sender != peer_id:
		return
	remote_player_state_received.emit(peer_id, position, yaw)
	rpc("apply_player_state", peer_id, position, yaw)

@rpc("authority", "call_remote", "unreliable_ordered")
func apply_player_state(peer_id: int, position: Vector3, yaw: float) -> void:
	remote_player_state_received.emit(peer_id, position, yaw)

## The host publishes the authoritative ball snapshot. Client kick requests
## still need to be validated and applied by the host before this is production-ready.
func publish_ball_state(position: Vector3, rotation: Quaternion, linear_velocity: Vector3, angular_velocity: Vector3) -> void:
	if not is_in_match() or not multiplayer.is_server():
		return
	rpc("apply_ball_state", position, rotation, linear_velocity, angular_velocity)

@rpc("authority", "call_remote", "unreliable_ordered")
func apply_ball_state(position: Vector3, rotation: Quaternion, linear_velocity: Vector3, angular_velocity: Vector3) -> void:
	shared_ball_state_received.emit(position, rotation, linear_velocity, angular_velocity)
