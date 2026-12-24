extends Node2D
## Silhouette originale KORSAVITSIKA : tenue de course à capuche et bande de couleur.
## Squelette 2D procédural, appuis au sol par cinématique inverse et poses contextuelles.
## Aucun sprite ou cycle d'animation d'un jeu tiers n'est utilisé.

const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var jacket := Color("#e65d55")
@export var rim := Color("#c3d9ee")

const THIGH := 21.0
const SHIN := 20.0
const ARM := 13.9
const FOREARM := 13.0
const TORSO := 24.0
const FOOT_Y := 34.0

const DARK := Color("#0a101b")
const SHADOW := Color("#131c2a")
const FABRIC := Color("#223042")
const PANEL := Color("#354456")

# Format de pose : bassin, inclinaison, chevilles avant/arrière, mains avant/arrière,
# inclinaison des semelles, tête, longueur du torse, sens des coudes.
enum P { HIP, LEAN, FOOT_F, FOOT_B, HAND_F, HAND_B, TOE_F, TOE_B, HEAD, TORSO_LEN, ELBOW_F, ELBOW_B }

var terrain_angle := 0.0
var _state := "idle"
var _age := 0.0
var _time := 0.0
var _phase := 0.0
var _speed := 0.0
var _display_speed := 0.0
var _param := 0.0
var _sil := false
var _landing := 0.0
var _pose: Array = []


func _ready() -> void:
	# Toujours lisible sur les fonds nocturnes. Le contour n'est pas tributaire d'un lampadaire.
	material = LightTex.unshaded()
	_pose = _idle_pose()
	queue_redraw()


func set_silhouette(on: bool) -> void:
	_sil = on
	queue_redraw()


func set_pose(state: String, speed: float, timer: float = 0.0) -> void:
	if state != _state:
		# Démarrage sur un appui plutôt qu'au milieu d'une foulée.
		if state == "run" and _state in ["idle", "ready", "land", "slide", "roll"]:
			_phase = 0.0
		_state = state
		_age = 0.0
	_speed = absf(speed)
	_param = clampf(timer, 0.0, 1.0)


func land(impact: float) -> void:
	# Une compression qui se résorbe dans le mouvement suivant, pieds toujours ancrés.
	_landing = clampf(impact / 1250.0, 0.12, 1.0)


func _idle_pose() -> Array:
	var breath := sin(_time * 3.0) * 0.6
	return [Vector2(-2, -1 + breath), 0.06, Vector2(7, FOOT_Y), Vector2(-9, FOOT_Y),
		Vector2(10, 2), Vector2(-11, 0), 0.0, 0.0, 0.0, TORSO, -1.0, -1.0]


func _ready_pose() -> Array:
	return [Vector2(-7, 6), 0.55, Vector2(13, FOOT_Y), Vector2(-18, FOOT_Y),
		Vector2(-2, -3), Vector2(20, -12), 0.0, 0.18, -0.06, TORSO, -1.0, -1.0]


## Contact puis balancement : l'appui recule régulièrement pendant que le pied libre se relève.
## Le mouvement des jambes est calculé à partir de cibles, pas de deux rotations sinusoïdales.
func _foot_cycle(t: float, reach: float, stance: float, lift: float) -> Vector3:
	t = fposmod(t, 1.0)
	if t < stance:
		var s := t / stance
		var pitch := lerpf(-0.08, 0.64, smoothstep(0.4, 1.0, s))
		# La pointe pivote au moment de la poussée sans pénétrer visuellement le sol.
		var sole_adjust := maxf(10.5 * sin(pitch) + 4.7 * cos(pitch) - 6.0, 0.0)
		return Vector3(lerpf(reach, -reach, s), FOOT_Y - sole_adjust, pitch)
	var s := (t - stance) / (1.0 - stance)
	var x := lerpf(-reach, reach, smoothstep(0.0, 1.0, s))
	var y := FOOT_Y - sin(s * PI) * lift
	var pitch := lerpf(0.62, -0.10, s) - sin(s * PI) * 0.28
	return Vector3(x, y, pitch)


