extends MultiplayerSynchronizer

func _ready():
	
	visibility_update_mode = MultiplayerSynchronizer.VISIBILITY_PROCESS_PHYSICS

	add_simple_property(NodePath(".:position"))
	add_simple_property(NodePath(".:rotation"))
	add_simple_property(NodePath(".:linear_velocity"))
	add_simple_property(NodePath(".:angular_velocity"))
	
func add_simple_property(path: NodePath) -> void:
	
	if !replication_config.has_property(path):
		
		replication_config.add_property(path)
		replication_config.property_set_spawn(path, true)
		replication_config.property_set_replication_mode(path, SceneReplicationConfig.ReplicationMode.REPLICATION_MODE_ALWAYS)
