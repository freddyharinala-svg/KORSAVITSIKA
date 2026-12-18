extends Node2D
## Dessin procédural d'une couche de décor. `kind` : stars, palace, town, near.

@export var kind := "palace"
@export var period := 3200.0

const WARM := Color(1.0, 0.72, 0.3)
const WARM_DIM := Color(0.95, 0.55, 0.2)

var _rng := RandomNumberGenerator.new()


func _draw() -> void:
	_rng.seed = 7
	match kind:
		"stars":
			_stars()
		"palace":
			_palace()
		"town":
			_town()
		"near":
			_near()


func _hill(x: float, base: float, amp: float) -> float:
	var a := TAU * x / period
	return base + amp * sin(a + 0.6) + amp * 0.4 * sin(2.0 * a + 1.3)


func _stars() -> void:
	var s := get_viewport_rect().size
	for i in 140:
		var p := Vector2(_rng.randf() * s.x, _rng.randf() * s.y * 0.6)
		var a := 0.3 + _rng.randf() * 0.6
		draw_circle(p, 0.8 + _rng.randf() * 1.2, Color(1, 1, 1, a))


func _poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)


func _window(x: float, y: float, w: float, h: float, lit: bool) -> void:
	if lit:
		var c := WARM if _rng.randf() > 0.3 else WARM_DIM
		draw_rect(Rect2(x - 2.0, y - 2.0, w + 4.0, h + 4.0), Color(c.r, c.g, c.b, 0.15))
		draw_rect(Rect2(x, y, w, h), c)
	else:
		draw_rect(Rect2(x, y, w, h), Color(0.1, 0.08, 0.17))


func _jacaranda(x: float, ground: float, s: float) -> void:
	draw_rect(Rect2(x - 3.0 * s, ground - 40.0 * s, 6.0 * s, 40.0 * s), Color(0.08, 0.06, 0.12))
	for i in 7:
		var off := Vector2(_rng.randf_range(-26.0, 26.0), _rng.randf_range(-24.0, 8.0)) * s
		var c := Color(0.4 + _rng.randf() * 0.15, 0.2 + _rng.randf() * 0.1, 0.58 + _rng.randf() * 0.15)
		draw_circle(Vector2(x, ground - 56.0 * s) + off, (16.0 + _rng.randf() * 8.0) * s, c)


func _palace() -> void:
	# Colline.
	var pts := PackedVector2Array()
	var x := 0.0
	while x <= period:
		pts.append(Vector2(x, _hill(x, -150.0, 70.0)))
		x += 40.0
	pts.append(Vector2(period, 420.0))
	pts.append(Vector2(0.0, 420.0))
	draw_colored_polygon(pts, Color(0.12, 0.08, 0.22))
	# Jacarandas sur la pente.
	for i in 14:
		var tx := 60.0 + i * (period / 14.0) + _rng.randf_range(-40.0, 40.0)
		if absf(tx - 700.0) > 330.0:
			_jacaranda(tx, _hill(tx, -150.0, 70.0) + 6.0, 0.8 + _rng.randf() * 0.4)
	# Le Rova.
	var px := 700.0
	var py := _hill(px, -150.0, 70.0) + 4.0
	draw_circle(Vector2(px, py - 140.0), 240.0, Color(1.0, 0.7, 0.3, 0.025))
	draw_circle(Vector2(px, py - 140.0), 150.0, Color(1.0, 0.7, 0.3, 0.03))
	var wall := Color(0.2, 0.16, 0.3)
	var main := Color(0.25, 0.19, 0.35)
	var roof := Color(0.33, 0.14, 0.22)
	draw_rect(Rect2(px - 280.0, py - 50.0, 560.0, 50.0), wall)
	var cx := px - 280.0
	while cx < px + 280.0:
		draw_rect(Rect2(cx, py - 58.0, 14.0, 8.0), wall)
		cx += 28.0
	draw_rect(Rect2(px - 150.0, py - 170.0, 300.0, 120.0), main)
	for r in 2:
		for c in 8:
			_window(px - 138.0 + c * 36.0, py - 150.0 + r * 46.0, 14.0, 24.0, _rng.randf() > 0.25)
	# Tour centrale.
	draw_rect(Rect2(px - 35.0, py - 260.0, 70.0, 100.0), main)
	_poly([Vector2(px - 46.0, py - 260.0), Vector2(px + 46.0, py - 260.0), Vector2(px, py - 335.0)], roof)
	_window(px - 7.0, py - 240.0, 14.0, 26.0, true)
	# Tours d'angle et tourelles.
	for sx in [-150.0, 150.0]:
		draw_rect(Rect2(px + sx - 28.0, py - 230.0, 56.0, 180.0), main)
		_poly([Vector2(px + sx - 38.0, py - 230.0), Vector2(px + sx + 38.0, py - 230.0), Vector2(px + sx, py - 300.0)], roof)
		_window(px + sx - 6.0, py - 205.0, 12.0, 22.0, true)
		_window(px + sx - 6.0, py - 150.0, 12.0, 22.0, _rng.randf() > 0.3)
	for sx in [-80.0, 80.0]:
		draw_rect(Rect2(px + sx - 18.0, py - 205.0, 36.0, 40.0), main)
		_poly([Vector2(px + sx - 24.0, py - 205.0), Vector2(px + sx + 24.0, py - 205.0), Vector2(px + sx, py - 250.0)], roof)
	# Drapeau.
	draw_line(Vector2(px, py - 335.0), Vector2(px, py - 385.0), Color(0.7, 0.7, 0.7), 2.0)
	draw_rect(Rect2(px, py - 385.0, 10.0, 22.0), Color(1, 1, 1))
	draw_rect(Rect2(px + 10.0, py - 385.0, 28.0, 11.0), Color(0.85, 0.1, 0.15))
	draw_rect(Rect2(px + 10.0, py - 374.0, 28.0, 11.0), Color(0.1, 0.6, 0.25))


