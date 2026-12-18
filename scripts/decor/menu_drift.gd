extends Node2D
## Fait défiler lentement le décor derrière le menu (caméra qui avance toute seule, sol de pavés).

const Surface := preload("res://scripts/decor/surface.gd")

var _cam: Camera2D
var _ground: Polygon2D


func _ready() -> void:
	_cam = Camera2D.new()
	_cam.position = Vector2(640.0, -170.0)
	add_child(_cam)
	_ground = Polygon2D.new()
	_ground.polygon = PackedVector2Array([Vector2(-900, 0), Vector2(900, 0), Vector2(900, 600), Vector2(-900, 600)])
	_ground.z_index = 1
	add_child(_ground)
	Surface.apply(_ground, 0, Vector2.ZERO)
	var line := Line2D.new()
	line.points = PackedVector2Array([Vector2(-900, 0), Vector2(900, 0)])
	line.width = 3.0
	line.default_color = Color(1.0, 0.6, 0.2, 0.8)
	_ground.add_child(line)


func _process(delta: float) -> void:
	_cam.position.x += 60.0 * delta
	_ground.position.x = floorf(_cam.position.x / 256.0) * 256.0
