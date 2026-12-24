extends CharacterBody2D
## Coureur de parkour : inertie liée au relief, course, sauts contextuels,
## glissade, roulade, franchissements, échelle et tyrolienne.

const RUN_SPEED := 420.0
const MIN_SPEED := 200.0
const MAX_SPEED := 640.0
const SLIDE_SPEED := 500.0
const ABS_MAX_SPEED := 1050.0
const ACCEL := 780.0
const BRAKE_ACCEL := 1700.0
const MAX_MOMENTUM := 340.0
const SLOPE_ACCEL := 720.0
const MOMENTUM_DECAY := 92.0
const PIXELS_PER_METER := 60.0
const JUMP_VELOCITY := -720.0
const GRAVITY := 1900.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1
const SLIDE_TIME := 0.6
const WALL_RUN_TIME := 0.45
const WALL_RUN_SPEED := -380.0
const WALL_SLIDE_SPEED := 120.0
const WALL_JUMP_PUSH := 350.0
const WALL_LOCK_TIME := 0.2
const CLIMB_SPEED := 250.0
const FALL_LIMIT := 260.0
const SAFE_HISTORY := 72
const BOOST_MULT := 1.35
const ZIP_SPEED := 650.0
const ZIP_HANG := Vector2(0.0, 40.0)
const LightTex := preload("res://scripts/decor/light_tex.gd")
const AiBrain := preload("res://scripts/ai_brain.gd")
const STAND_SIZE := Vector2(40, 80)
const SLIDE_SIZE := Vector2(40, 40)

# Élan : enchaîner les mouvements propres accélère le coureur.
const FLOW_STEP := 0.04
const FLOW_MAX := 5
const FLOW_DECAY := 6.0
const TRICK_TIME := 0.55

# Obstacles bas : saut contextuel.
const PROBE_REACH := 200.0
const VAULT_MIN_H := 10.0
const VAULT_MAX_H := 80.0
const VAULT_INTENT := 0.5
# Réception : roulade ou trébuchement.
const HARD_FALL := 1000.0
const ROLL_MIN := 250.0
const ROLL_WINDOW := 0.25
const ROLL_TIME := 0.45
const STUMBLE_TIME := 0.5
# Rebord : accroche puis montée automatique.
const HANG_WAIT := 0.25
const MANTLE_TIME := 0.45

## Mis à jour par les échelles (voir ladder.gd).
var ladder_count := 0
var ladder_x := 0.0
## Compteurs lus par le HUD.
var coins := 0
var finished := false
var flow := 0
## Course.
var is_ai := false
var ai_skill := 0.8
var racer_name := "Rouge"
var racer_color := Color(0.85, 0.15, 0.2)
var frozen := false
var race_t := 0.0
var finish_time := -1.0
var brain: RefCounted
var slow_count := 0
var score := 0
var slope_angle := 0.0
var downhill_momentum := 0.0
var top_speed_kmh := 0.0
var _recovery_t := 0.0
var _track: Node

var _coyote := 0.0
var _buffer := 0.0
var _intent_t := 0.0
var _sliding := false
var _rolling := false
var _slide_t := 0.0
var _climbing := false
var _wall_run_t := WALL_RUN_TIME
var _wall_lock := 0.0
var _spawn := Vector2.ZERO
var _boost_t := 0.0
var _zip_active := false
var _zip_p := Vector2.ZERO
var _zip_to := Vector2.ZERO
var _zip_cool := 0.0
var _vault_active := false
var _vault_launch_speed := 1.0
var _stumble_t := 0.0
var _roll_buf := 0.0
var _was_floor := true
var _vy_pre := 0.0
var _hang := false
var _hang_t := 0.0
var _hang_from := Vector2.ZERO
var _hang_to := Vector2.ZERO
var _ledge_cool := 0.0
var _shake := 0.0
var _safe_hist: Array[Vector2] = []
var _blob: Sprite2D
var _dust: CPUParticles2D
var _burst: CPUParticles2D
var _sparks: CPUParticles2D
var _flow_t := 0.0
var _trick_t := 0.0
var _trick_done := false
var _swing := false
var _swing_rope: Node
var _swing_anchor := Vector2.ZERO
var _swing_len := 260.0
var _swing_th := 0.0
var _swing_w := 0.0
var _swing_t := 0.0

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _rig: Node2D = $Body
@onready var _camera: Camera2D = $Camera2D


