extends Node2D
# SETTINGS
const WALL_SCENE: PackedScene = preload("res://Scenes/Environment/Walls/Wall.tscn")
const WINDOW_SCENE: PackedScene = preload("res://Scenes/Environment/Windows/Window.tscn")
const DOOR_SCENE: PackedScene = preload("res://Scenes/Environment/Doors/Door.tscn")
const AMMO_PICKUP_SCENE: PackedScene = preload("res://Scenes/Items/Ammo/Ammo.tscn")
const ZOMBIE_SCENE = preload("res://Scenes/Zombies/Base/Zombie.tscn")
const AMMO_SPAWN_INTERVAL: float = 45.0
const ENTRY_WINDOW: int = 0
const ENTRY_IRON_DOOR: int = 1
const MAP_WIDTH: int = 1600
const MAP_HEIGHT: int = 1000
const GRID_SIZE: int = 50
const SCORE_NORMAL: int = 10
const SCORE_FAST: int = 10
const SCORE_TANK: int = 50

@onready var floor_visual: Polygon2D = $Ground/Floor
@onready var grid: Node2D = $Ground/Grid
@onready var walls: Node2D = $Walls
@onready var camera: Camera2D = $Camera2D

var ammo_spawn_timer: float = AMMO_SPAWN_INTERVAL
var active_ammo_pickup: Node2D = null
var spawn_points: Array[Node2D] = []
var spawn_interval: float = 7.0
var spawn_timer: float = 0.0
var score: int = 0
var is_game_over: bool = false
var score_label: Label
var game_over_overlay: ColorRect
var game_over_label: Label
var difficulty_timer: float = 0.0
var wall_obstacles: Array[Rect2] = []
var zombie_astar := AStarGrid2D.new()
# START
func _ready() -> void:
    setup_floor()
    create_floor_tiles()
    create_floor_details()
    create_floor_final_details()
    create_blood_trails()
    create_grid()
    build_walls()
    setup_zombie_navigation()
    build_windows()
    build_doors()
    setup_camera()
    setup_game_ui()
    ammo_spawn_timer = AMMO_SPAWN_INTERVAL
# FLOOR
func setup_floor() -> void:
    floor_visual.polygon = PackedVector2Array([Vector2(0, 0),Vector2(MAP_WIDTH, 0),Vector2(MAP_WIDTH, MAP_HEIGHT),Vector2(0, MAP_HEIGHT)])
    floor_visual.color = Color(0.20, 0.22, 0.21, 1.0)
    floor_visual.z_index = -10
# GRID
func create_grid() -> void:
    grid.z_index = -5
    # Vertical lines
    for x in range(0, MAP_WIDTH + 1, GRID_SIZE):
        var line := Line2D.new()
        line.points = PackedVector2Array([Vector2(x, 0),Vector2(x, MAP_HEIGHT)])
        line.width = 1.0
        line.default_color = Color(0.32, 0.35, 0.33, 0.30)
        grid.add_child(line)
    # Horizontal lines
    for y in range(0, MAP_HEIGHT + 1, GRID_SIZE):
        var line := Line2D.new()
        line.points = PackedVector2Array([Vector2(0, y),Vector2(MAP_WIDTH, y)])
        line.width = 1.0
        line.default_color = Color(0.24, 0.28, 0.29, 0.55)
        grid.add_child(line)
# WALL CREATOR
func create_wall(wall_position: Vector2, wall_size: Vector2) -> void:
    var wall: StaticBody2D = WALL_SCENE.instantiate() as StaticBody2D
    wall.set("wall_size", wall_size)
    wall.position = wall_position
    walls.add_child(wall)
    # Save wall position for zombie navigation
    var wall_rect := Rect2(wall_position - wall_size / 2.0,wall_size)
    wall_obstacles.append(wall_rect)
