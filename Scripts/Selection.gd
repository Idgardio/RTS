extends Node2D


var dragging = false
var selected = []
var weakref_selected = []
var drag_start = Vector2.ZERO
var select_rectangle = RectangleShape2D.new()

@onready var select_draw = $SelectDraw


func _unhandled_input(event):
	var mouse = get_global_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			for unit in selected:
				unit.collider.select(false)
			selected = []
			dragging = true
			drag_start = mouse
		elif dragging:
			dragging = false
			select_draw.update_status(drag_start, mouse, dragging)
			var drag_end = mouse
			select_rectangle.extents = abs(drag_end - drag_start) / 2
			var space = get_world_2d().direct_space_state
			var query = PhysicsShapeQueryParameters2D.new()
			query.set_shape(select_rectangle)
			query.transform = Transform2D(0, (drag_end + drag_start)/2)
			selected = space.intersect_shape(query)
			for unit in selected:
				unit.collider.select(true)
				if $Units/Unit.selected == true and $Tower.selected == true:
					$Tower.select(false)
	if dragging:
		if event is InputEventMouseMotion:
			select_draw.update_status(drag_start, mouse, dragging)

