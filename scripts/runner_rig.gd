extends Node2D
## Coureur réaliste dessiné par le code : proportions humaines, veste, casquette,
## écharpe qui flotte, liseré de lumière. F2 : silhouette pure façon Vector.
## Même interface que character_rig.gd (set_pose, land, set_silhouette).

@export var jacket := Color(0.78, 0.12, 0.16)
@export var skin := Color(0.85, 0.66, 0.52)
@export var pants := Color(0.1, 0.1, 0.15)
@export var shoes := Color(0.88, 0.88, 0.9)
@export var rim := Color(1.0, 0.62, 0.25)

const THIGH := 18.0
const SHIN := 17.5
const ARM := 14.0
const FOREARM := 13.0
const TORSO := 25.0
const HIP_Y := 2.5
const SCARF_N := 7
const SCARF_SEG := 5.0

class Shape:
	var main: CanvasItem
	var rim: CanvasItem
	var base: Color
	var back := false

	func set_pts(p: PackedVector2Array) -> void:
		if main is Line2D:
			main.points = p
			rim.points = p
		else:
			main.polygon = p
			rim.polygon = p

var terrain_angle := 0.0
var _state := "idle"
var _speed := 0.0
var _phase := 0.0
var _time := 0.0
var _param := 0.0
var _roll_angle := 0.0
var _sil := false
var _dip := 0.0
# lean, cuisse av, tibia av, cuisse ar, tibia ar, bras av, avant-bras av, bras ar, avant-bras ar, décalage y
var _cur: Array = [0.0, 0.1, 0.1, -0.1, -0.1, 0.15, 0.4, -0.15, 0.2, 0.0]

var _shapes: Array[Shape] = []
var _arm_b: Shape
var _fore_b: Shape
var _hand_b: Shape
var _thigh_b: Shape
var _shin_b: Shape
var _shoe_b: Shape
var _torso: Shape
var _neck: Shape
var _thigh_f: Shape
var _shin_f: Shape
var _shoe_f: Shape
var _head: Shape
var _cap: Shape
var _scarf: Shape
var _arm_f: Shape
var _fore_f: Shape
var _hand_f: Shape
var _scarf_pts := PackedVector2Array()


func _ready() -> void:
	_arm_b = _make("line", jacket, true, 6.5, 5.5)
	_fore_b = _make("line", jacket, true, 5.5, 4.0)
	_hand_b = _make("poly", skin, true)
	_thigh_b = _make("line", pants, true, 10.5, 7.5)
	_shin_b = _make("line", pants, true, 7.5, 5.5)
	_shoe_b = _make("poly", shoes, true)
	_torso = _make("poly", jacket, false)
	_neck = _make("line", skin, false, 4.5, 4.0)
	_thigh_f = _make("line", pants, false, 10.5, 7.5)
	_shin_f = _make("line", pants, false, 7.5, 5.5)
	_shoe_f = _make("poly", shoes, false)
	_head = _make("poly", skin, false)
	_cap = _make("poly", jacket.darkened(0.25), false)
	_scarf = _make("line", Color(0.95, 0.35, 0.2), false, 4.5, 1.5)
	_arm_f = _make("line", jacket, false, 6.5, 5.5)
	_fore_f = _make("line", jacket, false, 5.5, 4.0)
	_hand_f = _make("poly", skin, false)
	for i in SCARF_N:
		_scarf_pts.append(Vector2.ZERO)
	_apply_colors()


func _make(kind: String, base: Color, back: bool, w0: float = 6.0, w1: float = 6.0) -> Shape:
	var s := Shape.new()
	s.base = base
	s.back = back
	if kind == "line":
		var wmax := maxf(w0, w1)
		s.rim = _line(wmax + 2.6, (w0 + 2.6) / (wmax + 2.6), (w1 + 2.6) / (wmax + 2.6))
		s.rim.position = Vector2(1.3, -1.0)
		s.main = _line(wmax, w0 / wmax, w1 / wmax)
	else:
		var r := Polygon2D.new()
		r.position = Vector2(1.3, -1.0)
		add_child(r)
		s.rim = r
		var m := Polygon2D.new()
		add_child(m)
		s.main = m
	_shapes.append(s)
	return s


func _line(width: float, r0: float, r1: float) -> Line2D:
	var l := Line2D.new()
	l.width = width
	var c := Curve.new()
	c.add_point(Vector2(0.0, r0))
	c.add_point(Vector2(1.0, r1))
	l.width_curve = c
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	add_child(l)
	return l


## Silhouette pure (style Vector).
func set_silhouette(on: bool) -> void:
	_sil = on
	_apply_colors()


func _apply_colors() -> void:
	var dark := Color(0.03, 0.03, 0.05)
	var mid := Color(0.12, 0.11, 0.16)
	for s in _shapes:
		var col := s.base
		if _sil:
			col = mid if s.back else dark
		elif s.back:
			col = s.base.darkened(0.3)
		_set_color(s.main, col)
		_set_color(s.rim, Color(rim.r, rim.g, rim.b, 0.95 if _sil else 0.5))