# SHARED SPAWN ENTRY CREATOR
# Window and iron door use the same Window.tscn and Window.gd.
func create_spawn_entry(entry_position: Vector2, entry_rotation: float, entry_type: int) -> void:
    var entry := WINDOW_SCENE.instantiate() as Node2D
    entry.position = entry_position
    entry.rotation = entry_rotation
    entry.set("visual_type", entry_type)
    walls.add_child(entry)
    var spawn_point := entry.find_child("SpawnPoint", true, false) as Node2D
    if spawn_point != null:
        spawn_points.append(spawn_point)
    else:
        push_warning("SpawnPoint not found in Window scene!")
# WOODEN DOOR CREATOR
# Wooden doors are decorative only and do not have SpawnPoint.
func create_wooden_door(door_position: Vector2, door_rotation: float = 0.0) -> void:
    var door := DOOR_SCENE.instantiate() as Node2D
    door.position = door_position
    door.rotation = door_rotation
    walls.add_child(door)
# MAP WALLS
func build_walls() -> void:
    # OUTER WALLS
    create_wall(Vector2(800, 12), Vector2(1600, 24))
    create_wall(Vector2(800, 988), Vector2(1600, 24))
    create_wall(Vector2(12, 500), Vector2(24, 1000))
    create_wall(Vector2(1588, 500), Vector2(24, 1000))
    # UPPER LEFT
    create_wall(Vector2(360, 300), Vector2(545, 24))
    create_wall(Vector2(620, 185), Vector2(24, 200))
    # UPPER RIGHT
    create_wall(Vector2(1020, 146), Vector2(24, 240))
    create_wall(Vector2(1239, 280), Vector2(462, 24))
    create_wall(Vector2(1563, 280), Vector2(26, 24))
    # MIDDLE LEFT
    create_wall(Vector2(72, 560), Vector2(96, 24))
    create_wall(Vector2(376, 560), Vector2(312, 24))
    create_wall(Vector2(520, 776), Vector2(24, 400))
    # MIDDLE RIGHT
    create_wall(Vector2(1180, 540), Vector2(570, 24))
    create_wall(Vector2(900, 800), Vector2(24, 350))
    create_wall(Vector2(1450, 800), Vector2(24, 350))
# WINDOWS AND IRON DOORS
# Both use Window.tscn. Only visual_type changes; SpawnPoint logic is shared.
func build_windows() -> void:
    # WINDOWS
    create_spawn_entry(Vector2(250, 30), 0.0, ENTRY_WINDOW)
    create_spawn_entry(Vector2(350, 970),PI, ENTRY_WINDOW)
    create_spawn_entry(Vector2(1200, 30),0.0, ENTRY_WINDOW)
    create_spawn_entry(Vector2(1100, 970), PI, ENTRY_WINDOW)
    # IRON DOORS: same scene and SpawnPoint system, different appearance.
    create_spawn_entry(Vector2(30, 435), 3 * PI / 2.0, ENTRY_IRON_DOOR)
    create_spawn_entry(Vector2(1517, 970), PI , ENTRY_IRON_DOOR)
# WOODEN DOORS
# Decorative only: no SpawnPoint and no zombie-spawn behavior.
func build_doors() -> void:
    # Four circled positions.
    create_wooden_door(Vector2(135, 275), 0.0)
    create_wooden_door(Vector2(595, 130), PI / 2.0)
    create_wooden_door(Vector2(1560, 220), 3*PI / 2.0)
    create_wooden_door(Vector2(1390, 635), PI)
    # The two checked positions are wooden doors as well.
    create_wooden_door(Vector2(110, 620), PI / 2.0)
    create_wooden_door(Vector2(960, 635), 0.0)
    # FLOOR LOOK
