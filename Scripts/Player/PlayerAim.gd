extends Node2D
func _draw() -> void:
    # BODY - torso
    draw_circle(Vector2.ZERO, 11.0, Color("#354b43"))
    draw_circle(Vector2.ZERO, 8.5, Color("#536b59"))
    # BODY ARMOR / CLOTHING
    draw_colored_polygon(PackedVector2Array([Vector2(-8, -7),Vector2(5, -9),Vector2(12, -4),Vector2(12, 5),Vector2(5, 9),Vector2(-8, 7)]),Color("#465d50"))
    # HEAD
    draw_circle(Vector2(8, 0), 7.0, Color("#c99b79"))
    draw_circle(Vector2(10, 0), 5.5, Color("#dfb18d"))
    # FACE - eyes
    draw_circle(Vector2(12, -2.5), 0.8, Color("#252525"))
    draw_circle(Vector2(12, 2.5), 0.8, Color("#252525"))
    # NOSE - facing right
    draw_colored_polygon(PackedVector2Array([Vector2(14, -1.5),Vector2(17, 0),Vector2(14, 1.5)]),Color("#a76f58"))
    # LEFT ARM - supporting the front of the gun
    draw_line(Vector2(1, -6),Vector2(20, -2),Color("#c99b79"),4.5)
    draw_circle(Vector2(20, -2), 2.5, Color("#c99b79"))
    # RIGHT ARM - holding the gun grip
    draw_line(Vector2(1, 6),Vector2(19, 5),Color("#c99b79"),4.5)
    draw_line(Vector2(19, 5),Vector2(24, 8),Color("#c99b79"),4.5)
    draw_circle(Vector2(24, 8), 2.5, Color("#c99b79"))
    # GUN GRIP
    draw_colored_polygon(PackedVector2Array([Vector2(20, 3),Vector2(26, 3),Vector2(25, 10),Vector2(22, 10)]),Color("#292d2e"))
    draw_circle(Vector2(13, 7), 2.5, Color("#c99b79"))
    # GUN BODY
    draw_rect(Rect2(Vector2(15, -3.5), Vector2(20, 7)),Color("#252a2b"))
    # GUN TOP
    draw_rect(Rect2(Vector2(20, -2.5), Vector2(13, 5)),Color("#555e60"))
    # GUN BARREL
    draw_rect(Rect2(Vector2(31, -1.5), Vector2(10, 3)),Color("#171b1c"))
    # GUN GRIP
    draw_colored_polygon(PackedVector2Array([Vector2(21, 3),Vector2(27, 3),Vector2(25, 10),Vector2(21, 10)]),Color("#292d2e"))
func _process(_delta: float) -> void:
    queue_redraw()
