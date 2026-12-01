
extends Node2D

@onready var board_manager = get_parent().get_node("BoardManager")
@onready var red_template: Area2D = get_parent().get_node("CharacterRed")
@onready var blue_template: Area2D = get_parent().get_node("CharacterBlue")
@onready var turn_manager = get_parent().get_node("TurnManager")

var board: Node2D

var red_pieces: Array[Area2D] = []
var blue_pieces: Array[Area2D] = []

var red_placed_count := 0
var blue_placed_count := 0

var current_team: String = "Red"
var is_placing := false

var placement_canvas: CanvasLayer
var placement_label: Label


func _ready():
	placement_canvas = CanvasLayer.new()
	add_child(placement_canvas)

	placement_label = Label.new()
	placement_canvas.add_child(placement_label)

	placement_label.set_anchors_preset(Control.PRESET_CENTER_TOP)

	placement_label.offset_left = -250
	placement_label.offset_top = 65
	placement_label.offset_right = 250
	placement_label.offset_bottom = 105

	placement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	placement_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	placement_label.add_theme_font_size_override("font_size", 26)

	placement_label.hide()


func start_placement(red_count: int, blue_count: int):
	reset_placement()

	board = board_manager.current_board

	if board == null:
		push_error("No board available for placement!")
		return

	turn_manager.game_started = false
	turn_manager.turn_timer.stop()

	red_pieces = create_team(red_template, red_count, "Red")
	blue_pieces = create_team(blue_template, blue_count, "Blue")

	red_placed_count = 0
	blue_placed_count = 0

	current_team = "Red"
	is_placing = true

	placement_label.show()
	update_placement_display()


func create_team(template: Area2D, amount: int, team_name: String) -> Array[Area2D]:
	var team: Array[Area2D] = []

	for i in range(amount):
		var piece: Area2D

		if i == 0:
			piece = template
		else:
			piece = template.duplicate() as Area2D
			get_parent().add_child(piece)

		piece.name = team_name + "Piece" + str(i + 1)

		piece.board = board
		piece.turn_manager = turn_manager
		piece.grid_position = Vector2i(-999, -999)

		piece.visible = false
		piece.input_pickable = false

		team.append(piece)

	return team


func _input(event):
	if not is_placing:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			try_place_piece()


func try_place_piece():
	var allowed_cells = get_allowed_cells()
	var target_cell = get_nearest_cell()

	if target_cell == Vector2i(-999, -999):
		return

	if not allowed_cells.has(target_cell):
		return

	if is_cell_occupied(target_cell):
		return

	var piece: Area2D

	if current_team == "Red":
		piece = red_pieces[red_placed_count]

		piece.grid_position = target_cell
		piece.set_board(board)
		piece.visible = true
		piece.input_pickable = true

		red_placed_count += 1

	else:
		piece = blue_pieces[blue_placed_count]

		piece.grid_position = target_cell
		piece.set_board(board)
		piece.visible = true
		piece.input_pickable = true

		blue_placed_count += 1

	advance_placement()


func advance_placement():
	if red_placed_count >= red_pieces.size() and blue_placed_count >= blue_pieces.size():
		finish_placement()
		return

	if current_team == "Red":
		if blue_placed_count < blue_pieces.size():
			current_team = "Blue"
		else:
			current_team = "Red"
	else:
		if red_placed_count < red_pieces.size():
			current_team = "Red"
		else:
			current_team = "Blue"

	update_placement_display()


func get_allowed_cells() -> Array[Vector2i]:
	var allowed_cells: Array[Vector2i] = []

	var min_row := 999
	var max_row := -999

	for cell in board.cell_positions:
		min_row = min(min_row, cell.y)
		max_row = max(max_row, cell.y)

	for cell in board.cell_positions:
		if current_team == "Red":
			if cell.y <= min_row + 1:
				allowed_cells.append(cell)
		else:
			if cell.y >= max_row - 1:
				allowed_cells.append(cell)

	return allowed_cells


func get_nearest_cell() -> Vector2i:
	var mouse_position = get_global_mouse_position()

	var closest_cell := Vector2i(-999, -999)
	var closest_distance := INF

	for cell in board.cell_positions:
		var cell_position = board.get_cell_position(cell)
		var distance = mouse_position.distance_to(cell_position)

		if distance < closest_distance:
			closest_distance = distance
			closest_cell = cell

	if closest_distance > 100.0:
		return Vector2i(-999, -999)

	return closest_cell


func is_cell_occupied(cell: Vector2i) -> bool:
	for piece in red_pieces:
		if piece.visible and piece.grid_position == cell:
			return true

	for piece in blue_pieces:
		if piece.visible and piece.grid_position == cell:
			return true

	return false


func update_placement_display():
	var total_pieces: int

	if current_team == "Red":
		total_pieces = red_pieces.size()

		placement_label.add_theme_color_override("font_color", Color("#e53935"))
		placement_label.text = "RED PLAYER — PLACE PIECE " + str(red_placed_count + 1) + "/" + str(total_pieces)

	else:
		total_pieces = blue_pieces.size()

		placement_label.add_theme_color_override("font_color", Color("#448aff"))
		placement_label.text = "BLUE PLAYER — PLACE PIECE " + str(blue_placed_count + 1) + "/" + str(total_pieces)

	board.show_highlights(get_allowed_cells())


func finish_placement():
	is_placing = false

	board.clear_highlights()
	placement_label.hide()

	turn_manager.set_team_pieces(red_pieces, blue_pieces)
	turn_manager.start_game()

	print("All pieces placed. Match started!")


func reset_placement():
	is_placing = false

	if placement_label != null:
		placement_label.hide()

	if board != null:
		board.clear_highlights()

	# Reset all pieces
	for piece in red_pieces + blue_pieces:
		if not is_instance_valid(piece):
			continue

		piece.visible = false
		piece.input_pickable = false
		piece.dragging = false
		piece.grid_position = Vector2i(-999, -999)

		# Delete duplicated pieces
		if piece != red_template and piece != blue_template:
			piece.queue_free()

	# Clear team arrays
	red_pieces.clear()
	blue_pieces.clear()

	# Reset placement counters
	red_placed_count = 0
	blue_placed_count = 0

	current_team = "Red"