func _run_pose() -> Array:
	var fast := clampf((_display_speed - 180.0) / 750.0, 0.0, 1.0)
	var reach := lerpf(16.5, 26.5, fast)
	var cycle_rate := lerpf(1.65, 3.7, fast)
	# Ajustement de la phase de contact à la vitesse réelle, limité pour la lisibilité à l'écran.
	var stance := clampf(2.0 * reach * cycle_rate / maxf(_display_speed, 160.0), 0.26, 0.48)
	var a := _foot_cycle(_phase, reach, stance, lerpf(14.0, 29.0, fast))
	var b := _foot_cycle(_phase + 0.5, reach, stance, lerpf(14.0, 29.0, fast))
	var bob := cos(_phase * TAU * 2.0) * lerpf(1.2, 2.6, fast)
	var hip := Vector2(-2.0 - fast * 1.4, 1.0 + bob + _landing * 7.0)
	# Abaissement naturel du bassin lorsque l'appui est loin : pas de jambe qui s'étire.
	for foot in [a, b]:
		if foot.y > FOOT_Y - 5.0:
			var dx: float = foot.x - hip.x
			var available := sqrt(maxf(pow(THIGH + SHIN - 0.15, 2.0) - dx * dx, 1.0))
			hip.y = maxf(hip.y, foot.y - available)
	var lean := 0.18 + fast * 0.27 + maxf(terrain_angle, 0.0) * 0.20 + _landing * 0.12
	var shoulder := hip + Vector2(sin(lean), -cos(lean)) * TORSO
	# Bras opposés aux jambes : coudes fléchis avec poussée vers l'arrière.
	var hand_a := shoulder + Vector2(-a.x * 0.72 + 5.0, 10.0 - absf(a.x) * 0.16)
	var hand_b := shoulder + Vector2(-b.x * 0.72 + 5.0, 10.0 - absf(b.x) * 0.16)
	return [hip, lean, Vector2(a.x, a.y), Vector2(b.x, b.y),
		hand_a, hand_b, a.z, b.z, -0.12, TORSO, -1.0, -1.0]


func _mix(a: Array, b: Array, t: float) -> Array:
	var out: Array = []
	for i in a.size():
		if a[i] is Vector2:
			out.append((a[i] as Vector2).lerp(b[i], t))
		else:
			out.append(lerpf(float(a[i]), float(b[i]), t))
	return out


func _three(a: Array, b: Array, c: Array, t: float, pivot: float = 0.46) -> Array:
	if t <= pivot:
		return _mix(a, b, smoothstep(0.0, pivot, t))
	return _mix(b, c, smoothstep(pivot, 1.0, t))


