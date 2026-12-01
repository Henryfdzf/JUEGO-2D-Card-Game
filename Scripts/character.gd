
extends Area2D

@export var board: Node2D
@export var grid_position := Vector2i(1, 3)
@export var turn_manager: Node
@export var movement_range: int = 1
@export var can_move_diagonally: bool = true

var dragging := false


func _ready():
	input_pickable = true
	input_event.connect(_on_input_event)
	add_to_group("pieces")

	if board != null:
		set_board(board)


func set_board(new_board: Node2D):
	board = new_board
	global_position = board.get_cell_position(grid_position)


func _on_input_event(_viewport, event, _shape_idx):
	if board == null:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			if not turn_manager.can_move(self):
				return

			dragging = true
			board.show_highlights(get_valid_moves())


func _input(event):
	if not dragging:
		return

	if event is InputEventMouseMotion:
		global_position = get_global_mouse_position()

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			dragging = false

			var moved = snap_to_cell()
			board.clear_highlights()

			if moved:
				turn_manager.end_turn(self)


func get_valid_moves() -> Array[Vector2i]:
	var moves: Array[Vector2i] = []

	for cell in board.cell_positions:
		var difference = cell - grid_position

		if difference == Vector2i.ZERO:
			continue

		if abs(difference.x) > movement_range:
			continue

		if abs(difference.y) > movement_range:
			continue

		if not can_move_diagonally and difference.x != 0 and difference.y != 0:
			continue

		if is_occupied(cell):
			continue

		moves.append(cell)

	return moves


func is_occupied(cell: Vector2i) -> bool:
	for piece in get_tree().get_nodes_in_group("pieces"):
		if piece == self:
			continue

		if piece.grid_position == cell:
			return true

	return false


func snap_to_cell() -> bool:
	var closest_cell = grid_position
	var closest_distance = INF

	for cell in board.cell_positions:
		var cell_position = board.get_cell_position(cell)
		var distance = global_position.distance_to(cell_position)

		if distance < closest_distance:
			closest_distance = distance
			closest_cell = cell

	if closest_cell in get_valid_moves():
		grid_position = closest_cell
		global_position = board.get_cell_position(grid_position)

		print(name, " position: ", grid_position)
		return true

	global_position = board.get_cell_position(grid_position)
	return false
