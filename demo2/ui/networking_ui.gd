extends Control

const MainScene = preload("res://demo2/main_scene.gd")

@export var main_scene : MainScene

func _process(_delta: float) -> void:
	if multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		%StatusLabel.text = "Offline"
	else:
		if multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED && multiplayer.is_server():
			%StatusLabel.text = "Hosting"
		else:
			match multiplayer.multiplayer_peer.get_connection_status():
				MultiplayerPeer.CONNECTION_DISCONNECTED:
					%StatusLabel.text = "Disconnected"
				MultiplayerPeer.CONNECTION_CONNECTING:
					%StatusLabel.text = "Connecting"
				MultiplayerPeer.CONNECTION_CONNECTED:
					%StatusLabel.text = "Connected"

func _on_host_button_pressed() -> void:
	main_scene.start_server()
	
func _on_join_button_pressed() -> void:
	main_scene.start_client()

func _on_split_button_pressed() -> void:
	main_scene.split_screen()