func _goal() -> Array:
	match _state:
		"ready":
			return _ready_pose()
		"run":
			return _run_pose()
		"jump":
			var launch := [Vector2(-3, 1), 0.35, Vector2(16, 22), Vector2(-20, 34),
				Vector2(23, -24), Vector2(-14, -1), -0.20, 0.45, -0.12, TORSO, -1.0, -1.0]
			var apex := [Vector2(-3, 0), 0.12, Vector2(22, 9), Vector2(-12, 27),
				Vector2(16, -29), Vector2(-16, -6), 0.10, 0.60, -0.04, TORSO, -1.0, -1.0]
			return _mix(launch, apex, smoothstep(0.0, 1.0, _param))
		"fall":
			var float_pose := [Vector2(-3, 0), 0.06, Vector2(21, 14), Vector2(-10, 31),
				Vector2(24, -20), Vector2(-23, -13), 0.12, 0.40, -0.04, TORSO, -1.0, -1.0]
			var pre_land := [Vector2(-3, 0), 0.24, Vector2(15, 34), Vector2(-8, 32),
				Vector2(23, -3), Vector2(-19, -4), -0.12, 0.14, -0.02, TORSO, -1.0, -1.0]
			return _mix(float_pose, pre_land, smoothstep(0.0, 1.0, _param))
		"slide":
			var entry := [Vector2(-3, 13), -0.52, Vector2(25, FOOT_Y), Vector2(7, FOOT_Y),
				Vector2(10, -2), Vector2(-25, 10), 0.0, 0.16, 0.08, 23.0, -1.0, -1.0]
			var low := [Vector2(-3, 25), -1.12, Vector2(30, FOOT_Y), Vector2(13, FOOT_Y),
				Vector2(9, 14), Vector2(-29, 25), 0.0, 0.12, 0.24, 23.0, -1.0, -1.0]
			return _mix(entry, low, smoothstep(0.0, 0.16, _age))
		"roll":
			# Trois poses serrées autour du pivot, avec rotation synchronisée sur ROLL_TIME.
			var enter := [Vector2(-7, 22), 1.0, Vector2(15, 32), Vector2(-8, 33),
				Vector2(17, 28), Vector2(9, 29), 0.10, 0.15, 0.3, 19.0, -1.0, -1.0]
			var tuck := [Vector2(-11, 24), 1.55, Vector2(4, 30), Vector2(-1, 26),
				Vector2(9, 21), Vector2(7, 27), 0.6, 0.8, 0.38, 19.0, 1.0, 1.0]
			var exit_pose := [Vector2(-8, 17), 0.85, Vector2(21, 34), Vector2(-3, 34),
				Vector2(24, 6), Vector2(-12, 18), 0.0, 0.1, -0.12, 22.0, -1.0, -1.0]
			return _three(enter, tuck, exit_pose, _param, 0.53)
		"vault":
			# Prise d'appui, passage groupé, ouverture des jambes : séquence originale.
			var reach := [Vector2(-3, -2), 0.50, Vector2(18, 18), Vector2(-13, 33),
				Vector2(26, -1), Vector2(15, -13), 0.1, 0.3, -0.12, TORSO, -1.0, -1.0]
			var pass_over := [Vector2(-4, -4), 1.05, Vector2(24, 0), Vector2(11, 19),
				Vector2(18, 17), Vector2(5, 15), 0.46, 0.45, -0.28, 22.0, 1.0, 1.0]
			var open := [Vector2(-3, 0), 0.28, Vector2(22, 28), Vector2(-14, 33),
				Vector2(18, -22), Vector2(-17, -6), -0.1, 0.3, -0.1, TORSO, -1.0, -1.0]
			return _three(reach, pass_over, open, _param, 0.47)
		"trick":
			var start := [Vector2(-4, 0), 0.28, Vector2(18, 28), Vector2(-18, 31),
				Vector2(25, -23), Vector2(-12, -7), 0.1, 0.2, -0.1, TORSO, -1.0, -1.0]
			var tuck := [Vector2(-11, 5), 1.50, Vector2(4, 18), Vector2(12, 12),
				Vector2(13, 10), Vector2(11, 15), 0.6, 0.7, 0.15, 21.0, 1.0, 1.0]
			var open := [Vector2(-4, 0), 0.15, Vector2(17, 32), Vector2(-10, 30),
				Vector2(20, -4), Vector2(-22, -5), 0.0, 0.15, 0.0, TORSO, -1.0, -1.0]
			return _three(start, tuck, open, _param, 0.46)
		"stumble":
			var sway := sin(_age * 24.0) * exp(-_age * 4.0)
			var stumble := [Vector2(-6, 8 + _landing * 4), 0.75 + sway * 0.12,
				Vector2(19, FOOT_Y), Vector2(-15, 32), Vector2(30, -4), Vector2(-13, -7),
				0.12, 0.20, 0.06, 23.0, -1.0, -1.0]
			return _mix(stumble, _run_pose(), smoothstep(0.10, 0.64, _age))
		"hang":
			var s := sin(_time * 6.0) * 1.5
			return [Vector2(-4, 5), -0.05, Vector2(9 + s, 32), Vector2(-11 - s, 28),
				Vector2(12, -41), Vector2(17, -39), 0.1, 0.3, -0.06, TORSO, -1.0, -1.0]
		"mantle":
			var pull := [Vector2(-6, 5), 0.42, Vector2(13, 25), Vector2(-10, 33),
				Vector2(19, -39), Vector2(16, -37), 0.1, 0.2, -0.1, TORSO, -1.0, -1.0]
			var over := [Vector2(-7, 4), 0.95, Vector2(23, 10), Vector2(8, 26),
				Vector2(23, -1), Vector2(12, 1), 0.10, 0.3, -0.12, TORSO, 1.0, 1.0]
			return _three(pull, over, _ready_pose(), _param, 0.58)
		"wall":
			var wave := sin(_phase * TAU)
			if _param > 0.15:
				return [Vector2(-7, 2), 0.44, Vector2(16, 9 + wave * 13), Vector2(14, 12 - wave * 13),
					Vector2(23, -26 + wave * 10), Vector2(20, -15 - wave * 10),
					0.55, 0.55, -0.10, TORSO, -1.0, -1.0]
			return [Vector2(-9, 3), 0.22, Vector2(13, 30), Vector2(15, 13),
				Vector2(23, -12), Vector2(15, -30), 0.8, 0.6, 0.04, TORSO, -1.0, -1.0]
		"climb":
			var wave := sin(_phase * TAU)
			return [Vector2(-4, 2), 0.09, Vector2(10, 21 + wave * 12), Vector2(8, 21 - wave * 12),
				Vector2(17, -29 + wave * 11), Vector2(18, -29 - wave * 11),
				0.1, 0.1, -0.07, TORSO, -1.0, -1.0]
		"zip":
			var swing := sin(_time * 5.0) * 2.0
			return [Vector2(-4, 1), 0.04, Vector2(13 + swing, 29), Vector2(-10 + swing, 34),
				Vector2(6, -43), Vector2(14, -42), 0.15, 0.28, -0.05, TORSO, -1.0, -1.0]
	return _idle_pose()


