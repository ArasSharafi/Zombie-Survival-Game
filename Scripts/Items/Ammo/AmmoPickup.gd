extends Area2D
var ammo_amount: int = 10
func _ready() -> void:
	ammo_amount = randi_range(1, 6) * 10
	body_entered.connect(_on_body_entered)
	queue_redraw()
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var player: Variant = body
	if player.ammo >= player.MAX_AMMO:
		return
	player.add_ammo(ammo_amount)
	print("Ammo collected: ", ammo_amount)
	queue_free()
func _draw() -> void:
	# Shadow
	draw_rect(Rect2(-13, -9, 30, 25),Color(0, 0, 0, 0.25))
	# Box
	draw_rect(Rect2(-15, -13, 30, 25),Color("#79502e"))
	# Border
	draw_rect(Rect2(-15, -13, 30, 25),Color("#38291e"),false,2.0)
	# Metal bands
	draw_rect(Rect2(-4, -13, 8, 25),Color("#b18a4e"))
	draw_rect(Rect2(-15, -3, 30, 5),Color("#b18a4e"))
	# Ammo symbol
	draw_circle(Vector2(0, -1),5,Color("#e5c77d"))
	draw_line(Vector2(-2, -4),Vector2(-2, 2),Color("#59432b"),2)
	draw_line(Vector2(2, -4),Vector2(2, 2),Color("#59432b"),2)
