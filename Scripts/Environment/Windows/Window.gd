extends Node2D
# Window and iron door share this scene and the same spawn logic.
enum VisualType { WINDOW, IRON_DOOR }
@export var visual_type: VisualType = VisualType.WINDOW
@export var entry_width: float = 90.0
@export var wall_thickness: float = 24.0
@export var window_spawn_distance: float = 45.0
@export var iron_door_spawn_distance: float = 65.0
@onready var spawn_point: Marker2D = get_node_or_null("SpawnPoint") as Marker2D
func _ready() -> void:
    if spawn_point == null:
        push_error("Window.tscn needs a child Marker2D named SpawnPoint.")
        return
    if visual_type == VisualType.WINDOW:
        spawn_point.position = Vector2(0.0, window_spawn_distance)
    else:
        spawn_point.position = Vector2(0.0, iron_door_spawn_distance)
    queue_redraw()
func _draw() -> void:
    if visual_type == VisualType.WINDOW:
        _draw_window()
    else:
        _draw_iron_door()
func _draw_window() -> void:
    var half_width := entry_width * 0.5
    var half_height := wall_thickness * 0.5
    # Dark frame sitting over the existing wall.
    draw_rect(Rect2(-half_width, -half_height, entry_width, wall_thickness), Color("202b2b"))
    draw_rect(Rect2(-half_width + 4.0, -half_height + 3.0, entry_width - 8.0, wall_thickness - 6.0), Color("607779"))
    draw_rect(Rect2(-half_width + 8.0, -half_height + 6.0, entry_width - 16.0, wall_thickness - 12.0), Color("263f43"))
    # Glass reflections and dividers.
    draw_line(Vector2(-half_width + 12.0, -2.0), Vector2(half_width - 12.0, -2.0), Color("9bb5b2"), 2.0)
    draw_line(Vector2(0.0, -half_height + 6.0), Vector2(0.0, half_height - 6.0), Color("829b99"), 2.0)
    draw_line(Vector2(-half_width + 12.0, 4.0), Vector2(-half_width + 28.0, -4.0), Color("b0c3bd"), 1.5)
func _draw_iron_door() -> void:
    var half_width := entry_width * 0.5
    var half_height := wall_thickness * 0.5
    # Metal frame and dark steel door leaf.
    draw_rect(Rect2(-half_width, -half_height, entry_width, wall_thickness), Color("171d20"))
    draw_rect(Rect2(-half_width + 4.0, -half_height + 3.0, entry_width - 8.0, wall_thickness - 6.0), Color("596367"))
    draw_rect(Rect2(-half_width + 8.0, -half_height + 6.0, entry_width - 16.0, wall_thickness - 12.0), Color("343e42"))
    # Metal reinforcement strips and handle.
    draw_line(Vector2(-half_width + 12.0, -4.0), Vector2(half_width - 12.0, -4.0), Color("879194"), 2.0)
    draw_line(Vector2(-half_width + 12.0, 4.0), Vector2(half_width - 12.0, 4.0), Color("252d30"), 2.0)
    draw_circle(Vector2(half_width - 17.0, 0.0), 2.5, Color("c0b68f"))
