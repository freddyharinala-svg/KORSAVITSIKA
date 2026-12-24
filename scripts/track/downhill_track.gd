extends Node2D
## Circuit original : quatre secteurs de descente continue, de la haute ville aux ruelles basses.
## Les mêmes points décrivent la géométrie physique, le décor et le profil de progression.

const Surface := preload("res://scripts/decor/surface.gd")
const LightTex := preload("res://scripts/decor/light_tex.gd")
const Block := preload("res://scripts/obstacles/block.gd")
const Coin := preload("res://scripts/obstacles/coin.gd")
const Spring := preload("res://scripts/obstacles/spring.gd")
const Ramp := preload("res://scripts/obstacles/ramp.gd")
const SpeedZone := preload("res://scripts/obstacles/speed_zone.gd")
const Boost := preload("res://scripts/obstacles/boost.gd")
const Hazard := preload("res://scripts/obstacles/spikes.gd")
const Water := preload("res://scripts/obstacles/water.gd")
const Zipline := preload("res://scripts/obstacles/zipline.gd")
const Ladder := preload("res://scripts/obstacles/ladder.gd")
const Fragile := preload("res://scripts/obstacles/fragile.gd")
const Finish := preload("res://scripts/obstacles/finish.gd")

const START_X := 100.0
const FINISH_X := 16900.0
const PIXELS_PER_METER := 60.0
const SECTORS := ["Hautes terrasses", "Ruelles en cascade", "Passage des toits", "Sprint des remparts"]
const BOUNDARIES := [START_X, 3850.0, 7850.0, 12000.0, FINISH_X]
const ACCENTS := [Color("#ffc078"), Color("#80d9cf"), Color("#8caeff"), Color("#ffab70")]

const PROFILE := [
	Vector2(-900, 0), Vector2(950, 0), Vector2(1350, 70), Vector2(2000, 360),
	Vector2(2350, 410), Vector2(2800, 410), Vector2(3300, 580), Vector2(4100, 580),
	Vector2(4700, 840), Vector2(5050, 840), Vector2(5400, 950), Vector2(5700, 950),
	Vector2(6100, 1080), Vector2(6550, 1080), Vector2(7100, 1260),
	Vector2(8050, 1260), Vector2(8600, 1380), Vector2(9200, 1640), Vector2(9580, 1640),
	Vector2(10100, 1800), Vector2(10500, 1800), Vector2(11000, 1990), Vector2(11450, 1990),
	Vector2(12000, 2070), Vector2(12300, 2070), Vector2(12900, 2350), Vector2(13500, 2460),
	Vector2(13850, 2460), Vector2(14450, 2740), Vector2(14850, 2820), Vector2(15200, 2820),
	Vector2(15800, 3050), Vector2(16200, 3050), Vector2(16800, 3200), Vector2(17900, 3200)
]


func _ready() -> void:
	add_to_group("downhill_track")
	_build_terrain()
	_build_challenges()
	_build_waypoints()


func ground_y(x: float) -> float:
	for i in range(1, PROFILE.size()):
		var a: Vector2 = PROFILE[i - 1]
		var b: Vector2 = PROFILE[i]
		if x <= b.x:
			return lerpf(a.y, b.y, clampf((x - a.x) / (b.x - a.x), 0.0, 1.0))
	return PROFILE[-1].y


func slope_at(x: float) -> float:
	for i in range(1, PROFILE.size()):
		var a: Vector2 = PROFILE[i - 1]
		var b: Vector2 = PROFILE[i]
		if x < b.x:
			return atan2(b.y - a.y, b.x - a.x)
	return 0.0


func progress_at(x: float) -> float:
	return clampf((x - START_X) / (FINISH_X - START_X), 0.0, 1.0)


func remaining_m(x: float) -> int:
	return int(ceil(maxf(FINISH_X - x, 0.0) / PIXELS_PER_METER))


func sector_at(x: float) -> int:
	for i in range(1, SECTORS.size()):
		if x < BOUNDARIES[i]:
			return i - 1
	return SECTORS.size() - 1


func sector_name(x: float) -> String:
	return SECTORS[sector_at(x)]


func _build_terrain() -> void:
	var terrain := StaticBody2D.new()
	terrain.name = "Terrain"
	terrain.z_index = -1
	add_child(terrain)
	# Un seul contour de collision : aucune marche parasite aux jonctions entre pentes.
	var outline := PackedVector2Array(PROFILE)
	outline.append(Vector2(PROFILE[-1].x, 5100))
	outline.append(Vector2(PROFILE[0].x, 5100))
	var collision := CollisionPolygon2D.new()
	collision.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
	collision.polygon = outline
	terrain.add_child(collision)

	# Dalles de pierre texturées et liseré visible, y compris dans les zones sombres.
	for i in range(1, PROFILE.size()):
		var a: Vector2 = PROFILE[i - 1]
		var b: Vector2 = PROFILE[i]
		var section := sector_at((a.x + b.x) * 0.5)
		var accent: Color = ACCENTS[section]
		var face := Polygon2D.new()
		face.polygon = PackedVector2Array([a, b, b + Vector2(0, 820), a + Vector2(0, 820)])
		Surface.apply(face, 0 if section < 2 else 3, Vector2.ZERO)
		face.color = Color(0.48, 0.51, 0.62).lerp(accent, 0.12)
		terrain.add_child(face)
		var band := Polygon2D.new()
		band.polygon = PackedVector2Array([a, b, b + Vector2(0, 30), a + Vector2(0, 30)])
		band.color = Color(0.11, 0.15, 0.22)
		terrain.add_child(band)
		var edge := Line2D.new()
		edge.points = PackedVector2Array([a, b])
		edge.width = 3.5
		edge.default_color = accent
		edge.material = LightTex.unshaded()
		terrain.add_child(edge)
		var stone := Line2D.new()
		stone.points = PackedVector2Array([a + Vector2(0, 30), b + Vector2(0, 30)])
		stone.width = 2.0
		stone.default_color = accent.darkened(0.55)
		terrain.add_child(stone)