func _ready() -> void:
	# Chaque coureur a sa propre forme : une glissade ne modifie pas les autres.
	_shape.shape = _shape.shape.duplicate()
	_track = get_tree().get_first_node_in_group("downhill_track")
	add_to_group("player")
	add_to_group("racer")
	if is_ai:
		_camera.enabled = false
		brain = AiBrain.new()
		brain.skill = ai_skill
		brain.pace = randf_range(0.5, 0.9)
		var lbl := Label.new()
		lbl.text = racer_name
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", racer_color)
		lbl.position = Vector2(-24.0, -72.0)
		add_child(lbl)
	else:
		add_to_group("local_player")
	_spawn = global_position
	_build_fx()
	_ensure_action("jump", [KEY_SPACE, KEY_UP, KEY_W])
	_ensure_action("slide", [KEY_DOWN, KEY_S, KEY_CTRL])
	_ensure_action("trick", [KEY_E, KEY_SHIFT])
	_ensure_action("faster", [KEY_RIGHT, KEY_D])
	_ensure_action("slower", [KEY_LEFT, KEY_A])


func _build_fx() -> void:
	# Ombre de contact au sol.
	_blob = Sprite2D.new()
	_blob.texture = LightTex.radial(64)
	_blob.top_level = true
	_blob.modulate = Color(0, 0, 0, 0.5)
	_blob.material = LightTex.unshaded()
	add_child(_blob)
	move_child(_blob, 0)
	# Poussière : en courant, et en rafale à la réception.
	_dust = _make_dust(6 if is_ai else 15, false)
	_burst = _make_dust(8 if is_ai else 18, true)
	# Étincelles : boost et grand élan.
	_sparks = CPUParticles2D.new()
	_sparks.texture = load("res://assets/particles/spark_01.png")
	_sparks.amount = 6 if is_ai else 20
	_sparks.lifetime = 0.4
	_sparks.local_coords = false
	_sparks.position = Vector2(-10.0, 10.0)
	_sparks.direction = Vector2(-1.0, 0.0)
	_sparks.spread = 40.0
	_sparks.initial_velocity_min = 120.0
	_sparks.initial_velocity_max = 260.0
	_sparks.gravity = Vector2.ZERO
	_sparks.scale_amount_min = 0.03
	_sparks.scale_amount_max = 0.07
	var sg := Gradient.new()
	sg.offsets = PackedFloat32Array([0.0, 1.0])
	sg.colors = PackedColorArray([Color(1.0, 0.8, 0.3, 0.9), Color(1.0, 0.4, 0.1, 0.0)])
	_sparks.color_ramp = sg
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_sparks.material = add
	_sparks.emitting = false
	add_child(_sparks)
	# Les adversaires partagent l'éclairage du décor, plus léger sur Android.
	if is_ai:
		return
	var light := PointLight2D.new()
	light.texture = LightTex.radial(256)
	light.texture_scale = 1.4
	light.energy = 0.5
	light.color = Color(1.0, 0.85, 0.7)
	add_child(light)
	# Il projette aussi son ombre.
	var occ := LightOccluder2D.new()
	var op := OccluderPolygon2D.new()
	op.polygon = PackedVector2Array([Vector2(-12, -34), Vector2(12, -34), Vector2(12, 36), Vector2(-12, 36)])
	occ.occluder = op
	add_child(occ)


func _make_dust(amount: int, one_shot: bool) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/particles/smoke_01.png")
	p.amount = amount
	p.lifetime = 0.55
	p.one_shot = one_shot
	p.explosiveness = 0.95 if one_shot else 0.0
	p.local_coords = false
	p.position = Vector2(0.0, 38.0)
	p.direction = Vector2(-1.0, -0.5)
	p.spread = 35.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 110.0
	p.gravity = Vector2(0.0, -20.0)
	p.scale_amount_min = 0.03
	p.scale_amount_max = 0.07
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(0.75, 0.7, 0.8, 0.45), Color(0.75, 0.7, 0.8, 0.0)])
	p.color_ramp = g
	p.emitting = false
	add_child(p)
	return p