func _process(delta: float) -> void:
	_time += delta
	_age += delta
	_display_speed = lerpf(_display_speed, _speed, 1.0 - exp(-delta * 12.0))
	if _state in ["run", "stumble"]:
		var fast := clampf((_display_speed - 180.0) / 750.0, 0.0, 1.0)
		_phase = fposmod(_phase + delta * lerpf(1.65, 3.7, fast), 1.0)
	elif _state == "wall":
		_phase = fposmod(_phase + delta * 2.4, 1.0)
	elif _state == "climb":
		_phase = fposmod(_phase + delta * clampf(_speed / 185.0, 0.0, 2.5), 1.0)

	# Les figures sont liées au temps physique du mouvement, pas au nombre de frames.
	if _state == "roll":
		rotation = TAU * smoothstep(0.0, 1.0, _param)
		var pivot := Vector2(0, 18)
		position = pivot - pivot.rotated(rotation)
	elif _state == "trick":
		rotation = TAU * smoothstep(0.0, 1.0, _param)
		position = Vector2.ZERO
	else:
		var grounded := _state in ["ready", "idle", "run", "slide", "stumble"]
		var angle := clampf(terrain_angle, -0.45, 0.45) if grounded else 0.0
		rotation = lerp_angle(rotation, angle, 1.0 - exp(-delta * 18.0))
		var pivot := Vector2(0, 40) if grounded else Vector2.ZERO
		position = pivot - pivot.rotated(rotation)

	_landing = move_toward(_landing, 0.0, delta * 3.8)
	var target := _goal()
	# Contact de course précis ; changement de pose amorti lors d'une transition.
	var response := 32.0 if _state in ["run", "vault", "trick", "roll", "slide"] else 22.0
	var weight := 1.0 - exp(-delta * response)
	_pose = _mix(_pose, target, weight)
	queue_redraw()


