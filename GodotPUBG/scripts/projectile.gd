extends Area3D

var direction := Vector3.FORWARD
var speed := 28.0
var damage := 25.0
var owner_body: Node3D
var _remaining_lifetime := 2.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func launch(start_position: Vector3, shot_direction: Vector3, firing_owner: Node3D, shot_speed: float, shot_damage: float) -> void:
	global_position = start_position
	direction = shot_direction.normalized()
	owner_body = firing_owner
	speed = shot_speed
	damage = shot_damage
	look_at(global_position + direction, Vector3.UP)

func _physics_process(delta: float) -> void:
	_remaining_lifetime -= delta
	if _remaining_lifetime <= 0.0:
		queue_free()
		return
	global_position += direction * speed * delta

func _on_body_entered(body: Node3D) -> void:
	if body == owner_body:
		return
	if body.has_method("apply_damage"):
		body.apply_damage(damage)
	queue_free()
