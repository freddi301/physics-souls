extends Node3D

const Player = preload("res://demo2/player/Player.gd")
var PlayerScene = preload("res://demo2/player/Player.tscn")

var DEBUG_INSTANCE_NAME = OS.get_cmdline_args()[1]
var DEBUG_INSTANCE_POSITION_X = OS.get_cmdline_args()[2]
var DEBUG_INSTANCE_POSITION_Y = OS.get_cmdline_args()[3]

var IP_ADDRESS = "127.0.0.1"
var PORT = 8084
var MAX_CLIENTS = 8

var LevelScene = preload("res://demo2/levels/PlaygroundLevel.tscn")

func load_level() -> void:
	var instance_name = "Level"
	var current_level = get_node_or_null("./" + instance_name)
	if current_level:
		current_level.free()
	var level_instance = LevelScene.instantiate()
	level_instance.name = instance_name
	add_child(level_instance)

@onready var sub_viewport_container_left: SubViewportContainer = %SubViewportContainerLeft
@onready var sub_viewport_container_right: SubViewportContainer = %SubViewportContainerRight
@onready var sub_viewport_container_full: SubViewportContainer = %SubViewportContainerFull

func start_server() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, MAX_CLIENTS)
	if !error:
		multiplayer.multiplayer_peer = peer
	on_player_connected(1)
	sub_viewport_container_left.hide()
	sub_viewport_container_right.hide()
	sub_viewport_container_full.show()

func start_client() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(IP_ADDRESS, PORT)
	if !error:
		multiplayer.multiplayer_peer = peer
	sub_viewport_container_left.hide()
	sub_viewport_container_right.hide()
	sub_viewport_container_full.show()

func split_screen() -> void:
	stop()
	sub_viewport_container_left.show()
	sub_viewport_container_right.show()
	sub_viewport_container_full.hide()
	add_local_player(1)
	add_local_player(2)

func stop() -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	for player_instance in players.get_children():
		player_instance.free()
	load_level()

func _ready():
	get_window().position.x = DEBUG_INSTANCE_POSITION_X.to_int()
	get_window().position.y = DEBUG_INSTANCE_POSITION_Y.to_int()
	multiplayer.peer_connected.connect(on_player_connected)
	multiplayer.peer_disconnected.connect(on_player_disconnected)
	start_server()

@onready var players: Node3D = %Players

func on_player_connected(id):
	if multiplayer.is_server():
		var player_instance: Player = PlayerScene.instantiate()
		player_instance.name = "Remote_" + str(id)
		player_instance.position = Vector3(0, 5, 0)
		players.add_child(player_instance)
		player_instance.commands.set_multiplayer_authority(id)

func add_local_player(id):
	var player_instance: Player = PlayerScene.instantiate()
	player_instance.name = "Local_" + str(id)
	player_instance.position = Vector3(2 * id, 3, 0)
	players.add_child(player_instance)
		
func on_player_disconnected(id):
	if multiplayer.is_server():
		players.get_node("Remote_" + str(id)).free()

const CopyCamera3D = preload("res://demo2/camera/CopyCamera3D.gd")
@onready var camera_left: CopyCamera3D = %Camera3DLeft
@onready var camera_right: CopyCamera3D = %Camera3DRight
@onready var camera_full: CopyCamera3D = %Camera3DFull

func _physics_process(_delta: float) -> void:
	var player_left: Player = players.get_node_or_null("Local_1")
	if player_left != null:
		camera_left.target_camera = player_left.camera.camera
	var player_right: Player = players.get_node_or_null("Local_2")
	if player_right != null:
		camera_right.target_camera = player_right.camera.camera
	if multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED:
		var me: Player = players.get_node_or_null("Remote_" + str(multiplayer.get_unique_id()))
		if me != null:
			camera_full.target_camera = me.camera.camera