## IK à deux segments : longueur fixe de la cuisse/tibia (ou bras/avant-bras).
## Retourne le coude/genou et l'extrémité réellement atteignable ; passage amorti entre deux sens de flexion.
func _ik(origin: Vector2, target: Vector2, len_a: float, len_b: float, bend: float) -> PackedVector2Array:
	var offset := target - origin
	var raw := offset.length()
	var dir := offset.normalized() if raw > 0.001 else Vector2.DOWN
	var d := clampf(raw, absf(len_a - len_b) + 0.1, len_a + len_b - 0.1)
	var along := (len_a * len_a - len_b * len_b + d * d) / (2.0 * d)
	var h := sqrt(maxf(len_a * len_a - along * along, 0.0))
	var perpendicular := Vector2(dir.y, -dir.x)
	return PackedVector2Array([origin + dir * along + perpendicular * h * clampf(bend, -1.0, 1.0), origin + dir * d])


func _edge(back: bool) -> Color:
	var color := rim.lerp(jacket.lightened(0.45), 0.24)
	color.a = 0.30 if back else 0.68
	if _sil:
		color = Color(0.55, 0.65, 0.77, 0.24 if back else 0.60)
	return color


func _accent() -> Color:
	return jacket.lightened(0.22) if not _sil else jacket.darkened(0.15)


func _outline(points: PackedVector2Array, fill: Color, edge: Color, width := 1.0) -> void:
	draw_colored_polygon(points, fill)
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, edge, width, true)


func _joints(a: Vector2, b: Vector2, c: Vector2, w1: float, w2: float, fill: Color, edge: Color) -> void:
	# Contours tracés en premier pour souder les segments au niveau de l'articulation.
	draw_line(a, b, edge, w1 + 1.8, true)
	draw_line(b, c, edge, w2 + 1.8, true)
	draw_circle(b, maxf(w1, w2) * 0.47 + 0.9, edge)
	draw_line(a, b, fill, w1, true)
	draw_line(b, c, fill, w2, true)
	draw_circle(b, maxf(w1, w2) * 0.47, fill)


func _shoe(ankle: Vector2, pitch: float, back: bool) -> void:
	var f := Vector2.RIGHT.rotated(pitch)
	var d := Vector2.DOWN.rotated(pitch)
	var pts := PackedVector2Array([
		ankle - f * 4.4 - d * 1.8, ankle + f * 4.0 - d * 2.0,
		ankle + f * 10.0 + d * 2.0, ankle + f * 10.5 + d * 4.7,
		ankle - f * 4.4 + d * 4.7, ankle - f * 5.0 + d * 2.0])
	_outline(pts, DARK if back or _sil else SHADOW, _edge(back), 1.1)
	if not _sil and not back:
		draw_line(ankle - f * 3.2 + d * 4.0, ankle + f * 9.4 + d * 4.0, _accent(), 1.5, true)


func _leg(hip: Vector2, joints: PackedVector2Array, pitch: float, back: bool) -> void:
	var knee := joints[0]
	var ankle := joints[1]
	var fill := DARK if back or _sil else SHADOW
	_joints(hip, knee, ankle, 10.8, 7.3, fill, _edge(back))
	if not back and not _sil:
		draw_line(hip.lerp(knee, 0.20), hip.lerp(knee, 0.72), FABRIC, 2.2, true)
	_shoe(ankle, pitch, back)


func _arm(shoulder: Vector2, joints: PackedVector2Array, back: bool) -> void:
	var elbow := joints[0]
	var hand := joints[1]
	var fill := DARK if back or _sil else FABRIC
	_joints(shoulder, elbow, hand, 7.5, 5.4, fill, _edge(back))
	var side := (hand - elbow).normalized()
	draw_circle(hand + side, 3.1, _edge(back))
	draw_circle(hand + side, 2.35, DARK)
	if not back:
		# Brassard de course asymétrique : distingue les huit concurrents.
		draw_line(shoulder.lerp(elbow, 0.44), shoulder.lerp(elbow, 0.68),
			_accent(), 6.3, true)
		if not _sil:
			draw_line(elbow.lerp(hand, 0.82), hand, PANEL, 5.3, true)


