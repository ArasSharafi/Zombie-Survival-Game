extends Node2D
func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-7, -2),Vector2(3, -2),Vector2(7, 0),Vector2(3, 2),Vector2(-7, 2)]),Color("#d6b66e"))
	draw_circle(Vector2(3, 0), 1.5, Color("#fff0b0"))
	draw_line(Vector2(-6, 2),Vector2(3, 2),Color("#765b36"),1.0)