func create_floor_tiles() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 12345
    var tile_size := 100
    for x in range(0, MAP_WIDTH, tile_size):
        for y in range(0, MAP_HEIGHT, tile_size):
            var tile := Polygon2D.new()
            tile.polygon = PackedVector2Array([Vector2(1, 1),Vector2(tile_size - 1, 1),Vector2(tile_size - 1, tile_size - 1),Vector2(1, tile_size - 1)])
            tile.position = Vector2(x, y)
            var shade := rng.randf_range(-0.025, 0.025)
            tile.color = Color(0.20 + shade,0.22 + shade,0.21 + shade,1.0)
            tile.z_index = 1
            floor_visual.add_child(tile)
# FLOOR DETAILS
func create_floor_details() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 98765
    # DARK STAINS
    for i in range(35):
        var stain := Polygon2D.new()
        var points := PackedVector2Array()
        var center := Vector2(rng.randf_range(40, MAP_WIDTH - 40),rng.randf_range(40, MAP_HEIGHT - 40))
        var radius := rng.randf_range(8, 22)
        for j in range(8):
            var angle := TAU * j / 8.0
            var r := radius * rng.randf_range(0.6, 1.3)
            points.append(Vector2(cos(angle), sin(angle)) * r)
        stain.polygon = points
        stain.position = center
        stain.color = Color(0.07, 0.075, 0.07, 0.35)
        stain.z_index = 2
        floor_visual.add_child(stain)
    # FLOOR CRACKS
    for i in range(45):
        var crack := Line2D.new()
        var start := Vector2(rng.randf_range(30, MAP_WIDTH - 30),rng.randf_range(30, MAP_HEIGHT - 30))
        var direction := Vector2(rng.randf_range(-1, 1),rng.randf_range(-1, 1)).normalized()
        var length := rng.randf_range(10, 35)
        crack.points = PackedVector2Array([start,start + direction * length * 0.5, start + direction * length])
        crack.width = 1.5
        crack.default_color = Color(0.06, 0.065, 0.06, 0.8)
        crack.z_index = 3
        floor_visual.add_child(crack)
    # SMALL RUBBLE
    for i in range(60):
        var rubble := Polygon2D.new()
        var size := rng.randf_range(2, 6)
        rubble.polygon = PackedVector2Array([Vector2(-size, -size),Vector2(size, -size * 0.5),Vector2(size * 0.5, size),Vector2(-size, size * 0.5)])
        rubble.position = Vector2(rng.randf_range(30, MAP_WIDTH - 30),rng.randf_range(30, MAP_HEIGHT - 30))
        rubble.color = Color(rng.randf_range(0.18, 0.3),rng.randf_range(0.17, 0.26),rng.randf_range(0.14, 0.22),1.0)
        rubble.z_index = 4
        floor_visual.add_child(rubble)
# FINAL FLOOR DETAILS
func create_floor_final_details() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 24680
    # PAPER SCRAPS
    for i in range(22):
        var paper := Polygon2D.new()
        var w := rng.randf_range(10, 22)
        var h := rng.randf_range(8, 17)
        paper.polygon = PackedVector2Array([Vector2(-w / 2, -h / 2),Vector2(w / 2, -h / 2),Vector2(w / 2, h / 2),Vector2(-w / 2, h / 2)])
        paper.position = Vector2(rng.randf_range(40, MAP_WIDTH - 40),rng.randf_range(40, MAP_HEIGHT - 40))
        paper.rotation = rng.randf_range(0, TAU)
        var shade := rng.randf_range(0.0, 0.08)
        paper.color = Color(0.34 + shade,0.32 + shade,0.26 + shade,0.85)
        paper.z_index = 4
        floor_visual.add_child(paper)
        # PAPER FOLD
        var fold := Line2D.new()
        fold.points = PackedVector2Array([Vector2(-w * 0.3, 0),Vector2(w * 0.3, 0)])
        fold.width = 1.0
        fold.default_color = Color(0.16, 0.15, 0.13, 0.7)
        paper.add_child(fold)
    # FLOOR SCRATCHES
    for i in range(35):
        var scratch := Line2D.new()
        var start := Vector2(rng.randf_range(30, MAP_WIDTH - 30),rng.randf_range(30, MAP_HEIGHT - 30))
        var length := rng.randf_range(5, 18)
        scratch.points = PackedVector2Array([start,start + Vector2(rng.randf_range(-length, length),rng.randf_range(-length, length))])
        scratch.width = rng.randf_range(0.7, 1.5)
        scratch.default_color = Color(0.08, 0.09, 0.085, 0.65)
        scratch.z_index = 3
        floor_visual.add_child(scratch)
    # DUST PATCHES
    for i in range(25):
        var dust := Polygon2D.new()
        var radius := rng.randf_range(12, 30)
        var points := PackedVector2Array()
        for j in range(10):
            var angle := TAU * j / 10.0
            var r := radius * rng.randf_range(0.6, 1.2)
            points.append(Vector2(cos(angle) * r,sin(angle) * r))
        dust.polygon = points
        dust.position = Vector2(rng.randf_range(40, MAP_WIDTH - 40),rng.randf_range(40, MAP_HEIGHT - 40))
        dust.color = Color(0.12, 0.13, 0.12, 0.22)
        dust.z_index = 2
        floor_visual.add_child(dust)