func _update_fx(delta: float) -> void:
	# Suivre la descente sans limite verticale ; anticiper le terrain à haute vitesse.
	var spd := clampf((absf(velocity.x) - RUN_SPEED) / (ABS_MAX_SPEED - RUN_SPEED), 0.0, 1.0)
	if not is_ai:
		_shake = move_toward(_shake, 0.0, 30.0 * delta)
		_camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
		var k := 1.0 - exp(-delta * 3.0)
		_camera.zoom = _camera.zoom.lerp(Vector2.ONE * lerpf(1.0, 0.83, spd), k)
		_camera.position.x = lerpf(_camera.position.x, 250.0 + spd * 115.0, k)
		var preview_angle: float = _track.slope_at(global_position.x + 260.0) if _track else slope_angle
		_camera.position.y = lerpf(_camera.position.y, -75.0 + maxf(preview_angle, 0.0) * 240.0, k)
	# Ombre au sol.
	var hit := _ray(global_position, global_position + Vector2(0.0, 400.0))
	if hit.is_empty():
		_blob.visible = false
	else:
		var d: float = hit.position.y - global_position.y
		_blob.visible = true
		_blob.global_position = hit.position + Vector2(0.0, -1.0)
		_blob.scale = Vector2(0.9, 0.18) * lerpf(1.0, 0.5, clampf(d / 400.0, 0.0, 1.0))
		_blob.modulate.a = 0.55 * (1.0 - clampf(d / 400.0, 0.0, 1.0))
	_dust.emitting = false
	_sparks.emitting = not finished and (_boost_t > 0.0 or flow >= 3 or downhill_momentum > 245.0)


## Éclaboussure à l'entrée dans l'eau : l'élan retombe.
func splash() -> void:
	downhill_momentum *= 0.25
	_break_flow()
	_boost_t = 0.0
	_shake = maxf(_shake, 3.0)


func boost(duration: float) -> void:
	if finished:
		return
	_boost_t = maxf(_boost_t, duration)


func _add_flow(points: int) -> void:
	flow = mini(flow + 1, FLOW_MAX)
	score += points * flow
	_flow_t = FLOW_DECAY


func _break_flow() -> void:
	flow = 0


func start_swing(rope: Node, anchor: Vector2, length: float) -> bool:
	if finished or _zip_active or _climbing or _hang or _swing or _zip_cool > 0.0:
		return false
	_end_slide()
	_trick_t = 0.0
	_trick_done = false
	var d := (global_position - ZIP_HANG) - anchor
	_swing = true
	_swing_rope = rope
	_swing_anchor = anchor
	_swing_len = length
	_swing_th = clampf(atan2(d.x, maxf(d.y, 1.0)), -1.2, 1.2)
	_swing_w = velocity.dot(Vector2(cos(_swing_th), -sin(_swing_th))) / length
	_swing_t = 0.0
	velocity = Vector2.ZERO
	return true


func start_zipline(from: Vector2, to: Vector2) -> void:
	if finished or _zip_active or _climbing or _hang or _swing or _zip_cool > 0.0:
		return
	_trick_t = 0.0
	_trick_done = false
	_end_slide()
	_zip_active = true
	_zip_p = from
	_zip_to = to
	velocity = Vector2.ZERO


## Obstacle touché : ralentissement local, sans téléportation ni remise à zéro du chrono.
func hit_obstacle() -> void:
	if finished or frozen or _recovery_t > 0.0:
		return
	_recovery_t = 0.85
	_stumble_t = 0.72
	velocity.x *= 0.38
	downhill_momentum = 0.0
	_boost_t = 0.0
	_break_flow()
	_shake = maxf(_shake, 5.0)


func speed_kmh() -> float:
	var horizontal := absf(get_real_velocity().x)
	if finished or frozen:
		horizontal = 0.0
	elif _zip_active:
		horizontal = absf((_zip_to - _zip_p).normalized().x) * ZIP_SPEED
	elif _swing:
		horizontal = absf(cos(_swing_th) * _swing_w * _swing_len)
	return horizontal / PIXELS_PER_METER * 3.6


