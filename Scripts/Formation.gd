# Used as: const Formation = preload("res://Scripts/Formation.gd")
## Turns one group move order into one destination per unit, so a group
## spreads into a block at the target instead of fighting over a single point.
## Units still collide with each other on the way; this only picks endpoints.

# Units avoid each other at 24 px (2 x the avoidance radius of 12). Slots get
# 2 px of slack on top: at exactly 24 px, big groups (60+) arrived noticeably
# worse in testing, because every shove passed straight on to the neighbours.
const SPACING := 26.0


## Returns {unit: destination} for every unit in `units`.
static func assign(units: Array, target: Vector2, nav_map: RID) -> Dictionary:
	var result := {}
	var n := units.size()
	if n == 0:
		return result
	if n == 1:
		result[units[0]] = target
		return result

	# The block faces the direction of travel, measured from the group's centre.
	var centre := Vector2.ZERO
	for u in units:
		centre += u.global_position
	centre /= n
	var forward := centre.direction_to(target)
	if forward == Vector2.ZERO:
		forward = Vector2.RIGHT
	var right := forward.orthogonal()

	var cols := ceili(sqrt(n))
	var rows := ceili(float(n) / cols)

	# Front-most units take the front row, so nobody walks through the group.
	var sorted := units.duplicate()
	sorted.sort_custom(func(a, b): return a.global_position.dot(forward) > b.global_position.dot(forward))

	var i := 0
	for row in rows:
		var count := mini(cols, n - row * cols)
		# Within a row, keep units' left-to-right order, so paths don't cross.
		var row_units := sorted.slice(i, i + count)
		row_units.sort_custom(func(a, b): return a.global_position.dot(right) < b.global_position.dot(right))
		var depth := ((rows - 1) * 0.5 - row) * SPACING  # block is centred on the target
		for c in count:
			var lateral := (c - (count - 1) * 0.5) * SPACING
			var slot := target + right * lateral + forward * depth
			# Slots that land in a wall or off the map move to the nearest walkable point.
			result[row_units[c]] = NavigationServer2D.map_get_closest_point(nav_map, slot)
		i += count
	return result