func _set_color(n: CanvasItem, c: Color) -> void:
	if n is Line2D:
		n.default_color = c
	else:
		n.color = c


func set_pose(state: String, speed: float, timer: float = 0.0) -> void:
	_state = state
	_speed = speed
	_param = timer


## Compression des genoux à la réception d'une chute.
func land(impact: float) -> void:
	_dip = clampf(impact / 900.0, 0.0, 1.0) * 12.0


func _goal() -> Array:
	var p := _phase
	match _state:
		"run":
			var fl_f := 0.2 + 0.9 * maxf(0.0, cos(p))
			var fl_b := 0.2 + 0.9 * maxf(0.0, cos(p + PI))
			var tf := sin(p) * 0.95
			var tb := sin(p + PI) * 0.95
			var uf := sin(p + PI) * 0.9
			var ub := sin(p) * 0.9
			var lean := 0.22 + clampf((_speed - 420.0) / 1500.0, -0.1, 0.32) + terrain_angle * 0.28
			return [lean, tf, tf - fl_f, tb, tb - fl_b, uf, uf + 1.3, ub, ub + 1.3, -absf(sin(p)) * 3.0]
		"jump":
			return [0.15, 1.1, 0.1, -0.5, -1.5, 2.3, 2.0, -0.8, -0.4, 0.0]
		"fall":
			return [0.05, 0.45, 0.2, -0.35, -0.6, 1.9, 2.0, -1.5, -1.7, 0.0]
		"slide":
			return [-1.15, 1.45, 1.35, 1.0, 0.0, 0.4, 0.8, -1.2, -1.0, 26.0]
		"roll":
			return [0.9, 1.8, 0.2, 1.7, 0.1, 1.3, 1.9, 1.2, 1.8, 20.0]
		"trick":
			return [0.5, 1.9, 0.2, 1.8, 0.1, 1.3, 1.9, 1.2, 1.8, 6.0]
		"vault":
			return [0.6, 1.4, 0.2, 1.0, -0.3, 0.9, 0.9, 1.0, 1.0, -4.0]
		"stumble":
			var j := sin(_time * 30.0) * 0.15
			return [0.55 + j, 0.7, 0.2, -0.8, -0.9, 1.7, 1.2, -1.3, -1.0, 2.0]
		"hang":
			var sw := sin(_time * 4.0) * 0.12
			return [0.05, 0.15 + sw, 0.05, -0.1 + sw, -0.2, 2.95, 3.0, 2.95, 3.0, 0.0]
		"mantle":
			return [0.35, 1.0, 0.2, 0.3, -0.6, 0.5, 0.9, 0.4, 0.8, -6.0]
		"wall":
			var a := 0.5 + sin(p) * 0.3
			var b := 0.2 + sin(p + PI) * 0.3
			return [0.12, a, a - 0.9, b, b - 0.9, 2.5, 2.8, 2.2, 2.6, -2.0]
		"climb":
			var a := 0.4 + sin(p) * 0.5
			var b := 0.4 + sin(p + PI) * 0.5
			var u1 := 2.6 + sin(p) * 0.5
			var u2 := 2.6 + sin(p + PI) * 0.5
			return [0.0, a, a - 1.1, b, b - 1.1, u1, u1 + 0.2, u2, u2 + 0.2, 0.0]
		"zip":
			var s := sin(_time * 3.0) * 0.15
			return [0.0, 0.1 + s, 0.1 + s, -0.1 + s, -0.1 + s, 3.0, 3.0, 3.0, 3.0, 0.0]
	var breathe := sin(_time * 2.5) * 0.03
	return [0.03, 0.1, 0.1, -0.1, -0.1, 0.15 + breathe, 0.4, -0.15 - breathe, 0.2, 0.0]