func finish_race() -> void:
	if finished or frozen:
		return
	finish_time = race_t
	finished = true
	downhill_momentum = 0.0
	_boost_t = 0.0
	velocity.x = 0.0
	_trick_t = 0.0
	_trick_done = false
	if _swing and _swing_rope:
		_swing_rope.release()
	_swing = false
	_swing_rope = null
	_zip_active = false
	_hang = false
	_climbing = false


## Récupération exceptionnelle si le coureur sort du terrain.
func die() -> void:
	if finished:
		return
	if _swing and _swing_rope:
		_swing_rope.release()
	_swing = false
	_swing_rope = null
	_trick_t = 0.0
	_trick_done = false
	_break_flow()
	_zip_active = false
	_hang = false
	_vault_active = false
	_boost_t = 0.0
	downhill_momentum = 0.0
	_end_slide()
	_climbing = false
	# Dernier sol sûr proche, ou point situé dans le même secteur, jamais départ forcé.
	if not _safe_hist.is_empty():
		global_position = _safe_hist[-1] + Vector2(0.0, -4.0)
	elif _track:
		var x: float = clampf(global_position.x - 70.0, _track.START_X, _track.FINISH_X - 50.0)
		global_position = Vector2(x, _track.ground_y(x) - 45.0)
	else:
		global_position = _spawn
	_safe_hist.clear()
	velocity = Vector2.ZERO
	_stumble_t = 0.7
	_recovery_t = 0.85
	_buffer = 0.0
	_coyote = 0.0
	_was_floor = false
	_wall_run_t = WALL_RUN_TIME
	if not is_ai:
		_camera.reset_smoothing()


