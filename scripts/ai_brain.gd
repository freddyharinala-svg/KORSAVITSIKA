extends RefCounted
## Cerveau d'un coureur simulé : il « appuie » sur les mêmes touches que le joueur
## (saut, glisse, accélérer) d'après ce qu'il détecte devant lui.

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
	var vx: float = p.velocity.x
	var on_floor := p.is_on_floor()

	if on_floor and not p._sliding and not p.finished:
		var front: Dictionary = p._probe_front()
		if not front.is_empty():
			var h: float = front.height
			var gap: float = front.gap
			if h >= 10.0 and h <= 80.0:
				if gap < 150.0 and _decide("v", pos.x, 0.5 + 0.5 * skill):
					_jump_until = _now + 0.12
			elif h > 80.0 and h <= 360.0:
				if gap < 100.0 and _decide("w", pos.x, 0.4 + 0.6 * skill):
					_jump_until = _now + 1.3
		else:
			# Obstacle en hauteur : on se glisse dessous.
			var head: Dictionary = p._ray(pos + Vector2(0.0, -30.0), pos + Vector2(130.0, -30.0))
			if not head.is_empty() and head.normal.x < -0.8 and head.position.x - pos.x < 110.0:
				if _decide("s", pos.x, 0.6 + 0.4 * skill):
					_slide_until = _now + 0.1
		# Trou devant : le sol existe à 30 px mais plus à 70 px.
		var ahead := 70.0 + vx * 0.06
		var g1: Dictionary = p._ray(pos + Vector2(30.0, 0.0), pos + Vector2(30.0, 110.0))
		var g2: Dictionary = p._ray(pos + Vector2(ahead, 0.0), pos + Vector2(ahead, 110.0))
		if not g1.is_empty() and g2.is_empty() and _decide("h", pos.x, 0.55 + 0.45 * skill):
			_jump_until = _now + 0.25
		# Pics devant.
		for hz in p.get_tree().get_nodes_in_group("hazard"):
			var dx: float = hz.global_position.x - pos.x
			if dx > 20.0 and dx < 110.0 + vx * 0.1 and absf(hz.global_position.y - pos.y) < 80.0:
				if _decide("p", hz.global_position.x, 0.6 + 0.4 * skill):
					_jump_until = _now + 0.25
		# Bloqué trop longtemps : on tente un saut, puis on abandonne le coin.
		if absf(vx) < 40.0:
			_stuck += delta
			if _stuck > 0.8 and _stuck < 0.95:
				_jump_until = _now + 0.12
			elif _stuck > 3.0:
				_stuck = 0.0
				_decisions.clear()
				p.die()
		else:
			_stuck = 0.0
	elif not on_floor and p.velocity.y > 650.0:
		# Grosse chute : roulade à la réception.
		var below: Dictionary = p._ray(pos, pos + Vector2(0.0, p.velocity.y * 0.15 + 40.0))
		if not below.is_empty():
			_slide_until = _now + 0.1

	_held = {
		"jump": _now < _jump_until,
		"slide": _now < _slide_until,
		"faster": fmod(_now * 0.35 + _offset, 1.0) < pace,
		"slower": false,
		"trick": false,
	}


## Décision prise une seule fois par obstacle (réussite probable mais pas certaine).
func _decide(kind: String, x: float, chance: float) -> bool:
	var key := "%s%d" % [kind, int(x / 80.0)]
	if not _decisions.has(key):
		_decisions[key] = randf() < chance
	return _decisions[key]
