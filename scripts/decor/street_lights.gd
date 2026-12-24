extends Node2D
## Lampadaires du parcours : vraies lumières 2D avec ombres portées.

const LightTex := preload("res://scripts/decor/light_tex.gd")
## Zones sans lampadaire : trous du sol et gros blocs.
const SKIP := [
	Vector2(2300, 2540), Vector2(3040, 3340), Vector2(5400, 6000), Vector2(6400, 7200),
	Vector2(7770, 7830), Vector2(8290, 8510), Vector2(12150, 13050), Vector2(14000, 14420),
]

@export var spacing := 520.0
@export var start := 300.0
@export var finish := 15800.0


func _ready() -> void:
	z_index = -1
	var tex := LightTex.radial(256)
	var track := get_tree().get_first_node_in_group("downhill_track")
	var x := start
	var end_x: float = track.FINISH_X if track else finish
	while x < end_x:
		if track or not _skipped(x):
			_lamp(x, tex, track.ground_y(x) if track else 0.0)
		x += spacing


func _skipped(x: float) -> bool:
	for r: Vector2 in SKIP:
		if x > r.x - 40.0 and x < r.y + 40.0:
			return true
	return false


func _lamp(x: float, tex: Texture2D, base_y: float) -> void:
	var dark := Color(0.07, 0.06, 0.1)
	var pole := Polygon2D.new()
	pole.color = dark
	pole.position.y = base_y
	pole.polygon = PackedVector2Array([Vector2(x - 2.5, -150.0), Vector2(x + 2.5, -150.0), Vector2(x + 2.5, 0.0), Vector2(x - 2.5, 0.0)])
	add_child(pole)
	var arm := Line2D.new()
	arm.width = 4.0
	arm.position.y = base_y
	arm.default_color = dark
	arm.points = PackedVector2Array([Vector2(x, -150.0), Vector2(x + 18.0, -158.0)])
	add_child(arm)
	var bulb_pos := Vector2(x + 18.0, base_y - 158.0)
	var glow := Sprite2D.new()
	glow.texture = tex
	glow.position = bulb_pos
	glow.scale = Vector2(0.45, 0.45)
	glow.modulate = Color(1.0, 0.72, 0.35, 0.35)
	glow.material = LightTex.unshaded()
	add_child(glow)
	var bulb := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 12:
		pts.append(bulb_pos + Vector2.from_angle(TAU * i / 12.0) * 6.0)
	bulb.polygon = pts
	bulb.color = Color(1.0, 0.92, 0.65)
	bulb.material = LightTex.unshaded()
	add_child(bulb)
	var light := PointLight2D.new()
	light.texture = tex
	light.texture_scale = 3.6
	light.energy = 1.9
	light.color = Color(1.0, 0.72, 0.4)
	light.position = bulb_pos
	light.shadow_enabled = true
	light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	add_child(light)