# BLOOD SYSTEM
func create_blood_trails() -> void:
    var blood_layer := Node2D.new()
    blood_layer.name = "BloodTrails"
    blood_layer.z_index = -9
    $Ground.add_child(blood_layer)
    randomize()
    var blood_colors = [
        Color(0.20, 0.015, 0.02, 0.95),
        Color(0.32, 0.015, 0.025, 0.90),
        Color(0.16, 0.01, 0.015, 0.85),
        Color(0.27, 0.025, 0.03, 0.95)
    ]
    # LONG BLOOD TRAILS
    for i in range(35):
        var trail := Line2D.new()
        var start_x = randf_range(80, 1520)
        var start_y = randf_range(80, 920)
        var direction = Vector2(randf_range(-1.0, 1.0),randf_range(-1.0, 1.0)).normalized()
        var points := PackedVector2Array()
        for j in range(9):
            var point = Vector2(start_x,start_y) + direction * j * randf_range(12, 25)
            point += Vector2(randf_range(-9, 9),randf_range(-9, 9))
            points.append(point)
        trail.points = points
        trail.width = randf_range(3.0, 9.0)
        trail.default_color = blood_colors.pick_random()
        trail.begin_cap_mode = Line2D.LINE_CAP_ROUND
        trail.end_cap_mode = Line2D.LINE_CAP_ROUND
        blood_layer.add_child(trail)
    # BLOOD SPLASHES
    for i in range(180):
        var splash := Polygon2D.new()
        var center = Vector2(randf_range(60, 1540),randf_range(60, 940))
        var points := PackedVector2Array()
        var radius = randf_range(3.0, 13.0)
        for j in range(8):
            var angle = TAU * j / 8.0
            var r = radius * randf_range(0.5, 1.3)
            points.append(Vector2(cos(angle) * r,sin(angle) * r))
        splash.polygon = points
        splash.position = center
        splash.color = blood_colors.pick_random()
        blood_layer.add_child(splash)
    # LARGE BLOOD POOLS
    for i in range(22):
        var pool := Polygon2D.new()
        var center := Vector2(randf_range(150, 1450),randf_range(120, 880))
        # Several tile sizes
        var width := randf_range(100.0, 260.0)
        var height := randf_range(80.0, 210.0)
        var points := PackedVector2Array()
        var segments := 20
        for j in range(segments):
            var angle := TAU * j / segments
            var irregularity := randf_range(0.75, 1.2)
            var x := cos(angle) * width * 0.5 * irregularity
            var y := sin(angle) * height * 0.5 * irregularity
            points.append(Vector2(x, y))
        pool.polygon = points
        pool.position = center
        pool.color = [
            Color(0.20, 0.005, 0.012, 0.95),
            Color(0.28, 0.008, 0.018, 0.92),
            Color(0.15, 0.003, 0.008, 0.95)
        ].pick_random()
        blood_layer.add_child(pool)
        # Smaller pools around the main stain
        for k in range(randi_range(3, 7)):
            var small_pool := Polygon2D.new()
            var offset := Vector2(randf_range(-width * 0.7, width * 0.7),randf_range(-height * 0.7, height * 0.7))
            var radius := randf_range(8.0, 24.0)
            var small_points := PackedVector2Array()
            for j in range(10):
                var angle := TAU * j / 10.0
                small_points.append(Vector2(cos(angle) * radius,sin(angle) * radius))
            small_pool.polygon = small_points
            small_pool.position = center + offset
            small_pool.color = pool.color
            blood_layer.add_child(small_pool)