func _physics_process(delta: float) -> void:
	var limit: float = _track.ground_y(global_position.x) + 550.0 if _track else FALL_LIMIT
	if global_position.y > limit and not finished:
		die()
		return
	if frozen or finished:
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		else:
			velocity.y = 0.0
		if _sliding and _can_stand():
			_end_slide()
		move_and_slide()
		_rig.terrain_angle = atan2(get_floor_normal().x, -get_floor_normal().y) if is_on_floor() else 0.0
		_rig.set_pose("slide" if _sliding else ("ready" if frozen else "idle"), 0.0, 0.0)
		_update_fx(delta)
		return
	if brain:
		brain.think(self, delta)
	race_t += delta
	_recovery_t = maxf(_recovery_t - delta, 0.0)

	_update_fx(delta)
	_boost_t = maxf(_boost_t - delta, 0.0)
	_zip_cool = maxf(_zip_cool - delta, 0.0)
	_stumble_t = maxf(_stumble_t - delta, 0.0)
	_roll_buf = maxf(_roll_buf - delta, 0.0)
	_intent_t = maxf(_intent_t - delta, 0.0)
	_ledge_cool = maxf(_ledge_cool - delta, 0.0)
	_flow_t = maxf(_flow_t - delta, 0.0)
	if flow > 0 and _flow_t <= 0.0:
		flow -= 1
		_flow_t = FLOW_DECAY
	if _zip_active:
		_zipline(delta)
		return
	if _swing:
		_swing_update(delta)
		return
	if _hang:
		_hang_update(delta)
		return

	if (not _climbing and ladder_count > 0 and _pressed("jump")):
		_climbing = true
		_trick_t = 0.0
		_trick_done = false
		_end_slide()
		position.x = ladder_x
	if _climbing:
		_climb()
		return

	var on_floor := is_on_floor()
	slope_angle = atan2(get_floor_normal().x, -get_floor_normal().y) if on_floor else 0.0
	_update_momentum(delta, on_floor)
	if on_floor and not _was_floor:
		_on_land(_vy_pre)
	_was_floor = on_floor
	if on_floor and _on_safe_ground():
		_safe_hist.append(position)
		if _safe_hist.size() > SAFE_HISTORY:
			_safe_hist.pop_front()
	_wall_lock = maxf(_wall_lock - delta, 0.0)
	var on_wall := is_on_wall() and not on_floor and _wall_lock <= 0.0 and not _vault_active

	if on_floor:
		_coyote = COYOTE_TIME
		_wall_run_t = WALL_RUN_TIME
	else:
		_coyote = maxf(_coyote - delta, 0.0)
		velocity.y += GRAVITY * delta

	# Rebord à portée en l'air : on s'accroche.
	if not on_floor and not _vault_active and _ledge_cool <= 0.0 and velocity.x >= 0.0 and velocity.y > -420.0:
		if _try_ledge():
			return

	# Glissade au sol ; en l'air, prépare une roulade pour la réception.
	if _just_pressed("slide"):
		if on_floor:
			_start_slide(false)
		else:
			_roll_buf = ROLL_WINDOW
	if _sliding:
		_slide_t -= delta
		var held_slide := _pressed("slide") and not _rolling and on_floor
		if ((_slide_t <= 0.0 and not held_slide) or not on_floor) and _can_stand():
			_end_slide()

	if not on_floor:
		if _just_pressed("trick") and _trick_t <= 0.0 and not _trick_done:
			_trick_t = TRICK_TIME
		if _trick_t > 0.0:
			_trick_t -= delta
			if _trick_t <= 0.0:
				_trick_t = 0.0
				_trick_done = true

	if _just_pressed("jump"):
		_buffer = JUMP_BUFFER
		_intent_t = VAULT_INTENT
	else:
		_buffer = maxf(_buffer - delta, 0.0)

	# Obstacle bas devant : saut contextuel (propre si « saut » au bon moment, sinon maladroit).
	var vaultable := false
	if _sliding and is_on_wall() and _can_stand():
		_end_slide()
	if on_floor and not _sliding and (velocity.x > 60.0 or is_on_wall()) and not finished:
		var front := _probe_front()
		if not front.is_empty() and front.height >= VAULT_MIN_H and front.height <= VAULT_MAX_H:
			vaultable = true
			var h: float = front.height
			var vy := sqrt(2.0 * GRAVITY * (h + 28.0))
			var t_need := (vy - sqrt(maxf(vy * vy - 2.0 * GRAVITY * (h + 6.0), 0.0))) / GRAVITY
			if _intent_t > 0.0 and front.gap <= velocity.x * t_need + 6.0:
				_vault(h, true)
			elif front.gap <= 6.0 + maxf(velocity.x, 0.0) * delta:
				_vault(h, false)

	# Sauts : sol (sauf si un saut d'obstacle est en attente), puis rebond de mur.
	if _buffer > 0.0:
		if _coyote > 0.0 and not (vaultable and not _vault_active) and (not _sliding or _can_stand()):
			_end_slide()
			velocity.y = JUMP_VELOCITY - minf(downhill_momentum * 0.20, 65.0)
			_buffer = 0.0
			_coyote = 0.0
		elif on_wall:
			velocity.y = JUMP_VELOCITY * 0.95
			velocity.x = get_wall_normal().x * WALL_JUMP_PUSH
			_wall_lock = WALL_LOCK_TIME
			_wall_run_t = WALL_RUN_TIME
			_buffer = 0.0
			on_wall = false
			_add_flow(10)
	if not _vault_active and _just_released("jump") and velocity.y < JUMP_VELOCITY * 0.4:
		velocity.y = JUMP_VELOCITY * 0.4

	# Wall run (saut maintenu) puis glissade le long du mur.
	if on_wall:
		if _pressed("jump") and _wall_run_t > 0.0:
			velocity.y = WALL_RUN_SPEED
			_wall_run_t -= delta
		else:
			velocity.y = minf(velocity.y, WALL_SLIDE_SPEED)

	if _wall_lock <= 0.0:
		var mult := (BOOST_MULT if _boost_t > 0.0 else 1.0) * (1.0 + FLOW_STEP * flow)
		var target := RUN_SPEED
		if _pressed("slower"):
			target = MIN_SPEED
		elif _sliding:
			target = SLIDE_SPEED if slope_angle > 0.04 or _rolling else RUN_SPEED * 0.82
		elif _pressed("faster"):
			target = MAX_SPEED
		target = minf(target * mult + downhill_momentum, ABS_MAX_SPEED)
		var accel := ACCEL if on_floor else ACCEL * 0.33
		if _pressed("slower"):
			target = MIN_SPEED
			accel = BRAKE_ACCEL
		elif _stumble_t > 0.0:
			target = RUN_SPEED * 0.42
			accel = BRAKE_ACCEL
		if slow_count > 0:
			target *= 0.42
			accel = BRAKE_ACCEL
		velocity.x = move_toward(velocity.x, target, accel * delta)

	_vy_pre = velocity.y
	move_and_slide()
	top_speed_kmh = maxf(top_speed_kmh, speed_kmh())
	_update_pose()


