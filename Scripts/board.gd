
extends Node2D

var cell_positions: Dictionary = {}


func _ready():
	find_cells()


func find_cells():
	var markers: Array[Marker2D] = []
	var x_positions: Array[float] = []
	var y_positions: Array[float] = []

	# Find every cell's centre
	for cell in get_children():
		var marker = cell.get_node_or_null("Marker2D")

		if marker == null:
			continue

		markers.append(marker)
		x_positions.append(marker.global_position.x)
		y_positions.append(marker.global_position.y)

	# Sort coordinates
	x_positions.sort()
	y_positions.sort()

	# Remove duplicate coordinates
	var unique_x: Array[float] = []
	var unique_y: Array[float] = []

	for x in x_positions:
		if unique_x.is_empty() or abs(x - unique_x[-1]) > 1.0:
			unique_x.append(x)

	for y in y_positions:
		if unique_y.is_empty() or abs(y - unique_y[-1]) > 1.0:
			unique_y.append(y)

	# Assign grid coordinates and update labels
	for marker in markers:
		var col = nearest_index(unique_x, marker.global_position.x)
		var row = nearest_index(unique_y, marker.global_position.y)

		var grid_coord = Vector2i(col, row)

		cell_positions[grid_coord] = marker.global_position

		var cell = marker.get_parent()
		var label = cell.get_node_or_null("CoordinateLabel")

		if label != null:
			label.text = str(grid_coord)

	print("Cells detected: ", cell_positions.size())


func nearest_index(values: Array[float], value: float) -> int:
	var best_index = 0
	var best_distance = INF

	for i in range(values.size()):
		var distance = abs(values[i] - value)

		if distance < best_distance:
			best_distance = distance
			best_index = i

	return best_index


func has_cell(grid_coord: Vector2i) -> bool:
	return cell_positions.has(grid_coord)


func get_cell_position(grid_coord: Vector2i) -> Vector2:
	return cell_positions.get(grid_coord, Vector2.ZERO)


# Show movement indicators
func show_highlights(cells: Array[Vector2i]):
	var positions: Array[Vector2] = []

	for cell in cells:
		var world_position = get_cell_position(cell)
		positions.append($HighlightLayer.to_local(world_position))

	$HighlightLayer.show_cells(positions)


# Remove movement indicators
func clear_highlights():
	$HighlightLayer.clear()