func setup_zombie_navigation() -> void:
    zombie_astar.region = Rect2i(0, 0, 160, 100)
    zombie_astar.cell_size = Vector2(10, 10)
    zombie_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_AT_LEAST_ONE_WALKABLE
    zombie_astar.update()
    for wall_rect in wall_obstacles:
        var blocked_rect := wall_rect.grow(14.0)
        var min_cell := Vector2i(
            maxi(0, int(floor(blocked_rect.position.x / 10.0))),
            maxi(0, int(floor(blocked_rect.position.y / 10.0))))
        var max_cell := Vector2i(
            mini(159, int(floor(blocked_rect.end.x / 10.0))),
            mini(99, int(floor(blocked_rect.end.y / 10.0))))
        for x in range(min_cell.x, max_cell.x + 1):
            for y in range(min_cell.y, max_cell.y + 1):
                var cell_rect := Rect2(Vector2(x, y) * 10.0,Vector2(10, 10))
                if blocked_rect.intersects(cell_rect):
                    zombie_astar.set_point_solid(Vector2i(x, y),true)
func find_nearest_walkable_cell(cell: Vector2i) -> Vector2i:
    if not zombie_astar.is_in_boundsv(cell):
        return Vector2i(-1, -1)
    if not zombie_astar.is_point_solid(cell):
        return cell
    for radius in range(1, 9):
        var best_cell := Vector2i(-1, -1)
        var best_distance := INF
        for x in range(-radius, radius + 1):
            for y in range(-radius, radius + 1):
                if maxi(absi(x), absi(y)) != radius:
                    continue
                var candidate := cell + Vector2i(x, y)
                if not zombie_astar.is_in_boundsv(candidate):
                    continue
                if zombie_astar.is_point_solid(candidate):
                    continue
                var distance := Vector2(x, y).length()
                if distance < best_distance:
                    best_distance = distance
                    best_cell = candidate
        if best_cell != Vector2i(-1, -1):
            return best_cell
    return Vector2i(-1, -1)
func get_zombie_path(start_position: Vector2,target_position: Vector2) -> PackedVector2Array:
    var start_local := to_local(start_position)
    var target_local := to_local(target_position)
    var start_cell := Vector2i(int(floor(start_local.x / 10.0)),int(floor(start_local.y / 10.0)))
    var target_cell := Vector2i(int(floor(target_local.x / 10.0)),int(floor(target_local.y / 10.0)))
    start_cell = find_nearest_walkable_cell(start_cell)
    target_cell = find_nearest_walkable_cell(target_cell)
    if start_cell == Vector2i(-1, -1):
        return PackedVector2Array()
    if target_cell == Vector2i(-1, -1):
        return PackedVector2Array()
    var local_path := zombie_astar.get_point_path(start_cell,target_cell)
    var world_path := PackedVector2Array()
    for point in local_path:
        world_path.append(to_global(point))
    return world_path
