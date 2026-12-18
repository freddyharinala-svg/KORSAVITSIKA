extends CanvasLayer
## Commandes tactiles (Android). Visibles sur écran tactile, ou avec « -- touch » en ligne de commande.

var _buttons := {}


func _ready() -> void:
	layer = 10
	if not (DisplayServer.is_touchscreen_available() or "touch" in OS.get_cmdline_user_args()):
		visible = false
		return
	_buttons["jump"] = _make("jump", "SAUT", 80.0)
	_buttons["slide"] = _make("slide", "GLISSE", 60.0)
	_buttons["trick"] = _make("trick", "FIGURE", 55.0)
	_buttons["slower"] = _make("slower", "-", 55.0)
	_buttons["faster"] = _make("faster", "+", 55.0)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var s := get_viewport().get_visible_rect().size
	_buttons["jump"].position = Vector2(s.x - 120.0, s.y - 130.0)
	_buttons["trick"].position = Vector2(s.x - 120.0, s.y - 290.0)
	_buttons["slide"].position = Vector2(s.x - 290.0, s.y - 90.0)
	_buttons["slower"].position = Vector2(100.0, s.y - 90.0)
	_buttons["faster"].position = Vector2(240.0, s.y - 90.0)


func _make(action: String, text: String, radius: float) -> TouchScreenButton:
	var b := TouchScreenButton.new()
	b.action = action
	var circle := CircleShape2D.new()
	circle.radius = radius
	b.shape = circle
	var pts := PackedVector2Array()
	for i in 32:
		pts.append(Vector2.from_angle(TAU * i / 32.0) * radius)
	var disc := Polygon2D.new()
	disc.color = Color(1, 1, 1, 0.25)
	disc.polygon = pts
	b.add_child(disc)
	var lbl := Label.new()
	lbl.text = text
	lbl.position = Vector2(-radius, -12.0)
	lbl.size = Vector2(radius * 2.0, 24.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(lbl)
	add_child(b)
	return b
