extends Node3D

const PlayerClass = preload("res://demo2/player/player.gd")
var PlayerScene = preload("res://demo2/player/Player.tscn")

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
	else:
		return
	_on_player_connected(1)
	%SubViewportContainerLeft.hide()
	%SubViewportContainerRight.hide()
	%SubViewportContainerFull.show()
	#print("instance ", DEBUG_INSTANCE_NAME, " hosting")
	#print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())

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
	#print("instance ", DEBUG_INSTANCE_NAME, " joining")
	#print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())

func split_screen() -> void:
	stop()
	%SubViewportContainerLeft.show()
	%SubViewportContainerRight.show()
	%SubViewportContainerFull.hide()
	_on_player_connected(100)
	_on_player_connected(200)

func stop() -> void:
	if multiplayer.is_server():
		for player_instance in $Players.get_children():
			player_instance.free()
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	#print("instance ", DEBUG_INSTANCE_NAME, " leaving")
	#print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())

func _ready():
	#print("instance ", DEBUG_INSTANCE_NAME, " ready")
	get_window().position.x = DEBUG_INSTANCE_POSITION_X.to_int()
	get_window().position.y = DEBUG_INSTANCE_POSITION_Y.to_int()
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	start_server()

func _on_player_connected(id):
	#print("instance ", DEBUG_INSTANCE_NAME, " connected ", id)
	#print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())
	if multiplayer.is_server():
		var player_instance = PlayerScene.instantiate() as PlayerClass
		player_instance.get_node("Commands").set_multiplayer_authority(id)
		player_instance.name = "Player_" + str(id)
		player_instance.global_position = Vector3(0, 10, 0)
		%Players.add_child(player_instance)
		
func _on_player_disconnected(id):
	#print("instance ", DEBUG_INSTANCE_NAME, " disconnected ", id)
	#print("instance ", DEBUG_INSTANCE_NAME, " unique id ", multiplayer.get_unique_id())
	if multiplayer.is_server():
		%Players.get_node("Player_" + str(id)).free()

func _process(delta: float) -> void:
	var player_left = %Players.get_node_or_null("Player_100") as PlayerClass
	if player_left != null:
		%Camera3DLeft.target_camera = player_left.get_camera()
	var player_right = %Players.get_node_or_null("Player_200") as PlayerClass
	if player_right != null:
		%Camera3DRight.target_camera = player_right.get_camera()
	var me = %Players.get_node_or_null("Player_" + str(multiplayer.get_unique_id())) as PlayerClass
	if me != null:
		%Camera3DFull.target_camera = me.get_camera()
