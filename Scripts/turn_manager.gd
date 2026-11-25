
extends Node

@export var red_piece: Area2D
@export var blue_piece: Area2D

@export var red_player_name: String = "Red"
@export var blue_player_name: String = "Blue"

@export var turn_time: float = 30.0

@export var turn_label: Label
@export var timer_label: Label

@onready var turn_timer: Timer = $TurnTimer

var current_piece: Area2D
var game_started := false


func _ready():
	turn_timer.wait_time = turn_time
	turn_timer.one_shot = true

	turn_timer.timeout.connect(_on_timer_timeout)

	current_piece = red_piece

	turn_timer.stop()
	timer_label.text = "Time: " + str(int(turn_time))


func _process(_delta):
	if game_started and not turn_timer.is_stopped():
		timer_label.text = "Time: %d" % ceili(turn_timer.time_left)


func start_game():
	game_started = true
	current_piece = red_piece

	update_turn_display()
	start_turn()


func can_move(piece: Area2D) -> bool:
	return game_started and piece == current_piece


func end_turn(piece: Area2D):
	if not game_started or piece != current_piece:
		return

	switch_turn()


func _on_timer_timeout():
	if game_started:
		switch_turn()


func switch_turn():
	if current_piece == red_piece:
		current_piece = blue_piece
	else:
		current_piece = red_piece

	update_turn_display()
	start_turn()


func update_turn_display():
	if current_piece == red_piece:
		turn_label.text = red_player_name + "'s Turn"
		turn_label.add_theme_color_override("font_color", Color("#e53935"))
		timer_label.add_theme_color_override("font_color", Color("#e53935"))
	else:
		turn_label.text = blue_player_name + "'s Turn"
		turn_label.add_theme_color_override("font_color", Color("#448aff"))
		timer_label.add_theme_color_override("font_color", Color("#448aff"))


func start_turn():
	turn_timer.stop()
	turn_timer.start(turn_time)

	timer_label.text = "Time: %d" % ceili(turn_time)
