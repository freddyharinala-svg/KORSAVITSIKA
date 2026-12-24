extends CanvasLayer
## Commandes tactiles Android : la main gauche gère la vitesse, la droite le parkour.

var _buttons := {}


func _ready() -> void:
	layer = 10
	if not (DisplayServer.is_touchscreen_available() or "touch" in OS.get_cmdline_user_args()):
		visible = false
		return
	_buttons["jump"] = _make("jump", "SAUT", 72.0, Color("#ffc078"))
	_buttons["slide"] = _make("slide", "GLISSE", 58.0, Color("#80d9cf"))
	_buttons["trick"] = _make("trick", "FIGURE", 48.0, Color("#8caeff"))
	_buttons["slower"] = _make("slower", "FREIN", 54.0, Color("#ffab70"))
	_buttons["faster"] = _make("faster", "SPRINT", 61.0, Color("#80d9cf"))
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var s := get_viewport().get_visible_rect().size
	var factor := clampf(minf(s.x / 1280.0, s.y / 720.0), 0.65, 1.15)
	for b: TouchScreenButton in _buttons.values():
		b.scale = Vector2.ONE * factor
	_buttons["jump"].position = Vector2(s.x - 103.0 * factor, s.y - 106.0 * factor)
	_buttons["trick"].position = Vector2(s.x - 103.0 * factor, s.y - 253.0 * factor)
	_buttons["slide"].position = Vector2(s.x - 256.0 * factor, s.y - 84.0 * factor)
	_buttons["slower"].position = Vector2(82.0 * factor, s.y - 82.0 * factor)
	_buttons["faster"].position = Vector2(220.0 * factor, s.y - 82.0 * factor)


func _make(action: String, caption: String, radius: float, accent: Color) -> TouchScreenButton:
	var b := TouchScreenButton.new()
	b.action = action
	var circle := CircleShape2D.new()
	circle.radius = radius
	b.shape = circle
	var pts := PackedVector2Array()
	for i in 48:
		pts.append(Vector2.from_angle(TAU * i / 48.0) * radius)
	var disc := Polygon2D.new()
	disc.color = Color(0.035, 0.07, 0.13, 0.76)
	disc.polygon = pts
	b.add_child(disc)
	var outline := Line2D.new()
	outline.points = pts
	outline.closed = true
	outline.width = 2.5
	outline.default_color = accent
	b.add_child(outline)
	var lbl := Label.new()
	lbl.text = caption
	lbl.position = Vector2(-radius, -14.0)
	lbl.size = Vector2(radius * 2.0, 28.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 19)
	lbl.add_theme_color_override("font_color", accent)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(lbl)
	b.pressed.connect(func(): disc.color = Color(accent.r, accent.g, accent.b, 0.42))
	b.released.connect(func(): disc.color = Color(0.035, 0.07, 0.13, 0.76))
	add_child(b)
	return b
