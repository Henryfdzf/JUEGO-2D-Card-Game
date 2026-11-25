
extends Node2D

var positions: Array[Vector2] = []


func show_cells(new_positions: Array[Vector2]):
	positions = new_positions
	queue_redraw()


func clear():
	positions.clear()
	queue_redraw()


func _draw():
	for cell_position in positions:
		draw_circle(
			cell_position,
			12.0,
			Color(0.9, 0.9, 0.9, 0.85)
		)
