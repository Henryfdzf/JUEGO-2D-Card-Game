
extends Camera2D

@export var move_speed: float = 600.0
@export var zoom_speed: float = 1.15
@export var min_zoom: float = 0.3
@export var max_zoom: float = 3.0
@export var board_margin: float = 100.0

var current_board: Node2D


func _ready():
	pass


func _process(delta):
	var direction := Vector2.ZERO

	if Input.is_key_pressed(KEY_W):
		direction.y -= 1
	if Input.is_key_pressed(KEY_S):
		direction.y += 1
	if Input.is_key_pressed(KEY_A):
		direction.x -= 1
	if Input.is_key_pressed(KEY_D):
		direction.x += 1

	if direction != Vector2.ZERO:
		global_position += direction.normalized() * move_speed * delta / zoom.x


func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:

		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom *= zoom_speed

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom /= zoom_speed

		zoom.x = clamp(zoom.x, min_zoom, max_zoom)
		zoom.y = clamp(zoom.y, min_zoom, max_zoom)



func frame_board(board: Node2D):
	var markers: Array[Marker2D] = []

	for cell in board.get_children():
		var marker = cell.get_node_or_null("Marker2D")

		if marker:
			markers.append(marker)

	if markers.is_empty():
		return

	# Calculate board boundaries
	var bounds := Rect2(markers[0].global_position, Vector2.ZERO)

	for marker in markers:
		bounds = bounds.expand(marker.global_position)

	# Include half the cell size
	var first_cell = markers[0].get_parent()
	var sprite = first_cell.get_node_or_null("Sprite2D")

	if sprite and sprite.texture:
		var cell_size = sprite.texture.get_size() * sprite.global_scale
		bounds = bounds.grow(cell_size.x / 2.0 + board_margin)
		bounds = bounds.grow(cell_size.y / 2.0 + board_margin)
	else:
		bounds = bounds.grow(board_margin)

	# Centre camera
	global_position = bounds.get_center()

	# Calculate zoom to fit entire board
	var viewport_size = get_viewport_rect().size

	var zoom_x = viewport_size.x / bounds.size.x
	var zoom_y = viewport_size.y / bounds.size.y

	var target_zoom = min(zoom_x, zoom_y)

	zoom = Vector2.ONE * clamp(target_zoom, 0.1, max_zoom)
