
extends Control

signal return_requested

@onready var return_button: Button = $ColorRect/Return


func _ready():
	return_button.pressed.connect(_on_return_pressed)


func _on_return_pressed():
	return_requested.emit()
