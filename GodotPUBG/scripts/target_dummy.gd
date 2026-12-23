extends StaticBody3D

signal health_changed(current: float, maximum: float)

@export var maximum_health: float = 100.0
var health: float = 100.0
var _resetting := false

func _ready() -> void:
	health = maximum_health

func apply_damage(amount: float) -> void:
	if amount <= 0.0 or _resetting:
		return
	health = clampf(health - amount, 0.0, maximum_health)
	health_changed.emit(health, maximum_health)
	if health <= 0.0:
		_reset_after_delay()

func _reset_after_delay() -> void:
	_resetting = true
	await get_tree().create_timer(2.0).timeout
	health = maximum_health
	_resetting = false
	health_changed.emit(health, maximum_health)
