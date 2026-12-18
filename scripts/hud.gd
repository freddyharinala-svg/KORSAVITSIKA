extends CanvasLayer
## Chrono, pièces et message d'arrivée.

var _time := 0.0
var _info: Label
var _msg: Label
var _silhouette := false


func _ready() -> void:
	layer = 5
	_info = Label.new()
	_info.position = Vector2(24.0, 16.0)
	_info.add_theme_font_size_override("font_size", 28)
	add_child(_info)
	_msg = Label.new()
	_msg.add_theme_font_size_override("font_size", 56)
	_msg.visible = false
	_msg.position = Vector2(420.0, 280.0)
	add_child(_msg)


func _process(delta: float) -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p == null:
		return
	if p.finished:
		_msg.text = "ARRIVÉE ! %s" % _fmt(_time)
		_msg.visible = true
	else:
		_time += delta
		_msg.visible = false
	_info.text = "%s    Pièces : %d    Élan x%d    Score : %d" % [_fmt(_time), p.coins, p.flow, p.score]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		_silhouette = not _silhouette
		var p := get_tree().get_first_node_in_group("player")
		if p:
			p.get_node("Body").set_silhouette(_silhouette)
		RenderingServer.set_default_clear_color(Color(0.95, 0.55, 0.3) if _silhouette else Color(0.07, 0.05, 0.16))


func _fmt(t: float) -> String:
	return "%02d:%06.3f" % [int(t / 60.0), fmod(t, 60.0)]
