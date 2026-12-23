extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal shield_changed(current: float, maximum: float)
signal died

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectile.tscn")

@export var maximum_health: float = 100.0
@export var starting_shield: float = 0.0
@export var movement_speed: float = 5.0
@export var movement_speed_multiplier: float = 1.0
@export var projectile_damage: float = 25.0
@export var projectile_speed: float = 28.0
@export var attack_cooldown: float = 0.28

var health: float = 100.0
var shield: float = 0.0
var _touch_directions: Dictionary = {}
var _touch_axis := Vector2.ZERO
var _fire_cooldown_remaining := 0.0
var _is_dead := false

@onready var muzzle: Marker3D = $Muzzle

func _ready() -> void:
	_install_default_actions()
	health = maximum_health
	shield = starting_shield
	health_changed.emit(health, maximum_health)
	shield_changed.emit(shield, maxf(starting_shield, shield))

func _physics_process(delta: float) -> void:
	if _is_dead:
		velocity = Vector3.ZERO
		return

	_fire_cooldown_remaining = maxf(_fire_cooldown_remaining - delta, 0.0)
	var input_axis := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	input_axis = (input_axis + _touch_axis).limit_length(1.0)
	var direction := Vector3(input_axis.x, 0.0, input_axis.y)

	velocity.x = direction.x * movement_speed * movement_speed_multiplier
	velocity.z = direction.z * movement_speed * movement_speed_multiplier
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = minf(velocity.y, 0.0)

	move_and_slide()
	if direction.length_squared() > 0.001:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(12.0 * delta, 1.0))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_fire_toward_screen_position(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_fire_toward_screen_position(event.position)

func set_touch_direction(direction: Vector2, pressed: bool) -> void:
	var normalized_direction := direction.normalized()
	if pressed:
		_touch_directions[normalized_direction] = true
	else:
		_touch_directions.erase(normalized_direction)

	_touch_axis = Vector2.ZERO
	for held_direction in _touch_directions.keys():
		_touch_axis += Vector2(held_direction)
	_touch_axis = _touch_axis.limit_length(1.0)

func fire_forward() -> void:
	_fire_projectile(-global_transform.basis.z)

func apply_damage(amount: float, ignore_shield: bool = false) -> void:
	if _is_dead or amount <= 0.0:
		return

	var remaining_damage := amount
	if not ignore_shield:
		var absorbed := minf(shield, remaining_damage)
		shield -= absorbed
		remaining_damage -= absorbed
		shield_changed.emit(shield, maxf(starting_shield, shield))

	health = clampf(health - remaining_damage, 0.0, maximum_health)
	health_changed.emit(health, maximum_health)
	if health <= 0.0:
		_is_dead = true
		died.emit()

func _fire_toward_screen_position(screen_position: Vector2) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		fire_forward()
		return

	var ray_origin := camera.project_ray_origin(screen_position)
	var ray_direction := camera.project_ray_normal(screen_position)
	var aim_plane := Plane(Vector3.UP, global_position.y + 1.0)
	var aim_point = aim_plane.intersects_ray(ray_origin, ray_direction)
	if aim_point == null:
		fire_forward()
		return

	var direction: Vector3 = Vector3(aim_point) - muzzle.global_position
	direction.y = 0.0
	_fire_projectile(direction)

func _fire_projectile(direction: Vector3) -> void:
	if _is_dead or _fire_cooldown_remaining > 0.0 or direction.length_squared() < 0.001:
		return

	_fire_cooldown_remaining = attack_cooldown
	direction = direction.normalized()
	var projectile := PROJECTILE_SCENE.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.launch(muzzle.global_position, direction, self, projectile_speed, projectile_damage)
	var target_yaw := atan2(-direction.x, -direction.z)
	rotation.y = target_yaw

func _install_default_actions() -> void:
	var action_keys := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN]
	}
	for action_name in action_keys.keys():
		if InputMap.has_action(action_name):
			continue
		InputMap.add_action(action_name)
		for key_code in action_keys[action_name]:
			var event := InputEventKey.new()
			event.physical_keycode = key_code
			InputMap.action_add_event(action_name, event)
