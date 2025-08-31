extends Control

func _process(delta: float) -> void:
	if multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		%StatusLabel.text = "Offline"
	else:
		if multiplayer.is_server():
			%StatusLabel.text = "Hosting"
		else:
			%StatusLabel.text = "Joined"

func _on_host_button_pressed() -> void:
	MyMultiplayerNetworking.start_server()
	
func _on_join_button_pressed() -> void:
	MyMultiplayerNetworking.start_client()

func _on_quit_button_pressed() -> void:
	MyMultiplayerNetworking.stop()
