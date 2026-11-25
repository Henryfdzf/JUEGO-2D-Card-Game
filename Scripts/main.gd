
extends Node2D

@onready var game_content = $GameContent
@onready var main_menu = $CanvasLayer/MainMenu
@onready var hud = $GameContent/HUD


func _ready():
	game_content.hide()
	hud.hide()
	main_menu.show()

	main_menu.start_requested.connect(start_game)


func start_game():
	main_menu.hide()
	game_content.show()
	hud.show()
	$GameContent/TurnManager.start_game()
