extends Node3D

const MAIN_MENU_SCENE: PackedScene = preload("res://scenes/main_menu.tscn")

@onready var player: CharacterBody3D = $Player
@onready var target_dummy: StaticBody3D = $TargetDummy
@onready var camera: Camera3D = $Camera3D

var _health_label: Label
var _dummy_label: Label
var _status_label: Label

func _ready() -> void:
	player.health_changed.connect(_on_player_health_changed)
	player.shield_changed.connect(_on_player_shield_changed)
	player.died.connect(_on_player_died)
	target_dummy.health_changed.connect(_on_dummy_health_changed)
	_build_hud()

	var player_name: String = str(get_tree().get_meta("player_name", "Player"))
	_status_label.text = "%s  ·  WASD/화살표 또는 터치패드 · 클릭/터치 공격" % player_name
	_on_player_health_changed(player.health, player.maximum_health)
	_on_player_shield_changed(player.shield, player.starting_shield)
	_on_dummy_health_changed(target_dummy.health, target_dummy.maximum_health)

func _process(delta: float) -> void:
	var desired_position := player.global_position + Vector3(0, 22, 15)
	camera.global_position = camera.global_position.lerp(desired_position, 1.0 - exp(-4.0 * delta))
	camera.look_at(player.global_position + Vector3(0, 0.8, 0), Vector3.UP)

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(root)

	var info := VBoxContainer.new()
	info.position = Vector2(24, 20)
	info.add_theme_constant_override("separation", 4)
	root.add_child(info)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 18)
	info.add_child(_status_label)

	_health_label = Label.new()
	_health_label.add_theme_font_size_override("font_size", 20)
	info.add_child(_health_label)

	_dummy_label = Label.new()
	_dummy_label.add_theme_font_size_override("font_size", 18)
	info.add_child(_dummy_label)

	var menu_button := Button.new()
	menu_button.text = "메뉴"
	menu_button.custom_minimum_size = Vector2(112, 48)
	menu_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_button.position = Vector2(-136, 20)
	root.add_child(menu_button)
	menu_button.pressed.connect(_return_to_menu)

	_build_touch_pad(root)
	_build_fire_button(root)

func _build_touch_pad(root: Control) -> void:
	var pad := GridContainer.new()
	pad.columns = 3
	pad.add_theme_constant_override("h_separation", 4)
	pad.add_theme_constant_override("v_separation", 4)
	pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	pad.position = Vector2(24, -202)
	root.add_child(pad)

	_add_empty_pad_cell(pad)
	_add_move_button(pad, "↑", Vector2(0, -1))
	_add_empty_pad_cell(pad)
	_add_move_button(pad, "←", Vector2(-1, 0))
	_add_empty_pad_cell(pad)
	_add_move_button(pad, "→", Vector2(1, 0))
	_add_empty_pad_cell(pad)
	_add_move_button(pad, "↓", Vector2(0, 1))
	_add_empty_pad_cell(pad)

func _add_empty_pad_cell(pad: GridContainer) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(58, 54)
	pad.add_child(spacer)

func _add_move_button(pad: GridContainer, caption: String, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(58, 54)
	button.button_down.connect(player.set_touch_direction.bind(direction, true))
	button.button_up.connect(player.set_touch_direction.bind(direction, false))
	pad.add_child(button)

func _build_fire_button(root: Control) -> void:
	var button := Button.new()
	button.text = "공격"
	button.custom_minimum_size = Vector2(118, 92)
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	button.position = Vector2(-142, -116)
	root.add_child(button)
	button.pressed.connect(player.fire_forward)

func _on_player_health_changed(current: float, maximum: float) -> void:
	if _health_label != null:
		_health_label.text = "HP: %d / %d" % [roundi(current), roundi(maximum)]

func _on_player_shield_changed(current: float, maximum: float) -> void:
	if _health_label != null:
		_health_label.text += "    Shield: %d / %d" % [roundi(current), roundi(maximum)]

func _on_dummy_health_changed(current: float, maximum: float) -> void:
	if _dummy_label != null:
		_dummy_label.text = "Target: %d / %d" % [roundi(current), roundi(maximum)]

func _on_player_died() -> void:
	_status_label.text = "전투 불능 · 메뉴를 눌러 돌아가세요"

func _return_to_menu() -> void:
	get_tree().change_scene_to_packed(MAIN_MENU_SCENE)
