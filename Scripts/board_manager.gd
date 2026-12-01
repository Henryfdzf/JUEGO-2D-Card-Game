
extends Node2D

@export var board_scene: PackedScene

var current_board: Node2D


func _ready():
	load_board()


func load_board():
	if board_scene == null:
		push_error("No board selected!")
		return

	current_board = board_scene.instantiate()
	add_child(current_board)


func select_board(new_board_scene: PackedScene):
	if new_board_scene == null:
		push_error("Invalid board selection!")
		return

	board_scene = new_board_scene

	if current_board != null:
		remove_child(current_board)
		current_board.queue_free()

	load_board()
