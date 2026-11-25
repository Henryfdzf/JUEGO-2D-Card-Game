
extends Control

signal start_requested

@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButtom


func _ready():
	start_button.pressed.connect(_on_start_button_pressed)


func _on_start_button_pressed():
	start_requested.emit()
