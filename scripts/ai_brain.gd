extends RefCounted
## Les adversaires utilisent les mêmes actions et les mêmes lois d'inertie que le joueur.

var skill := 0.8
var pace := 0.7

var _held := {}
var _prev := {}
var _now := 0.0
var _offset := randf() * 10.0
var _jump_until := 0.0
var _slide_until := 0.0
var _decisions := {}
var _stuck := 0.0
var _trick_used := false


func pressed(action: String) -> bool:
	return _held.get(action, false)


func just_pressed(action: String) -> bool:
	return _held.get(action, false) and not _prev.get(action, false)


func just_released(action: String) -> bool:
	return not _held.get(action, false) and _prev.get(action, false)


func think(p: CharacterBody2D, delta: float) -> void:
	_prev = _held.duplicate()
	_now += delta
	var pos := p.global_position
	var vx := maxf(p.velocity.x, 0.0)
	var on_floor := p.is_on_floor()
	var brake := false
	var trick := false

	if on_floor:
		_trick_used = false
		var front: Dictionary = p._probe_front()
		if not front.is_empty() and not p._sliding:
			var h: float = front.height
			var gap: float = front.gap
			if h >= 10.0 and h <= 80.0 and gap < 90.0 + vx * 0.13:
				if _decide("vault", pos.x, 0.55 + skill * 0.45):
					_jump_until = _now + 0.18
			elif h > 80.0 and h <= 360.0 and gap < 90.0 + vx * 0.10:
				_jump_until = _now + 0.55
		# La tête détecte une poutre que les pieds peuvent traverser en glissant.
		var head: Dictionary = p._ray(pos + Vector2(0, -30), pos + Vector2(120.0 + vx * 0.14, -30))
		if front.is_empty() and not head.is_empty() and head.normal.x < -0.8:
			_slide_until = _now + 0.62
			brake = vx > 880.0 and skill < 0.85

		# L'ancien terrain comporte des fosses ; le nouveau suit un contour continu.
		if not is_instance_valid(p._track):
			var ahead := 76.0 + vx * 0.06
			var g1: Dictionary = p._ray(pos + Vector2(30, 0), pos + Vector2(30, 110))
			var g2: Dictionary = p._ray(pos + Vector2(ahead, 0), pos + Vector2(ahead, 110))
			if not g1.is_empty() and g2.is_empty():
				_jump_until = _now + 0.30

		for hazard in p.get_tree().get_nodes_in_group("hazard"):
			var dx: float = hazard.global_position.x - pos.x
			if dx > 10.0 and dx < 100.0 + vx * 0.21 and absf(hazard.global_position.y - pos.y) < 100.0:
				if _decide("hazard", hazard.global_position.x, 0.6 + 0.4 * skill):
					_jump_until = _now + 0.30

		# Un blocage est traité avec les boutons, jamais par un saut artificiel en avant.
		if absf(vx) < 35.0:
			_stuck += delta
			if _stuck > 0.45:
				if not head.is_empty() and front.is_empty():
					_slide_until = _now + 0.65
				elif fmod(_stuck, 0.7) < 0.20:
					_jump_until = _now + 0.24
		else:
			_stuck = 0.0
		# Les joueurs prudents freinent légèrement sur les pentes, les autres laissent filer.
		if p.slope_angle > 0.30 and vx > 780.0 and skill < 0.72:
			brake = fmod(_now + _offset, 1.3) < 0.20
	else:
		if p.velocity.y < -620.0 and not _trick_used and skill > 0.84:
			_trick_used = true
			trick = _decide("air", pos.x, 0.35)
		if p.velocity.y > 500.0:
			var below: Dictionary = p._ray(pos, pos + Vector2(vx * 0.12, p.velocity.y * 0.17 + 45.0))
			if not below.is_empty() and not _held.get("slide", false):
				_slide_until = _now + 0.10

	_held = {
		"jump": _now < _jump_until,
		"slide": _now < _slide_until,
		"faster": not brake and fmod(_now * 0.43 + _offset, 1.0) < pace,
		"slower": brake,
		"trick": trick,
	}


func _decide(kind: String, x: float, chance: float) -> bool:
	var key := "%s%d" % [kind, int(x / 120.0)]
	if not _decisions.has(key):
		_decisions[key] = randf() < chance
	return _decisions[key]