## L'accélération vient de la pente du sol sur lequel le coureur se trouve.
## L'élan acquis persiste en l'air et s'estompe progressivement sur le plat.
func _update_momentum(delta: float, on_floor: bool) -> void:
	if _pressed("slower") or slow_count > 0 or _stumble_t > 0.0:
		downhill_momentum = move_toward(downhill_momentum, 0.0, BRAKE_ACCEL * delta)
	elif on_floor and slope_angle > 0.035:
		var gain := sin(slope_angle) * SLOPE_ACCEL * (1.25 if _sliding else 1.0)
		downhill_momentum = minf(downhill_momentum + gain * delta, MAX_MOMENTUM)
	elif on_floor:
		var loss := MOMENTUM_DECAY + maxf(-sin(slope_angle), 0.0) * SLOPE_ACCEL
		downhill_momentum = move_toward(downhill_momentum, 0.0, loss * delta)


## Sol fixe (pas une plateforme mobile ni fragile) sur lequel on peut être remis après une chute.
func _on_safe_ground() -> bool:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().y < -0.7:
			var col := c.get_collider()
			return col is StaticBody2D and not col.is_in_group("unsafe")
	return false


func _update_pose() -> void:
	_dust.emitting = is_on_floor() and absf(velocity.x) > 200.0 and not finished
	_rig.terrain_angle = atan2(get_floor_normal().x, -get_floor_normal().y) if is_on_floor() else 0.0
	var st := "run"
	var progress := 0.0
	if finished and absf(velocity.x) < 30.0:
		st = "idle"
	elif _rolling and _slide_t > 0.0:
		st = "roll"
		progress = 1.0 - clampf(_slide_t / ROLL_TIME, 0.0, 1.0)
	elif _sliding:
		st = "slide"
		progress = 1.0 - clampf(_slide_t / SLIDE_TIME, 0.0, 1.0)
	elif not is_on_floor():
		if _trick_t > 0.0:
			st = "trick"
			progress = 1.0 - _trick_t / TRICK_TIME
		elif _vault_active:
			st = "vault"
			progress = clampf(0.5 + velocity.y / (2.0 * _vault_launch_speed), 0.0, 1.0)
		elif is_on_wall() and _wall_lock <= 0.0:
			st = "wall"
			progress = clampf(_wall_run_t / WALL_RUN_TIME, 0.0, 1.0) if velocity.y < 0.0 else 0.0
		elif velocity.y < 0.0:
			st = "jump"
			progress = clampf(1.0 - absf(velocity.y) / absf(JUMP_VELOCITY), 0.0, 1.0)
		else:
			st = "fall"
			progress = clampf(velocity.y / HARD_FALL, 0.0, 1.0)
	elif _stumble_t > 0.0:
		st = "stumble"
		progress = 1.0 - clampf(_stumble_t / STUMBLE_TIME, 0.0, 1.0)
	elif absf(velocity.x) < 30.0:
		st = "idle"
	_rig.set_pose(st, absf(get_real_velocity().x), progress)


# --- Obstacles bas -----------------------------------------------------------

func _ray(from: Vector2, to: Vector2) -> Dictionary:
	var exclude: Array[RID] = [get_rid()]
	for r: CollisionObject2D in get_tree().get_nodes_in_group("racer"):
		if r != self:
			exclude.append(r.get_rid())
	var q := PhysicsRayQueryParameters2D.create(from, to, collision_mask, exclude)
	return get_world_2d().direct_space_state.intersect_ray(q)


