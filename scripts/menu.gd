extends Control
## Écran de menu principal : titre, Jouer, Quitter.

const Ui := preload("res://scripts/menu_ui.gd")


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	add_child(box)
	var t := Ui.title("KORSAVITSIKA", 96)
	t.add_theme_color_override("font_color", Color(1.0, 0.72, 0.3))
	box.add_child(t)
	var sub := Ui.title("Du Rova aux ruelles basses · Parkour en descente", 26)
	sub.add_theme_constant_override("outline_size", 6)
	box.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 40)
	box.add_child(gap)
	var play := Ui.button("COURSE SOLO")
	play.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	box.add_child(play)
	var note := Ui.title("1 joueur · 7 adversaires IA", 20)
	note.add_theme_constant_override("outline_size", 3)
	box.add_child(note)
	var quit := Ui.button("QUITTER")
	quit.pressed.connect(func(): get_tree().quit())
	box.add_child(quit)
	for b in [play, quit]:
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.grab_focus()