func _make(type: String, script: Script, pos: Vector2, props := {}) -> Node2D:
	var node := ClassDB.instantiate(type) as Node2D
	node.set_script(script)
	node.position = pos
	for key in props:
		node.set(key, props[key])
	add_child(node)
	return node


func _block(x: float, h: float, w: float, material_kind := 1) -> void:
	_make("StaticBody2D", Block, Vector2(x, ground_y(x) - h * 0.5),
		{"size": Vector2(w, h), "material_kind": material_kind})


func _beam(x: float, w: float) -> void:
	# 56 px disponibles sous la poutre, assez pour la glissade, pas pour courir debout.
	_make("StaticBody2D", Block, Vector2(x, ground_y(x) - 73.0),
		{"size": Vector2(w, 34), "material_kind": 2})


func _raised(x: float, height: float, width: float) -> void:
	_make("StaticBody2D", Block, Vector2(x, ground_y(x) - height),
		{"size": Vector2(width, 26), "material_kind": 3})


func _coins(x: float, length: float, count: int, elevation := 62.0, arch := 0.0) -> void:
	for i in count:
		var f := float(i) / maxf(float(count - 1), 1.0)
		var px := x + f * length
		_make("Area2D", Coin, Vector2(px, ground_y(px) - elevation - sin(f * PI) * arch))


func _spring(x: float, force := 990.0) -> void:
	_make("Area2D", Spring, Vector2(x, ground_y(x) - 10), {"force": force})


func _speed(x: float, duration := 1.2) -> void:
	_make("Area2D", SpeedZone, Vector2(x, ground_y(x) - 30), {"duration": duration})


func _build_challenges() -> void:
	# 1. Les hautes terrasses : apprentissage, caisse, pente, glissade.
	_coins(320, 200, 5)
	_block(720, 64, 54)
	_coins(650, 180, 5, 100, 66)
	_coins(1400, 460, 7)
	_beam(2570, 160)
	_speed(3480)
	_coins(3370, 300, 6)
	# 2. Rues en cascade : courses en pente, petites réceptions, options en hauteur.
	_spring(4850)
	_raised(5280, 250, 220)
	_coins(5150, 240, 5, 290)
	_make("Area2D", Water, Vector2(5540, ground_y(5540) - 18), {"size": Vector2(125, 36)})
	_block(6250, 55, 55, 4)
	_coins(6160, 180, 5, 92, 55)
	_beam(7600, 175)
	# 3. Passage des toits : trajet au sol toujours possible ; raccourci par le haut.
	_spring(9400, 1100.0)
	_raised(9650, 245, 220)
	_raised(9880, 275, 190)
	_make("StaticBody2D", Fragile, Vector2(10130, ground_y(10130) - 260),
		{"size": Vector2(170, 24)})
	_make("Area2D", Zipline, Vector2(10080, ground_y(10080) - 380),
		{"end": Vector2(650, 285)})
	_make("Area2D", Boost, Vector2(9890, ground_y(9890) - 333))
	_coins(9550, 420, 7, 305, 30)
	_make("Area2D", Ladder, Vector2(11280, ground_y(11280) - 135),
		{"size": Vector2(70, 270)})
	_raised(11400, 270, 240)
	_coins(11310, 170, 4, 310)
	# 4. Remparts : vitesse, contrôle et dernier sprint.
	_coins(12400, 480, 7)
	_make("Area2D", Hazard, Vector2(13670, ground_y(13670) - 15),
		{"size": Vector2(105, 30)})
	_coins(13570, 200, 5, 85, 67)
	_speed(15020, 1.5)
	_make("StaticBody2D", Ramp, Vector2(15900, ground_y(15900)),
		{"size": Vector2(225, 96)})
	_coins(16040, 360, 7, 130, 120)
	_make("Area2D", Finish, Vector2(FINISH_X, ground_y(FINISH_X) - 240),
		{"size": Vector2(68, 550)})


func _build_waypoints() -> void:
	for i in SECTORS.size():
		var x: float = BOUNDARIES[i] + 180.0
		var p := Vector2(x, ground_y(x))
		var accent: Color = ACCENTS[i]
		var sign := Node2D.new()
		sign.position = p
		sign.z_index = -1
		sign.material = LightTex.unshaded()
		add_child(sign)
		var pole := Line2D.new()
		pole.points = PackedVector2Array([Vector2.ZERO, Vector2(0, -166)])
		pole.width = 5.0
		pole.default_color = Color("#3d4b62")
		sign.add_child(pole)
		var panel := Polygon2D.new()
		panel.polygon = PackedVector2Array([Vector2(-8, -175), Vector2(242, -175),
			Vector2(242, -121), Vector2(-8, -121)])
		panel.color = Color("#102234")
		sign.add_child(panel)
		var label := Label.new()
		label.text = "%d  %s" % [i + 1, SECTORS[i].to_upper()]
		label.position = Vector2(9, -164)
		label.add_theme_font_size_override("font_size", 17)
		label.add_theme_color_override("font_color", accent)
		sign.add_child(label)
