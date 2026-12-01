
extends Control

signal return_requested

@onready var return_button = find_child("Return", true, false)


func _ready():
	return_button.pressed.connect(_on_return_pressed)


func _on_return_pressed():
	return_requested.emit()
