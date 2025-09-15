extends Node3D

var tests = []
var current_test_node: Node3D

func _ready() -> void:
	var path = "res://demo2/physics/experiments/angular_checks"
	var dir := DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "" && file_name.ends_with(".gd"):
			if not dir.current_is_dir():
				var test_instance = load(path + "/" + file_name)
				tests.append(test_instance)
			else:
				print("Subdirectories not supported", file_name)
			file_name = dir.get_next()
			dir.list_dir_end()
	else:
		print("Could not open directory: ", path)

func _physics_process(delta: float) -> void:
	if !current_test_node:
		var test_script: GDScript = tests.pop_front()
		if test_script:
			current_test_node = Node3D.new()
			current_test_node.set_script(test_script)
			add_child(current_test_node)
			print(test_script.resource_path)
	elif current_test_node.done:
		remove_child(current_test_node)
		current_test_node.free()
		current_test_node = null
