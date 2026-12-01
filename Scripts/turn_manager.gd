
extends Node

@export var red_piece: Area2D
@export var blue_piece: Area2D

@export var red_player_name: String = "Red"
@export var blue_player_name: String = "Blue"

@export var turn_time: float = 30.0

@export var turn_label: Label
@export var timer_label: Label

@onready var turn_timer: Timer = $TurnTimer

var red_pieces: Array[Area2D] = []
var blue_pieces: Array[Area2D] = []

var current_piece: Area2D
var red_turn := true
var game_started := false


func _ready():
	turn_timer.wait_time = turn_time
	turn_timer.one_shot = true
	turn_timer.timeout.connect(_on_timer_timeout)

	if red_piece != null:
		red_pieces.append(red_piece)

	if blue_piece != null:
		blue_pieces.append(blue_piece)

	current_piece = red_piece

	turn_timer.stop()
	timer_label.text = "Time: " + str(int(turn_time))


func set_team_pieces(new_red_pieces: Array[Area2D], new_blue_pieces: Array[Area2D]):
	red_pieces = new_red_pieces
	blue_pieces = new_blue_pieces

	if not red_pieces.is_empty():
		red_piece = red_pieces[0]

	if not blue_pieces.is_empty():
		blue_piece = blue_pieces[0]


func _process(_delta):
	if game_started and not turn_timer.is_stopped():
		timer_label.text = "Time: %d" % ceili(turn_timer.time_left)


func start_game():
	game_started = true
	red_turn = true
	current_piece = red_piece

	update_turn_display()
	start_turn()


func can_move(piece: Area2D) -> bool:
	if not game_started:
		return false

	if red_turn:
		return red_pieces.has(piece)

	return blue_pieces.has(piece)


func end_turn(piece: Area2D):
	if not can_move(piece):
		return

	switch_turn()


func _on_timer_timeout():
	if game_started:
		switch_turn()


func switch_turn():
	red_turn = not red_turn

	if red_turn:
		current_piece = red_piece
	else:
		current_piece = blue_piece

	update_turn_display()
	start_turn()


func update_turn_display():
	if red_turn:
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
