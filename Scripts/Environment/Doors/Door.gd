extends Node2D
# Decorative wooden door only. It has no SpawnPoint and no gameplay logic.
@export var door_width: float = 100.0
@export var wall_thickness: float = 24.0
func _draw() -> void:
	var half_width := door_width * 0.5
	var half_height := wall_thickness * 0.5
	# Wooden frame and panel.
	draw_rect(Rect2(-half_width, -half_height, door_width, wall_thickness), Color("29201a"))
	draw_rect(Rect2(-half_width + 4.0, -half_height + 3.0, door_width - 8.0, wall_thickness - 6.0), Color("765033"))
	draw_rect(Rect2(-half_width + 9.0, -half_height + 5.0, door_width - 18.0, wall_thickness - 10.0), Color("5b3b28"))
	# Planks, wood grain, and small handle.
	for i in range(1, 4):
		var x := -half_width + door_width * float(i) / 4.0
		draw_line(Vector2(x, -half_height + 6.0), Vector2(x, half_height - 6.0), Color("3b281e"), 1.5)
	draw_line(Vector2(-half_width + 12.0, -3.0), Vector2(half_width - 12.0, -3.0), Color("98704a"), 1.0)
	draw_circle(Vector2(half_width - 16.0, 0.0), 2.5, Color("c2a46c"))
