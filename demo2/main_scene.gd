extends Node3D

const PlayerClass = preload("res://demo2/player/player.gd")
var PlayerScene = preload("res://demo2/player/Player.tscn")

var DEBUG_INSTANCE_NAME = OS.get_cmdline_args()[1]
var DEBUG_INSTANCE_POSITION_X = OS.get_cmdline_args()[2]
var DEBUG_INSTANCE_POSITION_Y = OS.get_cmdline_args()[3]

var IP_ADDRESS = "127.0.0.1"
var PORT = 8084
var MAX_CLIENTS = 8

var LevelMapScene = preload("res://demo2/maps/PlaygroundMap.tscn")
var current_map = null
func load_map() -> void:
	if current_map != null:
		current_map.free()
	current_map = LevelMapScene.instantiate()
	add_child(current_map)

func start_server() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, MAX_CLIENTS)
	if !error:
		multiplayer.multiplayer_peer = peer
	on_player_connected(1)
	%SubViewportContainerLeft.hide()
	%SubViewportContainerRight.hide()
	%SubViewportContainerFull.show()

func start_client() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(IP_ADDRESS, PORT)
	if !error:
		multiplayer.multiplayer_peer = peer
	else:
		return
	%SubViewportContainerLeft.hide()
	%SubViewportContainerRight.hide()
	%SubViewportContainerFull.show()

func split_screen() -> void:
	stop()
	%SubViewportContainerLeft.show()
	%SubViewportContainerRight.show()
	%SubViewportContainerFull.hide()
	add_local_player(1)
	add_local_player(2)

func stop() -> void:
	load_map()
	for player_instance in $Players.get_children():
		player_instance.free()
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()

func _ready():
	get_window().position.x = DEBUG_INSTANCE_POSITION_X.to_int()
	get_window().position.y = DEBUG_INSTANCE_POSITION_Y.to_int()
	multiplayer.peer_connected.connect(on_player_connected)
	multiplayer.peer_disconnected.connect(on_player_disconnected)
	start_server()

func on_player_connected(id):
	if multiplayer.is_server():
		var player_instance = PlayerScene.instantiate() as PlayerClass
		player_instance.name = "Remote_" + str(id)
		player_instance.position = Vector3(0, 5, 0)
		%Players.add_child(player_instance)
		player_instance.commands.set_multiplayer_authority(id)

func add_local_player(id):
	var player_instance = PlayerScene.instantiate() as PlayerClass
	player_instance.name = "Local_" + str(id)
	player_instance.position = Vector3(2 * id, 3, 0)
	%Players.add_child(player_instance)
		
func on_player_disconnected(id):
	if multiplayer.is_server():
		%Players.get_node("Remote_" + str(id)).free()

func _physics_process(_delta: float) -> void:
	var player_left = %Players.get_node_or_null("Local_1")
	if player_left != null:
		%Camera3DLeft.target_camera = player_left.camera
	var player_right = %Players.get_node_or_null("Local_2")
	if player_right != null:
		%Camera3DRight.target_camera = player_right.camera
	if multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED:
		var me = %Players.get_node_or_null("Remote_" + str(multiplayer.get_unique_id()))
		if me != null:
			%Camera3DFull.target_camera = me.camera
