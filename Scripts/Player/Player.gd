extends CharacterBody2D
@export var move_speed: float = 220.0
const BULLET_SCENE = preload("res://Scenes/Items/Bullet/Bullet.tscn")
const START_AMMO: int = 30
const MAX_AMMO: int = 120
var ammo: int = START_AMMO
@onready var aim_pivot: Node2D = $AimPivot
@onready var legs: Node2D = $Legs
@onready var camera: Camera2D = $Camera2D
var ammo_label: Label
func _ready() -> void:
	camera.enabled = true
	add_to_group("player")
	setup_ammo_ui()
func _physics_process(_delta: float) -> void:
	move_player()
	aim_at_mouse()
	update_legs()
	handle_shooting()
func move_player() -> void:
	var direction := Input.get_vector("move_left","move_right","move_up","move_down")
	velocity = direction * move_speed
	move_and_slide()
func aim_at_mouse() -> void:
	var direction := get_global_mouse_position() - global_position
	var aim_angle := direction.angle()
	aim_pivot.rotation = aim_angle
	legs.rotation = aim_angle
func update_legs() -> void:
	legs.walk_amount = clamp(velocity.length() / move_speed,0.0,1.0)
func handle_shooting() -> void:
	if Input.is_action_just_pressed("shoot"):
		shoot()
func shoot() -> void:
	if ammo <= 0:return
	ammo -= 1
	update_ammo_ui()
	var bullet = BULLET_SCENE.instantiate()
	get_tree().current_scene.add_child(bullet)
	var direction := aim_pivot.global_transform.x.normalized()
	var spawn_position := aim_pivot.global_position + direction * 34.0
	bullet.global_position = spawn_position
	bullet.set_direction(direction)
func add_ammo(amount: int) -> void:
	var old_ammo := ammo
	ammo = mini(ammo + amount, MAX_AMMO)
	if ammo != old_ammo:
		update_ammo_ui()
func setup_ammo_ui() -> void:
	var ui := CanvasLayer.new()
	ui.name = "AmmoUI"
	add_child(ui)
	ammo_label = Label.new()
	ammo_label.position = Vector2(20, 55)
	ammo_label.add_theme_font_size_override("font_size", 26)
	ammo_label.add_theme_color_override("font_color", Color.WHITE)
	ui.add_child(ammo_label)
	update_ammo_ui()
func update_ammo_ui() -> void:
	if ammo_label != null:
		ammo_label.text = "AMMO: %d / %d" % [ammo, MAX_AMMO]
