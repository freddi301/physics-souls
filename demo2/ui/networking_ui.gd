extends Control

const MainScene = preload("res://demo2/MainScene.gd")

@export var main_scene : MainScene
@export var status_label: Label

func _process(_delta: float) -> void:
	if multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		status_label.text = "Offline"
	else:
		if multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED && multiplayer.is_server():
			status_label.text = "Hosting"
		else:
			match multiplayer.multiplayer_peer.get_connection_status():
				MultiplayerPeer.CONNECTION_DISCONNECTED:
					status_label.text = "Disconnected"
				MultiplayerPeer.CONNECTION_CONNECTING:
					status_label.text = "Connecting"
				MultiplayerPeer.CONNECTION_CONNECTED:
					status_label.text = "Connected"

func _on_host_button_pressed() -> void:
	main_scene.start_server()
	
func _on_join_button_pressed() -> void:
	main_scene.start_client()

func _on_split_button_pressed() -> void:
	main_scene.split_screen()
