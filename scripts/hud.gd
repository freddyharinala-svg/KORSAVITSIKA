extends CanvasLayer
## Tableau de bord du sprint : temps, secteur, progression, vitesse, élan et classement.

const BG := Color(0.025, 0.065, 0.12, 0.88)
const GOLD := Color("#ffc078")
const MINT := Color("#80d9cf")
const WHITE := Color("#edf2fa")
const MUTED := Color("#a3b4ca")

var _root: Control
var _time: Label
var _rank: Label
var _stats: Label
var _sector: Label
var _remaining: Label
var _progress: ProgressBar
var _speed: Label
var _momentum: ProgressBar
var _board: VBoxContainer
var _rows: Array[Label] = []
var _msg: Label
var _silhouette := false
var _board_t := 0.0
var _track: Node
var _position := 1
var _total := 1


func _ready() -> void:
	layer = 5
	_track = get_tree().get_first_node_in_group("downhill_track")
	_root = Control.new()
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var left := _panel(Control.PRESET_TOP_LEFT, Vector4(20, 18, 285, 140))
	_rank = _label(left, "POSITION", 21, GOLD)
	_time = _label(left, "00:00.000", 31)
	_stats = _label(left, "", 16, MUTED)
	var ranking := _panel(Control.PRESET_TOP_LEFT, Vector4(20, 152, 250, 378))
	_label(ranking, "CLASSEMENT", 15, MUTED)
	_board = ranking
	for i in 8:
		var row := _label(_board, "", 18)
		row.visible = false
		_rows.append(row)

	var center := _panel(Control.PRESET_CENTER_TOP, Vector4(-240, 18, 240, 124))
	_sector = _label(center, "HAUTES TERRASSES", 19, MINT)
	_sector.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress = _bar(center, 1.0, MINT, 11)
	_remaining = _label(center, "", 16, MUTED)
	_remaining.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var right := _panel(Control.PRESET_TOP_RIGHT, Vector4(-350, 18, -110, 140))
	_label(right, "VITESSE", 14, MUTED)
	_speed = _label(right, "0 km/h", 31, GOLD)
	_label(right, "ÉLAN DE DESCENTE", 14, MUTED)
	_momentum = _bar(right, 340.0, GOLD, 9)

	_msg = Label.new()
	_root.add_child(_msg)
	_msg.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_msg.offset_left = -340
	_msg.offset_right = 340
	_msg.offset_top = -110
	_msg.offset_bottom = 80
	_msg.add_theme_font_size_override("font_size", 42)
	_msg.add_theme_color_override("font_color", WHITE)
	_msg.add_theme_color_override("font_outline_color", Color("#152135"))
	_msg.add_theme_constant_override("outline_size", 9)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _panel(anchor: int, bounds: Vector4) -> VBoxContainer:
	var panel := PanelContainer.new()
	_root.add_child(panel)
	panel.set_anchors_and_offsets_preset(anchor)
	panel.offset_left = bounds.x
	panel.offset_top = bounds.y
	panel.offset_right = bounds.z
	panel.offset_bottom = bounds.w
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = BG
	style.border_color = Color(0.35, 0.49, 0.65, 0.32)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)
	return box


func _label(parent: Control, caption: String, font_size: int, color := WHITE) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _bar(parent: Control, maximum: float, color: Color, height: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = maximum
	bar.step = 0.0
	bar.show_percentage = false
	bar.custom_minimum_size.y = height
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#26374a")
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	parent.add_child(bar)
	return bar


func _process(delta: float) -> void:
	var p := get_tree().get_first_node_in_group("local_player")
	if not p:
		return
	_time.text = _fmt(p.race_t)
	_stats.text = "Pièces %d · Flow %d · Score %d" % [p.coins, p.flow, p.score]
	_speed.text = "%d km/h" % roundi(p.speed_kmh())
	_momentum.value = p.downhill_momentum
	if _track:
		var x: float = p.global_position.x
		_sector.text = _track.sector_name(x).to_upper()
		_progress.value = _track.progress_at(x)
		_remaining.text = "%d %%  ·  %d m avant l'arrivée" % [roundi(_progress.value * 100), _track.remaining_m(x)]
	else:
		_sector.text = "PARCOURS"
		_remaining.text = ""
	_board_t -= delta
	if _board_t <= 0.0:
		_board_t = 0.15
		_update_board()
	var race := get_tree().get_first_node_in_group("race")
	if p.finished:
		_msg.text = "ARRIVÉE !\n%d / %d  ·  %s\nPointe : %d km/h" % [
			_position, _total, _fmt(p.finish_time), roundi(p.top_speed_kmh)]
	elif race:
		_msg.text = race.start_text()
	else:
		_msg.text = ""


func _update_board() -> void:
	var racers := get_tree().get_nodes_in_group("racer")
	racers.sort_custom(func(a, b):
		var fa: bool = a.finish_time >= 0.0
		var fb: bool = b.finish_time >= 0.0
		if fa != fb:
			return fa
		if fa:
			return a.finish_time < b.finish_time
		return a.global_position.x > b.global_position.x)
	_total = racers.size()
	for i in _rows.size():
		var row := _rows[i]
		row.visible = i < racers.size()
		if not row.visible:
			continue
		var r = racers[i]
		row.text = "%d  %s%s" % [i + 1, r.racer_name, "  " + _fmt(r.finish_time) if r.finished else ""]
		row.add_theme_color_override("font_color", WHITE if r.is_in_group("local_player") else r.racer_color.lightened(0.22))
		if r.is_in_group("local_player"):
			_position = i + 1
	_rank.text = "POSITION  %d / %d" % [_position, _total]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		_silhouette = not _silhouette
		var p := get_tree().get_first_node_in_group("local_player")
		if p:
			p.get_node("Body").set_silhouette(_silhouette)


func _fmt(t: float) -> String:
	return "%02d:%06.3f" % [int(maxf(t, 0.0) / 60.0), fmod(maxf(t, 0.0), 60.0)]
