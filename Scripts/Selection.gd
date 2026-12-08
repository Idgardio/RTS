extends Node2D

## Left click / drag selects, right click orders the selection to move.
## Selectable things are in the "selectable" group; units are also in "units".

const Formation = preload("res://Scripts/Formation.gd")

const CLICK_THRESHOLD := 4.0  # drags shorter than this (px) count as a click
const MAX_PICKED := 512       # physics queries return at most 32 results by default

var dragging := false
var selected := []            # the selected nodes
var drag_start := Vector2.ZERO
var select_rectangle := RectangleShape2D.new()

@onready var select_draw = $SelectDraw


func _unhandled_input(event):
	var mouse := get_global_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_set_selection([])
			dragging = true
			drag_start = mouse
		elif dragging:
			dragging = false
			select_draw.update_status(drag_start, mouse, dragging)
			_set_selection(_pick(drag_start, mouse))
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.is_released():
		order_move(mouse)
	if dragging and event is InputEventMouseMotion:
		select_draw.update_status(drag_start, mouse, dragging)


## Sends every selected unit to its own slot of a formation around `target`.
func order_move(target: Vector2) -> void:
	var movers := []
	for node in selected:
		if is_instance_valid(node) and node.has_method("move_to"):
			movers.append(node)
	var slots := Formation.assign(movers, target, get_world_2d().navigation_map)
	for unit in slots:
		unit.move_to(slots[unit])


## Returns the selectable nodes under a click at `b`, or inside the box from `a` to `b`.
func _pick(a: Vector2, b: Vector2) -> Array:
	var space := get_world_2d().direct_space_state
	var is_click := a.distance_to(b) < CLICK_THRESHOLD
	var hits: Array
	if is_click:
		var point_query := PhysicsPointQueryParameters2D.new()
		point_query.position = b
		hits = space.intersect_point(point_query, MAX_PICKED)
	else:
		select_rectangle.size = abs(b - a)
		var shape_query := PhysicsShapeQueryParameters2D.new()
		shape_query.shape = select_rectangle
		shape_query.transform = Transform2D(0, (a + b) / 2)
		hits = space.intersect_shape(shape_query, MAX_PICKED)

	var picked := []
	for hit in hits:
		var node = hit.collider
		# Skip anything that can't be selected (enemies, walls) and duplicate hits.
		if node.is_in_group("selectable") and not picked.has(node):
			picked.append(node)

	# Units take priority over buildings.
	var units := picked.filter(func(n): return n.is_in_group("units"))
	if not units.is_empty():
		picked = units
	if is_click and picked.size() > 1:
		picked = picked.slice(0, 1)
	return picked


func _set_selection(new_selection: Array) -> void:
	for node in selected:
		if is_instance_valid(node):  # units may have died while selected
			node.select(false)
	selected = new_selection
	for node in selected:
		node.select(true)
