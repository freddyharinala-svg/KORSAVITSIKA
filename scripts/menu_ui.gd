extends RefCounted
## Éléments d'interface communs aux menus (boutons gros et lisibles, adaptés au tactile).


static func button(text: String, min_size := Vector2(360, 76)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", 30)
	b.focus_mode = Control.FOCUS_ALL
	var normal := _box(Color(0.12, 0.1, 0.22, 0.88), Color(1.0, 0.6, 0.2, 0.7))
	var hover := _box(Color(0.22, 0.16, 0.34, 0.95), Color(1.0, 0.75, 0.3, 1.0))
	var pressed := _box(Color(1.0, 0.55, 0.15, 0.95), Color(1.0, 0.85, 0.5, 1.0))
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	return b


static func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	return s


static func title(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.12))
	l.add_theme_constant_override("outline_size", 10)
	return l
