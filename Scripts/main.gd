
extends Node2D

@onready var game_content = $GameContent

@onready var main_menu = $CanvasLayer/MainMenu
@onready var game_mode_menu = get_node("CanvasLayer/2_menu")
@onready var wiki_menu = $CanvasLayer/wiki_menu
@onready var boards_menu = $CanvasLayer/boards_menu
@onready var teams_menu = $CanvasLayer/teams_menu

@onready var hud = $GameContent/HUD

@onready var board_manager = $GameContent/BoardManager
@onready var red_piece = $GameContent/CharacterRed
@onready var blue_piece = $GameContent/CharacterBlue
@onready var turn_manager = $GameContent/TurnManager
@onready var placement_manager = $GameContent/PlacementManager

@onready var camera = $Camera2D

var return_button: Button


func _ready():
	game_content.hide()
	hud.hide()

	main_menu.show()
	game_mode_menu.hide()
	wiki_menu.hide()
	boards_menu.hide()
	teams_menu.hide()

	create_return_button()

	update_board()

	main_menu.start_requested.connect(open_game_mode_menu)

	game_mode_menu.play_requested.connect(start_game)
	game_mode_menu.wiki_requested.connect(open_wiki_menu)
	game_mode_menu.board_requested.connect(open_boards_menu)
	game_mode_menu.teams_requested.connect(open_teams_menu)

	wiki_menu.return_requested.connect(close_wiki_menu)
	boards_menu.return_requested.connect(close_boards_menu)
	teams_menu.return_requested.connect(close_teams_menu)

	boards_menu.board_selected.connect(select_board)


func create_return_button():
	return_button = Button.new()
	return_button.text = "RETURN"
	return_button.custom_minimum_size = Vector2(110, 35)

	$CanvasLayer.add_child(return_button)

	return_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)

	return_button.offset_left = 20
	return_button.offset_top = -55
	return_button.offset_right = 130
	return_button.offset_bottom = -20

	return_button.z_index = 100
	return_button.hide()

	return_button.pressed.connect(return_to_game_mode_menu)


func update_board():
	var active_board = board_manager.current_board

	if active_board == null:
		return

	for piece in [red_piece, blue_piece]:
		if not active_board.has_cell(piece.grid_position):
			var closest_cell = Vector2i.ZERO
			var closest_distance = INF

			for cell in active_board.cell_positions:
				var distance = Vector2(cell - piece.grid_position).length_squared()

				if distance < closest_distance:
					closest_distance = distance
					closest_cell = cell

			piece.grid_position = closest_cell

	red_piece.set_board(active_board)
	blue_piece.set_board(active_board)

	camera.frame_board(active_board)


func open_game_mode_menu():
	main_menu.hide()
	game_mode_menu.show()


func start_game():
	game_mode_menu.hide()

	game_content.show()
	hud.show()
	return_button.show()

	var red_count = int(teams_menu.get_node("spinBox_redTeam").value)
	var blue_count = int(teams_menu.get_node("spinBox_blueTeam").value)

	placement_manager.start_placement(red_count, blue_count)


func return_to_game_mode_menu():
	turn_manager.game_started = false
	turn_manager.turn_timer.stop()

	placement_manager.is_placing = false
	placement_manager.placement_label.hide()

	if board_manager.current_board != null:
		board_manager.current_board.clear_highlights()

	game_content.hide()
	hud.hide()
	return_button.hide()

	game_mode_menu.show()


func open_wiki_menu():
	game_mode_menu.hide()
	wiki_menu.show()


func close_wiki_menu():
	wiki_menu.hide()
	game_mode_menu.show()


func open_boards_menu():
	game_mode_menu.hide()
	boards_menu.show()


func close_boards_menu():
	boards_menu.hide()
	game_mode_menu.show()


func select_board(new_board_scene: PackedScene):
	board_manager.select_board(new_board_scene)
	update_board()


func open_teams_menu():
	game_mode_menu.hide()
	teams_menu.show()


func close_teams_menu():
	teams_menu.hide()
	game_mode_menu.show()