## Mur vertical devant (au niveau des pieds) : renvoie {gap, height} ou {}.
func _probe_front() -> Dictionary:
	var feet := global_position.y + 40.0
	var a := Vector2(global_position.x, feet - 15.0)
	var hit := _ray(a, a + Vector2(PROBE_REACH, 0.0))
	if hit.is_empty() or hit.normal.x > -0.8:
		return {}
	var x: float = hit.position.x + 6.0
	var top := _ray(Vector2(x, feet - 420.0), Vector2(x, feet))
	if top.is_empty():
		return {}
	return {"gap": hit.position.x - (global_position.x + 20.0), "height": feet - top.position.y}


func _vault(height: float, clean: bool) -> void:
	_vault_active = true
	velocity.y = -sqrt(2.0 * GRAVITY * (height + 28.0))
	_vault_launch_speed = maxf(absf(velocity.y), 1.0)
	if clean:
		velocity.x = maxf(velocity.x, RUN_SPEED * 1.05)
		_add_flow(10)
	else:
		velocity.x = RUN_SPEED * 0.5
		_stumble_t = STUMBLE_TIME
		downhill_momentum *= 0.4
		_shake = maxf(_shake, 4.0)
		_break_flow()
	_buffer = 0.0
	_intent_t = 0.0
	_coyote = 0.0


func _on_land(impact: float) -> void:
	_vault_active = false
	_rig.land(impact)
	if impact > 300.0:
		_burst.amount = int(clampf(impact / 80.0, 6.0, 16.0))
		_burst.restart()
		_burst.emitting = true
	if impact >= HARD_FALL:
		_shake = maxf(_shake, 9.0)
	elif impact > 600.0:
		_shake = maxf(_shake, 3.0)
	if _trick_t > 0.0:
		# Figure pas terminée : mauvaise réception.
		_trick_t = 0.0
		_trick_done = false
		_stumble_t = STUMBLE_TIME
		velocity.x *= 0.5
		downhill_momentum *= 0.3
		_break_flow()
		return
	if _trick_done:
		_trick_done = false
		_add_flow(50)
		boost(0.6)
	if _roll_buf > 0.0 and impact > ROLL_MIN:
		_roll_buf = 0.0
		_start_slide(true)
		downhill_momentum = minf(downhill_momentum + 80.0, MAX_MOMENTUM)
		_add_flow(20)
	elif impact >= HARD_FALL:
		_stumble_t = STUMBLE_TIME
		velocity.x *= 0.35
		downhill_momentum *= 0.25
		_break_flow()


# --- Rebords -----------------------------------------------------------------

func _try_ledge() -> bool:
	var from := global_position + Vector2(0.0, -30.0)
	var hit := _ray(from, from + Vector2(34.0, 0.0))
	if hit.is_empty() or hit.normal.x > -0.8:
		return false
	var x: float = hit.position.x + 6.0
	var top := _ray(Vector2(x, global_position.y - 110.0), Vector2(x, global_position.y - 10.0))
	if top.is_empty():
		return false
	var ty: float = top.position.y
	if ty < global_position.y - 65.0 or ty > global_position.y - 30.0:
		return false
	var wall_x: float = hit.position.x
	_hang = true
	_trick_t = 0.0
	_trick_done = false
	_hang_t = 0.0
	_hang_from = Vector2(wall_x - 21.0, ty + 46.0)
	_hang_to = Vector2(wall_x + 26.0, ty - 41.0)
	_end_slide()
	position = _hang_from
	velocity = Vector2.ZERO
	return true


