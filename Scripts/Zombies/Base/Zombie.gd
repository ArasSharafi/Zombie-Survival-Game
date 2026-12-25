extends CharacterBody2D
enum ZombieType {NORMAL,FAST,TANK}
@export var zombie_type: ZombieType = ZombieType.NORMAL
var move_speed: float = 65.0
var hits_remaining: int = 1
var player: CharacterBody2D
var main_node: Node
var path: PackedVector2Array = []
var path_index: int = 0
var path_timer: float = 0.0
const PATH_UPDATE_TIME: float = 0.35
const PLAYER_TOUCH_DISTANCE: float = 25.0
func _ready() -> void:
    add_to_group("zombies")
    main_node = get_tree().current_scene
    setup_zombie_type()
    queue_redraw()
    call_deferred("find_player")
func find_player() -> void:
    player = get_tree().get_first_node_in_group("player") as CharacterBody2D
func setup_zombie_type() -> void:
    match zombie_type:
        ZombieType.NORMAL:
            move_speed = 65.0
            hits_remaining = 1
        ZombieType.FAST:
            move_speed = 130.0
            hits_remaining = 2
        ZombieType.TANK:
            move_speed = 45.0
            hits_remaining = 5
    queue_redraw()
func _physics_process(delta: float) -> void:
    if player == null or not is_instance_valid(player):
        find_player()
        return
    if main_node == null or not is_instance_valid(main_node):
        return
    if global_position.distance_to(player.global_position) <= PLAYER_TOUCH_DISTANCE:
        main_node.game_over()
        return
    path_timer -= delta
    if path_timer <= 0.0:
        update_path()
        path_timer = PATH_UPDATE_TIME
    follow_path()
    if global_position.distance_to(player.global_position) <= PLAYER_TOUCH_DISTANCE:
        main_node.game_over()
func update_path() -> void:
    path = main_node.get_zombie_path(global_position,player.global_position)
    path_index = 1 if path.size() > 1 else 0
func follow_path() -> void:
    if path.is_empty() or path_index >= path.size():
        velocity = Vector2.ZERO
        move_and_slide()
        return
    var target: Vector2 = path[path_index]
    if global_position.distance_to(target) < 8.0:
        path_index += 1
        if path_index >= path.size():
            velocity = Vector2.ZERO
            move_and_slide()
            return
        target = path[path_index]
    var direction := global_position.direction_to(target)
    velocity = direction * move_speed
    move_and_slide()
func take_damage() -> void:
    if hits_remaining <= 0:
        return
    hits_remaining -= 1
    if hits_remaining <= 0:
        if zombie_type == ZombieType.TANK:
            main_node.add_score(50)
        else:
            main_node.add_score(10)
        queue_free()
func _draw() -> void:
    var body_color: Color
    var dark_color: Color
    var clothes_color: Color
    var size := 1.0
    match zombie_type:
        ZombieType.NORMAL:
            body_color = Color("#668f45")
            dark_color = Color("#354c2c")
            clothes_color = Color("#555b45")
            size = 1.0
        ZombieType.FAST:
            body_color = Color("#b66a42")
            dark_color = Color("#713b2d")
            clothes_color = Color("#493b35")
            size = 0.82
        ZombieType.TANK:
            body_color = Color("#777b83")
            dark_color = Color("#393d47")
            clothes_color = Color("#444956")
            size = 1.4
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(size, size))
    # Shadow
    draw_circle(Vector2(2, 4), 15, Color(0, 0, 0, 0.25))
    # Legs
    draw_line(Vector2(-6, 7), Vector2(-8, 15), dark_color, 6)
    draw_line(Vector2(6, 7), Vector2(8, 15), dark_color, 6)
    # Arms
    draw_line(Vector2(-9, -2), Vector2(-17, 5), body_color, 6)
    draw_line(Vector2(9, -2), Vector2(17, 5), body_color, 6)
    # Body
    draw_circle(Vector2.ZERO, 12, dark_color)
    draw_colored_polygon(PackedVector2Array([Vector2(-9, -8),Vector2(9, -8),Vector2(11, 7),Vector2(-11, 7)]),clothes_color)
    # Head
    draw_circle(Vector2(0, -12), 9, dark_color)
    draw_circle(Vector2(0, -12), 7.5, body_color)
    # Eyes
    draw_circle(Vector2(-3, -14), 1.8, Color("#e8d9a0"))
    draw_circle(Vector2(3, -14), 1.8, Color("#e8d9a0"))
    # Mouth
    draw_line(Vector2(-3, -8),Vector2(3, -8),dark_color,2)
    # Clothing details
    draw_line(Vector2(-5, -3), Vector2(5, 4), dark_color, 2)
    if zombie_type == ZombieType.FAST:
        draw_line(Vector2(-5, 2), Vector2(5, 6), body_color, 2)
    elif zombie_type == ZombieType.TANK:
        draw_rect(Rect2(-8, -5, 16, 12),Color("#30343c"))
        draw_circle(Vector2(-5, -1), 2, Color("#999da5"))
        draw_circle(Vector2(5, -1), 2, Color("#999da5"))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
