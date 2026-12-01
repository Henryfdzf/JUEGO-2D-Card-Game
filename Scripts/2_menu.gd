
extends Control

signal play_requested
signal wiki_requested
signal board_requested
signal teams_requested

@onready var play_button = find_child("Play", true, false)
@onready var wiki_button = find_child("Wiki", true, false)
@onready var board_button = find_child("Board", true, false)
@onready var teams_button = find_child("Team Build", true, false)


func _ready():
	play_button.pressed.connect(_on_play_pressed)
	wiki_button.pressed.connect(_on_wiki_pressed)
	board_button.pressed.connect(_on_board_pressed)
	teams_button.pressed.connect(_on_teams_pressed)


func _on_play_pressed():
	play_requested.emit()


func _on_wiki_pressed():
	wiki_requested.emit()


func _on_board_pressed():
	board_requested.emit()


func _on_teams_pressed():
	teams_requested.emit()
