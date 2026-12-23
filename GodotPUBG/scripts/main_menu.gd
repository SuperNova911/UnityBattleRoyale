extends Control

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color("#091321")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 0)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "HIDDEN 100"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Godot migration · offline test"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)

	var name_label := Label.new()
	name_label.text = "플레이어 이름"
	layout.add_child(name_label)

	var name_input := LineEdit.new()
	name_input.name = "PlayerNameInput"
	name_input.placeholder_text = "Player"
	name_input.text = "Player"
	name_input.max_length = 24
	name_input.custom_minimum_size = Vector2(0, 48)
	layout.add_child(name_input)

	var start_button := Button.new()
	start_button.text = "로컬 테스트 시작"
	start_button.custom_minimum_size = Vector2(0, 54)
	start_button.pressed.connect(_start_arena.bind(name_input))
	layout.add_child(start_button)

	var quit_button := Button.new()
	quit_button.text = "종료"
	quit_button.custom_minimum_size = Vector2(0, 48)
	quit_button.pressed.connect(_quit_game)
	layout.add_child(quit_button)

	var note := Label.new()
	note.text = "온라인 matchmaking과 원본 map/assets는 아직 port 중입니다."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(note)

func _start_arena(name_input: LineEdit) -> void:
	var player_name := name_input.text.strip_edges()
	if player_name.is_empty():
		player_name = "Player"
	get_tree().set_meta("player_name", player_name)
	get_tree().change_scene_to_packed(ARENA_SCENE)

func _quit_game() -> void:
	get_tree().quit()
