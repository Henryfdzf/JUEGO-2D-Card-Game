
extends Control

signal return_requested
signal board_selected(board_scene: PackedScene)

const PLAINS_BOARD = preload("res://Scenes/Boards/boardPlain.tscn")
const BASIC_BOARD = preload("res://Scenes/Boards/board 4x4.tscn")


func _ready():
	find_button(self, "Plains").pressed.connect(_on_plains_pressed)
	find_button(self, "Basic").pressed.connect(_on_basic_pressed)
	find_button(self, "Return").pressed.connect(_on_return_pressed)


func find_button(parent: Node, button_text: String) -> Button:
	for child in parent.get_children():
		if child is Button and child.text.strip_edges() == button_text:
			return child

		var result = find_button(child, button_text)

		if result != null:
			return result

	return null


func _on_plains_pressed():
	board_selected.emit(PLAINS_BOARD)


func _on_basic_pressed():
	board_selected.emit(BASIC_BOARD)


func _on_return_pressed():
	return_requested.emit()
