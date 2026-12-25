extends Area2D
@export var speed: float = 900.0
var direction: Vector2 = Vector2.RIGHT
func _ready() -> void:
	body_entered.connect(_on_body_entered)
func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
	rotation = direction.angle()
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("zombies"):
		body.take_damage()
	queue_free()