func _draw() -> void:
	if _pose.is_empty():
		return
	var hip: Vector2 = _pose[P.HIP]
	var lean: float = _pose[P.LEAN]
	var up := Vector2(sin(lean), -cos(lean))
	var fwd := Vector2(cos(lean), sin(lean))
	var shoulder := hip + up * float(_pose[P.TORSO_LEN])
	var head_tilt: float = clampf(lean * 0.52 + float(_pose[P.HEAD]), -1.2, 1.2)
	var front_leg := _ik(hip, _pose[P.FOOT_F], THIGH, SHIN, 1.0)
	var back_leg := _ik(hip - fwd * 1.0, _pose[P.FOOT_B], THIGH, SHIN, 1.0)
	var front_arm := _ik(shoulder, _pose[P.HAND_F], ARM, FOREARM, _pose[P.ELBOW_F])
	var back_arm := _ik(shoulder - fwd * 1.3, _pose[P.HAND_B], ARM, FOREARM, _pose[P.ELBOW_B])
	_arm(shoulder - fwd * 1.3, back_arm, true)
	_leg(hip - fwd * 1.0, back_leg, _pose[P.TOE_B], true)

	# Coupe de veste originale : épaules, capuche, taille ajustée et pan arrière.
	var torso := PackedVector2Array([
		shoulder - fwd * 6.2 - up * 0.3, shoulder + fwd * 6.0 + up * 0.8,
		shoulder + fwd * 6.9 - up * 6.8, hip + fwd * 4.8 - up * 2.4,
		hip - fwd * 5.4 - up * 3.0, hip - fwd * 7.7 + up * 8.0,
		shoulder - fwd * 7.2 - up * 4.5])
	_outline(torso, DARK if _sil else SHADOW, _edge(false), 1.2)
	if not _sil:
		var panel := PackedVector2Array([
			shoulder - fwd * 6.3, shoulder - fwd * 1.1,
			hip - fwd * 2.6 + up * 2.0, hip - fwd * 5.2 + up * 3.0])
		draw_colored_polygon(panel, FABRIC)
		draw_line(hip - fwd * 4.8 - up * 1.6, hip + fwd * 3.8 - up * 1.2, _accent(), 1.35, true)
	# Pan de veste : suit la vitesse sans mettre en danger la lisibilité du contour.
	if _state in ["run", "jump", "vault", "fall", "zip", "wall", "slide"]:
		var flutter := sin(_time * 16.0) * 1.6
		var tail := hip - fwd * 6.0
		var cloth := PackedVector2Array([tail + up * 4, tail - up * 2,
			tail - fwd * (6.0 + _display_speed * 0.009) - up * (3.0 + flutter)])
		_outline(cloth, DARK if _sil else FABRIC, _edge(true), 0.7)

	_leg(hip, front_leg, _pose[P.TOE_F], false)

	# La capuche possède une géométrie propre, avec un petit visage de profil en retrait.
	var h := shoulder + up * 7.7 + fwd * 1.5
	var hr := Vector2.RIGHT.rotated(head_tilt)
	var hd := Vector2.DOWN.rotated(head_tilt)
	var hood := PackedVector2Array([
		h - hr * 7.5 + hd * 3.2, h - hr * 7.2 - hd * 3.5,
		h - hr * 3.8 - hd * 7.8, h + hr * 2.5 - hd * 7.2,
		h + hr * 6.0 - hd * 3.3, h + hr * 7.1 + hd * 1.5,
		h + hr * 5.0 + hd * 6.1, h - hr * 4.9 + hd * 7.3])
	_outline(hood, DARK if _sil else FABRIC, _edge(false), 1.1)
	var face := PackedVector2Array([h + hr * 2.8 - hd * 4.4,
		h + hr * 5.1 - hd * 2.0, h + hr * 7.1 + hd * 0.5,
		h + hr * 4.6 + hd * 1.8, h + hr * 3.9 + hd * 4.4,
		h + hr * 1.0 + hd * 5.0])
	draw_colored_polygon(face, DARK)
	if not _sil:
		draw_line(h - hr * 4.8 - hd * 4.0, h - hr * 2.4 - hd * 6.0, PANEL, 1.4, true)
		draw_line(h - hr * 1.5 + hd * 6.0, h - hr * 5.8 + hd * 7.1, _accent(), 1.1, true)
	_arm(shoulder, front_arm, false)
