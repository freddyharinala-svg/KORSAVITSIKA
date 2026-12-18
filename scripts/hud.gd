extends CanvasLayer
## Chrono de course, pièces, classement en direct, compte à rebours et arrivée.

var _info: Label
var _msg: Label
var _board: RichTextLabel
var _silhouette := false
var _board_t := 0.0


func _ready() -> void:
	layer = 5
	_info = Label.new()
	_info.position = Vector2(24.0, 12.0)
	_info.add_theme_font_size_override("font_size", 26)
	add_child(_info)
	_board = RichTextLabel.new()
	_board.bbcode_enabled = true
	_board.fit_content = true
	_board.scroll_active = false
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.position = Vector2(24.0, 52.0)
	_board.custom_minimum_size = Vector2(220.0, 0.0)
	_board.add_theme_font_size_override("normal_font_size", 18)
	_board.add_theme_font_size_override("bold_font_size", 18)
	add_child(_board)
	_msg = Label.new()
	_msg.add_theme_font_size_override("font_size", 72)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_msg)


func _process(delta: float) -> void:
	var p := get_tree().get_first_node_in_group("local_player")
	if p == null:
		return
	_info.text = "%s    Pièces : %d    Élan x%d    Score : %d" % [_fmt(p.race_t), p.coins, p.flow, p.score]
	var s := get_viewport().get_visible_rect().size
	_msg.size = Vector2(s.x, 100.0)
	_msg.position = Vector2(0.0, s.y * 0.3)
	var race := get_tree().get_first_node_in_group("race")
	var txt := ""
	if p.finished:
		txt = "ARRIVÉE !  %s" % _fmt(p.finish_time)
	elif race:
		txt = race.start_text()
	_msg.text = txt
	_board_t -= delta
	if _board_t <= 0.0:
		_board_t = 0.2
		_update_board()


func _update_board() -> void:
	var racers := get_tree().get_nodes_in_group("racer")
	racers.sort_custom(func(a, b):
		var fa: bool = a.finish_time >= 0.0
		var fb: bool = b.finish_time >= 0.0
		if fa != fb:
			return fa
		if fa:
			return a.finish_time < b.finish_time
		return a.position.x > b.position.x)
	var text := ""
	var rank := 1
	for r in racers:
		var hex: String = r.racer_color.to_html(false)
		var line := "[color=#%s]●[/color] %d  %s" % [hex, rank, r.racer_name]
		if r.finish_time >= 0.0:
			line += "  %s" % _fmt(r.finish_time)
		if r.is_in_group("local_player"):
			line = "[b]%s[/b]" % line
		text += line + "\n"
		rank += 1
	_board.text = text


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		_silhouette = not _silhouette
		var p := get_tree().get_first_node_in_group("local_player")
		if p:
			p.get_node("Body").set_silhouette(_silhouette)
		RenderingServer.set_default_clear_color(Color(0.95, 0.55, 0.3) if _silhouette else Color(0.03, 0.03, 0.12))


func _fmt(t: float) -> String:
	return "%02d:%06.3f" % [int(t / 60.0), fmod(t, 60.0)]
