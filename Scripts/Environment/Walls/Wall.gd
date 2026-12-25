extends StaticBody2D
@export var wall_size: Vector2 = Vector2(100, 24)
#COLOR
@export var wall_color: Color = Color(0.30, 0.34, 0.34, 1.0)
@export var shadow_color: Color = Color(0.04, 0.05, 0.05, 0.45)
@export var outline_color: Color = Color(0.13, 0.16, 0.16, 1.0)
@export var highlight_color: Color = Color(0.48, 0.52, 0.50, 1.0)
# NODE
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var shadow: Polygon2D = $Shadow
@onready var visual: Polygon2D = $Polygon2D
@onready var outline: Line2D = $Outline
func _ready() -> void:
    setup_collision()
    setup_visual()
# WALL
func get_wall_points(offset: Vector2 = Vector2.ZERO) -> PackedVector2Array:
    var half := wall_size * 0.5
    return PackedVector2Array([
        Vector2(-half.x, -half.y) + offset,
        Vector2(half.x, -half.y) + offset,
        Vector2(half.x, half.y) + offset,
        Vector2(-half.x, half.y) + offset
    ])
# PHYSICS
func setup_collision() -> void:
    var rectangle := RectangleShape2D.new()
    rectangle.size = wall_size
    collision_shape.shape = rectangle
# APPEARANCE
func setup_visual() -> void:
    var points := get_wall_points()
    shadow.polygon = get_wall_points(Vector2(4, 5))
    shadow.color = shadow_color
    shadow.z_index = 1
    visual.polygon = points
    visual.color = wall_color
    visual.z_index = 2
    outline.points = PackedVector2Array([
        points[0],
        points[1],
        points[2],
        points[3],
        points[0]
    ])
    outline.width = 2.0
    outline.default_color = outline_color
    outline.z_index = 3
    outline.joint_mode = Line2D.LINE_JOINT_ROUND
    var top_highlight := Line2D.new()
    top_highlight.name = "TopHighlight"
    top_highlight.points = PackedVector2Array([points[0],points[1]])
    top_highlight.width = 2.0
    top_highlight.default_color = highlight_color
    top_highlight.z_index = 4
    add_child(top_highlight)
