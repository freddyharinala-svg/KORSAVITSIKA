extends CanvasLayer
## Bouton menu (en haut à droite) et écran de pause : Reprendre, Recommencer, Menu principal, Quitter.

const Ui := preload("res://scripts/menu_ui.gd")

var _panel: Control
var _open_btn: Button


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_open_btn = Ui.button("☰", Vector2(76, 76))
	_open_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_open_btn.offset_left = -100.0
	_open_btn.offset_right = -24.0
	_open_btn.offset_top = 14.0
	_open_btn.offset_bottom = 90.0
	_open_btn.focus_mode = Control.FOCUS_NONE
	_open_btn.pressed.connect(_toggle)
	add_child(_open_btn)

	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.visible = false
	add_child(_panel)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.08, 0.72)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 16)
	_panel.add_child(box)
	var t := Ui.title("PAUSE", 72)
	t.add_theme_color_override("font_color", Color(1.0, 0.72, 0.3))
	box.add_child(t)
	_add(box, "REPRENDRE", _toggle)
	_add(box, "RECOMMENCER", func():
		get_tree().paused = false
		get_tree().reload_current_scene())
	_add(box, "MENU PRINCIPAL", func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	_add(box, "QUITTER", func(): get_tree().quit())


func _add(box: VBoxContainer, text: String, cb: Callable) -> void:
	var b := Ui.button(text)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(cb)
	box.add_child(b)


func _toggle() -> void:
	var on := not get_tree().paused
	get_tree().paused = on
	_panel.visible = on
	_open_btn.visible = not on
	if on:
		(_panel.get_child(1).get_child(1) as Button).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle()
		get_viewport().set_input_as_handled()
