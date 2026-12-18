extends Node2D
## Coureur animé procéduralement, habillé avec les pièces « Toon Characters » (Kenney, CC0).
## Le joueur appelle set_pose(état, vitesse, paramètre) à chaque frame.
## États : idle, run, jump, fall, slide, roll, trick, vault, stumble, hang, mantle, wall, climb, zip.

## Dossier de assets/characters/ : male_person, female_person, male_adventurer,
## female_adventurer, robot, zombie.
@export var character := "male_person"

const THIGH := 18.0
const SHIN := 18.0
const ARM := 14.0
const FOREARM := 13.0
const TORSO := 23.0
const BODY_S := 0.34
const HEAD_S := 0.33
const LEG_X := 0.36
const ARM_X := 0.34
const HAND_S := 0.3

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

var _tex := {}
var _arm_b: Sprite2D
var _hand_b: Sprite2D
var _leg_b: Sprite2D
var _leg_f: Sprite2D
var _body: Sprite2D
var _head: Sprite2D
var _arm_f: Sprite2D
var _hand_f: Sprite2D


func _ready() -> void:
	for n in ["head", "headFocus", "headShock", "body", "arm", "hand", "leg", "legBend"]:
		_tex[n] = load("res://assets/characters/%s/%s.png" % [character, n])
	_arm_b = _sprite("arm", "top")
	_hand_b = _sprite("hand", "center")
	_leg_b = _sprite("leg", "top")
	_leg_f = _sprite("leg", "top")
	_body = _sprite("body", "bottom")
	_head = _sprite("head", "center")
	_arm_f = _sprite("arm", "top")
	_hand_f = _sprite("hand", "center")
	_apply_colors()


func _sprite(tex_name: String, pivot: String) -> Sprite2D:
	var s := Sprite2D.new()
	var t: Texture2D = _tex[tex_name]
	s.texture = t
	var sz := t.get_size()
	match pivot:
		"top":
			s.centered = false
			s.offset = Vector2(-sz.x * 0.5, 0.0)
		"bottom":
			s.centered = false
			s.offset = Vector2(-sz.x * 0.5, -sz.y)
	add_child(s)
	return s


## Style Vector : silhouette sombre.
func set_silhouette(on: bool) -> void:
	_sil = on
	_apply_colors()


func _apply_colors() -> void:
	if _arm_b == null:
		return
	var front := Color(0.04, 0.04, 0.07) if _sil else Color.WHITE
	var back := Color(0.14, 0.13, 0.18) if _sil else Color(0.72, 0.72, 0.8)
	for s: Sprite2D in [_body, _head, _leg_f, _arm_f, _hand_f]:
		s.modulate = front
	for s: Sprite2D in [_arm_b, _hand_b, _leg_b]:
		s.modulate = back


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
			var lean := 0.22 + clampf((_speed - 420.0) / 1200.0, -0.1, 0.25)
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
		_phase += delta * (_speed / 420.0) * 14.0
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
		rotation = 0.0
		position = Vector2.ZERO
	var goal := _goal()
	var w := 1.0 - exp(-delta * 22.0)
	for i in _cur.size():
		_cur[i] = lerpf(_cur[i], goal[i], w)

	_dip = move_toward(_dip, 0.0, delta * 60.0)
	var hip := Vector2(0.0, 4.0 + _cur[9] + _dip)
	var up := Vector2(sin(_cur[0]), -cos(_cur[0]))
	var shoulder := hip + up * (TORSO - 2.0)

	_body.position = hip
	_body.rotation = _cur[0]
	_body.scale = Vector2(BODY_S, BODY_S)
	var focus := _state == "run" or _state == "slide" or _state == "vault" or _state == "roll"
	var shock := _state == "stumble" or _state == "fall"
	_head.texture = _tex["headShock"] if shock else (_tex["headFocus"] if focus else _tex["head"])
	_head.position = hip + up * 37.0
	_head.rotation = _cur[0] * 0.6
	_head.scale = Vector2(HEAD_S, HEAD_S)

	_place_leg(_leg_f, hip, _chain_end(hip, _cur[1], _cur[2], THIGH, SHIN))
	_place_leg(_leg_b, hip, _chain_end(hip, _cur[3], _cur[4], THIGH, SHIN))
	_place_arm(_arm_f, _hand_f, shoulder, _chain_end(shoulder, _cur[5], _cur[6], ARM, FOREARM))
	_place_arm(_arm_b, _hand_b, shoulder, _chain_end(shoulder, _cur[7], _cur[8], ARM, FOREARM))


func _chain_end(origin: Vector2, a1: float, a2: float, l1: float, l2: float) -> Vector2:
	var mid := origin + Vector2(sin(a1), cos(a1)) * l1
	return mid + Vector2(sin(a2), cos(a2)) * l2


func _place_leg(s: Sprite2D, hip: Vector2, ankle: Vector2) -> void:
	var d := ankle - hip
	var dist := d.length()
	s.texture = _tex["legBend"] if dist < (THIGH + SHIN) * 0.85 else _tex["leg"]
	s.offset = Vector2(-s.texture.get_width() * 0.5, 0.0)
	s.position = hip
	s.rotation = -atan2(d.x, d.y)
	s.scale = Vector2(LEG_X, dist / float(s.texture.get_height()))


func _place_arm(arm: Sprite2D, hand: Sprite2D, shoulder: Vector2, tip: Vector2) -> void:
	var d := tip - shoulder
	var ang := -atan2(d.x, d.y)
	arm.position = shoulder
	arm.rotation = ang
	arm.scale = Vector2(ARM_X, d.length() / float(arm.texture.get_height()))
	hand.position = tip
	hand.rotation = ang
	hand.scale = Vector2(HAND_S, HAND_S)
