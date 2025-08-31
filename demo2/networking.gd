extends Node

var IP_ADDRESS = "127.0.0.1"
var PORT = 8084
var MAX_CLIENTS = 8

func start_server() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_CLIENTS)
	multiplayer.multiplayer_peer = peer

func start_client() -> void:
	stop()
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(IP_ADDRESS, PORT)
	multiplayer.multiplayer_peer = peer
	
func stop() -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()

# server
# peer_connected(id: int)
# peer_disconnected(id: int)

# client
# connected_to_server()
# connection_failed()
# server_disconnected()

# multiplayer.get_unique_id()
# multiplayer.is_server()

#func create_game():
	#var peer = ENetMultiplayerPeer.new()
	#var error = peer.create_server(PORT, MAX_CONNECTIONS)
	#if error:
		#return error
	#multiplayer.multiplayer_peer = peer
#
	#players[1] = player_info
	#player_connected.emit(1, player_info)

#func remove_multiplayer_peer():
	#multiplayer.multiplayer_peer = null
	#players.clear()
