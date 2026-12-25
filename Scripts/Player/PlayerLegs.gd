extends Node2D
var walk_amount: float = 0.0
var walk_time: float = 0.0
func _process(delta: float) -> void:
	if walk_amount > 0.0:
		walk_time += delta * 10.0
	queue_redraw()
func _draw() -> void:
	var swing := sin(walk_time) * 5.0 * walk_amount
	# LEFT LEG
	draw_line(Vector2(-3, -5),Vector2(-10 + swing, -7),Color("#303a35"),5.0)
	draw_line(Vector2(-10 + swing, -7),Vector2(-13 + swing, -7),Color("#242a29"),4.0)
	# RIGHT LEG
	draw_line(Vector2(-3, 5),Vector2(-10 - swing, 7),Color("#303a35"),5.0)
	draw_line(Vector2(-10 - swing, 7),Vector2(-13 - swing, 7),Color("#242a29"),4.0)
