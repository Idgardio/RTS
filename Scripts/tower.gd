extends StaticBody2D


var selected = false
@onready var spawnpoint = $Spawnpoint
@onready var spawn_move = spawnpoint.get_global_position()


func select(select_set):
	selected = select_set
	$Selected.visible = select_set
	$SpawnMove.visible = select_set

var spawn_scene = preload("res://Scenes/unit.tscn")

func _spawn():
	var spawn = spawn_scene.instantiate()
	spawn.position = $Spawnpoint.position
	add_child(spawn)
	spawn.move_to(spawn_move)

func _unhandled_input(event):
	if selected:
		if event.is_action_pressed("spawn"):
			if selected == true:
				_spawn()
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
			spawn_move = get_global_mouse_position()
			$SpawnMove.global_position = get_global_mouse_position()
