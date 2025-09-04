extends MultiplayerSynchronizer

func _ready():
	
	if !multiplayer.is_server():
		var rigidbody = get_node("..") as RigidBody3D
		rigidbody.process_mode = Node.PROCESS_MODE_DISABLED
		rigidbody.disable_mode = CollisionObject3D.DISABLE_MODE_MAKE_STATIC

	add_simple_property(NodePath(".:position"))
	add_simple_property(NodePath(".:rotation"))
	add_simple_property(NodePath(".:linear_velocity"))
	add_simple_property(NodePath(".:angular_velocity"))
	
func add_simple_property(path: NodePath) -> void:
	if not replication_config.has_property(path):
		replication_config.add_property(path)
		replication_config.property_set_spawn(path, true)
		replication_config.property_set_replication_mode(path, SceneReplicationConfig.ReplicationMode.REPLICATION_MODE_ALWAYS)