func _town() -> void:
	var line := PackedVector2Array()
	var x := 0.0
	while x <= period:
		line.append(Vector2(x, _hill(x, -35.0, 38.0)))
		x += 40.0
	var fill := line.duplicate()
	fill.append(Vector2(period, 420.0))
	fill.append(Vector2(0.0, 420.0))
	draw_colored_polygon(fill, Color(0.09, 0.06, 0.17))
	x = 0.0
	while x < period:
		var w := _rng.randf_range(62.0, 110.0)
		var h := _rng.randf_range(48.0, 96.0)
		var base := _hill(x + w * 0.5, -35.0, 38.0) + 6.0
		var tone := _rng.randf_range(0.0, 0.05)
		var body := Color(0.12 + tone, 0.09 + tone, 0.21 + tone)
		draw_rect(Rect2(x, base - h, w, h), body)
		if _rng.randf() > 0.4:
			_poly([Vector2(x - 6.0, base - h), Vector2(x + w + 6.0, base - h), Vector2(x + w * 0.5, base - h - 26.0)], Color(0.24, 0.1, 0.18))
		else:
			draw_rect(Rect2(x - 3.0, base - h - 5.0, w + 6.0, 5.0), Color(0.2, 0.14, 0.28))
		var cols := int(w / 28.0)
		for c in cols:
			for r in int(h / 36.0):
				if _rng.randf() > 0.35:
					_window(x + 8.0 + c * 28.0, base - h + 8.0 + r * 36.0, 12.0, 16.0, true)
		x += w + _rng.randf_range(4.0, 22.0)
		if _rng.randf() > 0.7:
			_jacaranda(x + 18.0, _hill(x + 18.0, -35.0, 38.0) + 8.0, 0.9 + _rng.randf() * 0.5)
			x += 50.0


func _near() -> void:
	# Immeubles de la rue.
	var x := 0.0
	while x < period:
		var w := _rng.randf_range(190.0, 300.0)
		var h := _rng.randf_range(110.0, 210.0)
		var tone := _rng.randf_range(0.0, 0.04)
		var body := Color(0.06 + tone * 0.5, 0.05 + tone * 0.5, 0.11 + tone * 0.5)
		draw_rect(Rect2(x, 40.0 - h, w, h + 380.0), body)
		draw_rect(Rect2(x, 40.0 - h, w, 3.0), Color(0.18, 0.14, 0.3))
		var cols := int((w - 20.0) / 44.0)
		for c in cols:
			for r in int((h - 40.0) / 62.0):
				_window(x + 18.0 + c * 44.0, 40.0 - h + 22.0 + r * 62.0, 20.0, 30.0, _rng.randf() > 0.7)
		x += w + _rng.randf_range(30.0, 90.0)
	# Poteaux électriques et câbles.
	for px in [200.0, 1000.0]:
		draw_rect(Rect2(px - 3.0, -230.0, 6.0, 410.0), Color(0.07, 0.05, 0.1))
		draw_rect(Rect2(px - 28.0, -220.0, 56.0, 4.0), Color(0.07, 0.05, 0.1))
		draw_rect(Rect2(px - 20.0, -195.0, 40.0, 3.0), Color(0.07, 0.05, 0.1))
	for off in [-220.0, -195.0]:
		var cable := PackedVector2Array()
		for i in 21:
			var t := i / 20.0
			cable.append(Vector2(200.0 + 800.0 * t, off + sin(t * PI) * 28.0))
		draw_polyline(cable, Color(0.05, 0.04, 0.08), 1.5)
		var cable2 := PackedVector2Array()
		for i in 21:
			var t := i / 20.0
			cable2.append(Vector2(1000.0 + 800.0 * t, off + sin(t * PI) * 28.0))
		draw_polyline(cable2, Color(0.05, 0.04, 0.08), 1.5)