# CAMERA
func setup_camera() -> void:
    camera.position = Vector2(MAP_WIDTH / 2,MAP_HEIGHT / 2)
    camera.zoom = Vector2(0.60, 0.60)
    camera.enabled = true
    #PROCESS
func _process(delta: float) -> void:
    if is_game_over:
        return
    # ZOMBIE SPAWNING
    spawn_timer += delta
    difficulty_timer += delta
    if difficulty_timer >= 30.0:
        difficulty_timer -= 30.0
        spawn_interval = maxf(3.0, spawn_interval - 1.0)
    if spawn_timer >= spawn_interval:
        spawn_timer -= spawn_interval
        spawn_zombie()
    # AMMO SPAWNING
    ammo_spawn_timer -= delta
    if ammo_spawn_timer <= 0.0:
        if active_ammo_pickup == null or not is_instance_valid(active_ammo_pickup):
            spawn_ammo_pickup()
        ammo_spawn_timer = AMMO_SPAWN_INTERVAL
func spawn_zombie() -> void:
    if spawn_points.is_empty():
        push_warning("No zombie spawn points!")
        return
    var spawn_point: Node2D = spawn_points.pick_random()
    var zombie = ZOMBIE_SCENE.instantiate()
    var roll := randf() * 100.0
    if roll < 50.0:
        zombie.zombie_type = 0
    elif roll < 85.0:
        zombie.zombie_type = 1
    else:
        zombie.zombie_type = 2
    add_child(zombie)
    zombie.global_position = spawn_point.global_position
func setup_game_ui() -> void:
    var ui := CanvasLayer.new()
    ui.name = "GameUI"
    add_child(ui)
    # SCORE
    score_label = Label.new()
    score_label.position = Vector2(20, 20)
    score_label.text = "SCORE: 0"
    score_label.add_theme_font_size_override("font_size", 28)
    score_label.add_theme_color_override("font_color", Color.WHITE)
    ui.add_child(score_label)
    # GAME OVER BACKGROUND
    game_over_overlay = ColorRect.new()
    game_over_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    game_over_overlay.color = Color(0, 0, 0, 0.82)
    game_over_overlay.visible = false
    ui.add_child(game_over_overlay)
    # GAME OVER TEXT
    game_over_label = Label.new()
    game_over_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    game_over_label.text = "GAME OVER"
    game_over_label.add_theme_font_size_override("font_size", 44)
    game_over_label.add_theme_color_override("font_color", Color.WHITE)
    game_over_overlay.add_child(game_over_label)
func add_score(amount: int) -> void:
    if is_game_over:
        return
    score += amount
    score_label.text = "SCORE: " + str(score)
func game_over() -> void:
    if is_game_over:
        return
    is_game_over = true
    game_over_label.text = "GAME OVER\nFINAL SCORE: " + str(score)
    game_over_overlay.visible = true

    get_tree().paused = true

func spawn_ammo_pickup() -> void:
    var player := get_tree().get_first_node_in_group("player")

    if player == null:
        return

    var space_state := get_world_2d().direct_space_state

    var check_shape := CircleShape2D.new()
    check_shape.radius = 25.0

    for attempt in range(60):

        var random_position := Vector2(
            randf_range(50.0, 1550.0),
            randf_range(50.0, 950.0)
        )

        var query := PhysicsShapeQueryParameters2D.new()

        query.shape = check_shape
        query.transform = Transform2D(0.0, random_position)
        query.collision_mask = 0xFFFFFFFF
        query.collide_with_bodies = true
        query.collide_with_areas = true
        query.exclude = [player.get_rid()]

        var collisions := space_state.intersect_shape(query, 1)

        if collisions.is_empty():

            active_ammo_pickup = AMMO_PICKUP_SCENE.instantiate()

            add_child(active_ammo_pickup)

            active_ammo_pickup.global_position = random_position

            print("Ammo spawned at: ", random_position)

            return

    push_warning("Could not find a safe ammo spawn position!")
