extends Node3D

@export var player_scene: PackedScene

var DEBUG_INSTANCE_NAME = OS.get_cmdline_args()[1]
var DEBUG_INSTANCE_POSITION_X = OS.get_cmdline_args()[2]
var DEBUG_INSTANCE_POSITION_Y = OS.get_cmdline_args()[3]

var IP_ADDRESS = "127.0.0.1"
var PORT = 8084
var MAX_CLIENTS = 8

func start_server() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, MAX_CLIENTS)
	if !error:
		multiplayer.multiplayer_peer = peer
	_on_player_connected(1)
	print("instance ", DEBUG_INSTANCE_NAME, " hosting")
	print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())

func start_client() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(IP_ADDRESS, PORT)
	if !error:
		multiplayer.multiplayer_peer = peer
	print("instance ", DEBUG_INSTANCE_NAME, " joining")
	print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())
	
func stop() -> void:
	if multiplayer.is_server():
		for player_id in player_map:
			(player_map[player_id] as Node3D).queue_free()
		player_map.clear()
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	print("instance ", DEBUG_INSTANCE_NAME, " leaving")
	print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())


func _ready():
	print("instance ", DEBUG_INSTANCE_NAME, " ready")
	get_window().position.x = DEBUG_INSTANCE_POSITION_X.to_int()
	get_window().position.y = DEBUG_INSTANCE_POSITION_Y.to_int()
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)

var player_map = {}

func _on_player_connected(id):
	print("instance ", DEBUG_INSTANCE_NAME, " connected ", id)
	print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())
	if multiplayer.is_server():
		var player_instance = player_scene.instantiate()
		%Players.add_child(player_instance, true)
		player_map[id] = player_instance
	
func _on_player_disconnected(id):
	print("instance ", DEBUG_INSTANCE_NAME, " disconnected ", id)
	print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())
	if multiplayer.is_server():
		(player_map[id] as Node3D).queue_free()
		player_map.erase(id)