func _hang_update(delta: float) -> void:
	_hang_t += delta
	var t := _hang_t - HANG_WAIT
	if t < 0.0:
		if _pressed("slide"):
			_hang = false
			_ledge_cool = 0.4
			return
		position = _hang_from
		_rig.set_pose("hang", 0.0, 0.0)
		return
	var s := t / MANTLE_TIME
	if s >= 1.0:
		_hang = false
		_ledge_cool = 0.3
		_wall_run_t = WALL_RUN_TIME
		position = _hang_to
		velocity = Vector2(RUN_SPEED * 0.9, 0.0)
		_add_flow(10)
		return
	var up_s := clampf(s / 0.65, 0.0, 1.0)
	var fwd_s := clampf((s - 0.65) / 0.35, 0.0, 1.0)
	position = Vector2(lerpf(_hang_from.x, _hang_to.x, fwd_s), lerpf(_hang_from.y, _hang_to.y, up_s * up_s * (3.0 - 2.0 * up_s)))
	_rig.set_pose("mantle", 0.0, s)


# --- Tyrolienne, échelle, glissade -------------------------------------------

func _zipline(delta: float) -> void:
	var dir := (_zip_to - _zip_p).normalized()
	_zip_p = _zip_p.move_toward(_zip_to, ZIP_SPEED * delta)
	position = _zip_p + ZIP_HANG
	_rig.set_pose("zip", ZIP_SPEED, 0.0)
	var jumped := _just_pressed("jump")
	if jumped or _zip_p.is_equal_approx(_zip_to):
		_zip_active = false
		_zip_cool = 0.5
		velocity = dir * ZIP_SPEED
		_add_flow(10)
		if jumped:
			velocity.y += JUMP_VELOCITY * 0.6


func _swing_update(delta: float) -> void:
	_swing_t += delta
	_swing_w -= GRAVITY / _swing_len * sin(_swing_th) * delta
	if _pressed("faster"):
		_swing_w += signf(_swing_w) * 1.2 * delta
	_swing_w *= 1.0 - 0.15 * delta
	_swing_th += _swing_w * delta
	var hand := _swing_anchor + Vector2(sin(_swing_th), cos(_swing_th)) * _swing_len
	position = hand + ZIP_HANG
	_rig.set_pose("zip", absf(_swing_w * _swing_len), 0.0)
	var jumped := _just_pressed("jump")
	if jumped or _swing_t > 4.0:
		_swing = false
		_zip_cool = 0.5
		velocity = Vector2(cos(_swing_th), -sin(_swing_th)) * _swing_w * _swing_len
		if jumped:
			velocity.y += JUMP_VELOCITY * 0.5
			_add_flow(15)
		if _swing_rope:
			_swing_rope.release()
			_swing_rope = null


func _climb() -> void:
	if ladder_count <= 0:
		# Sommet atteint : petit saut vers l'avant.
		_climbing = false
		velocity = Vector2(RUN_SPEED, -300.0)
		return
	if _pressed("faster"):
		_climbing = false
		velocity = Vector2(RUN_SPEED, -200.0)
		return
	velocity = Vector2(0.0, -_axis("slide", "jump") * CLIMB_SPEED)
	move_and_slide()
	_rig.set_pose("climb", absf(velocity.y), 0.0)
	if is_on_floor() and velocity.y >= 0.0 and _pressed("slide"):
		_climbing = false


func _start_slide(rolling: bool) -> void:
	_sliding = true
	_rolling = rolling
	_slide_t = ROLL_TIME if rolling else SLIDE_TIME
	_set_hitbox(SLIDE_SIZE)


func _end_slide() -> void:
	_rolling = false
	if not _sliding:
		return
	_sliding = false
	_set_hitbox(STAND_SIZE)


func _can_stand() -> bool:
	return not test_move(global_transform, Vector2(0.0, -(STAND_SIZE.y - SLIDE_SIZE.y)))


func _set_hitbox(size: Vector2) -> void:
	(_shape.shape as RectangleShape2D).size = size
	_shape.position.y = (STAND_SIZE.y - size.y) * 0.5


func _pressed(action: String) -> bool:
	return brain.pressed(action) if brain else Input.is_action_pressed(action)


func _just_pressed(action: String) -> bool:
	return brain.just_pressed(action) if brain else Input.is_action_just_pressed(action)


func _just_released(action: String) -> bool:
	return brain.just_released(action) if brain else Input.is_action_just_released(action)


func _axis(negative: String, positive: String) -> float:
	return float(_pressed(positive)) - float(_pressed(negative))


func _ensure_action(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