func _process(delta: float) -> void:
	_time += delta
	if _state == "run":
		_phase += delta * clampf(_speed / 420.0, 0.15, 1.85) * 14.0
	elif _state == "wall":
		_phase += delta * 12.0
	elif _state == "climb":
		_phase += delta * (_speed / 250.0) * 10.0
	if _state == "roll":
		_roll_angle += delta * TAU / 0.45
		rotation = _roll_angle
		var pivot := Vector2(0.0, 20.0)
		position = pivot - pivot.rotated(_roll_angle)
	elif _state == "trick":
		rotation = _param * TAU
		position = Vector2.ZERO
	else:
		_roll_angle = 0.0
		rotation = lerp_angle(rotation, terrain_angle * 0.62 if _state in ["run", "slide", "stumble"] else 0.0, 1.0 - exp(-delta * 14.0))
		position = Vector2.ZERO
	var goal := _goal()
	var w := 1.0 - exp(-delta * 22.0)
	for i in _cur.size():
		_cur[i] = lerpf(_cur[i], goal[i], w)

	_dip = move_toward(_dip, 0.0, delta * 60.0)
	var hip := Vector2(0.0, HIP_Y + _cur[9] + _dip)
	var lean: float = _cur[0]
	var up := Vector2(sin(lean), -cos(lean))
	var fwd := Vector2(cos(lean), sin(lean))
	var shoulder := hip + up * TORSO

	# Torse : dos, poitrine, ventre.
	var mid := hip + up * (TORSO * 0.5)
	_torso.set_pts(PackedVector2Array([
		shoulder - fwd * 5.5 + up * 1.0,
		shoulder + fwd * 4.0 + up * 1.5,
		mid + fwd * 6.0 + up * 4.0,
		hip + fwd * 5.0 - up * 1.0,
		hip - fwd * 5.5 - up * 2.5,
		mid - fwd * 6.5 + up * 2.0,
	]))
	# Cou, tête, casquette.
	var head_c := shoulder + up * 10.5 + fwd * 1.0
	_neck.set_pts(PackedVector2Array([shoulder + up * 1.0, head_c - up * 3.0]))
	var tilt := lean * 0.5
	var ell := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14.0
		ell.append(head_c + Vector2(cos(a) * 5.4, sin(a) * 6.4).rotated(tilt))
	_head.set_pts(ell)
	var cap := PackedVector2Array()
	for i in 9:
		var a := PI + PI * 1.0 * i / 8.0 - 0.1
		cap.append(head_c + Vector2(cos(a) * 6.0, sin(a) * 6.9 - 0.4).rotated(tilt))
	cap.append(head_c + Vector2(11.5, -2.2).rotated(tilt))
	cap.append(head_c + Vector2(6.0, -1.0).rotated(tilt))
	_cap.set_pts(cap)

	# Membres.
	var knee_f := hip + Vector2(sin(_cur[1]), cos(_cur[1])) * THIGH
	var ank_f := knee_f + Vector2(sin(_cur[2]), cos(_cur[2])) * SHIN
	var knee_b := hip + Vector2(sin(_cur[3]), cos(_cur[3])) * THIGH
	var ank_b := knee_b + Vector2(sin(_cur[4]), cos(_cur[4])) * SHIN
	_thigh_f.set_pts(PackedVector2Array([hip, knee_f]))
	_shin_f.set_pts(PackedVector2Array([knee_f, ank_f]))
	_thigh_b.set_pts(PackedVector2Array([hip, knee_b]))
	_shin_b.set_pts(PackedVector2Array([knee_b, ank_b]))
	_shoe_f.set_pts(_shoe(ank_f, _cur[2]))
	_shoe_b.set_pts(_shoe(ank_b, _cur[4]))

	var elb_f := shoulder + Vector2(sin(_cur[5]), cos(_cur[5])) * ARM
	var hnd_f := elb_f + Vector2(sin(_cur[6]), cos(_cur[6])) * FOREARM
	var elb_b := shoulder + Vector2(sin(_cur[7]), cos(_cur[7])) * ARM
	var hnd_b := elb_b + Vector2(sin(_cur[8]), cos(_cur[8])) * FOREARM
	_arm_f.set_pts(PackedVector2Array([shoulder, elb_f]))
	_fore_f.set_pts(PackedVector2Array([elb_f, hnd_f]))
	_arm_b.set_pts(PackedVector2Array([shoulder, elb_b]))
	_fore_b.set_pts(PackedVector2Array([elb_b, hnd_b]))
	_hand_f.set_pts(_disc(hnd_f, 3.0))
	_hand_b.set_pts(_disc(hnd_b, 3.0))
	_update_scarf(delta, shoulder + up * 3.0 - fwd * 2.0)


func _shoe(ankle: Vector2, a: float) -> PackedVector2Array:
	var down := Vector2(sin(a), cos(a))
	var f := Vector2(cos(a), -sin(a))
	return PackedVector2Array([
		ankle - f * 3.0 - down * 1.5,
		ankle + f * 6.0 - down * 1.5,
		ankle + f * 11.0 + down * 2.0,
		ankle + f * 11.0 + down * 4.5,
		ankle - f * 3.0 + down * 4.5,
	])


func _disc(c: Vector2, r: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 8:
		p.append(c + Vector2.from_angle(TAU * i / 8.0) * r)
	return p


## Écharpe : suit le coureur avec du retard (positions mondiales), pousse vers l'arrière avec la vitesse.
func _update_scarf(delta: float, neck_local: Vector2) -> void:
	var g_prev := to_global(neck_local)
	var out := PackedVector2Array()
	out.append(neck_local)
	var wind := Vector2(-_speed * 0.012, 0.7)
	for i in range(1, SCARF_N):
		if _scarf_pts[i] == Vector2.ZERO:
			_scarf_pts[i] = g_prev - Vector2(SCARF_SEG, 0.0)
		var d := _scarf_pts[i] - g_prev + wind
		d.y += sin(_time * 14.0 + i * 1.3) * 0.5
		d = d.normalized() * SCARF_SEG
		_scarf_pts[i] = g_prev + d
		g_prev = _scarf_pts[i]
		out.append(to_local(_scarf_pts[i]))
	_scarf.set_pts(out)
