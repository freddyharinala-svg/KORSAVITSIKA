extends Area2D
## Corde à balancer. Le nœud est le point d'ancrage ; la poignée est `length` plus bas.
## Entrer dans la zone de la poignée pour s'y suspendre, « saut » pour lâcher.


const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var length := 260.0

var _user: Node2D
var _line: Line2D
var _ring: Polygon2D


func _ready() -> void:
	var circle := CircleShape2D.new()
	circle.radius = 45.0
	var cs := CollisionShape2D.new()
	cs.shape = circle
	cs.position = Vector2(0.0, length)
	add_child(cs)
	_line = Line2D.new()
	_line.width = 3.0
	_line.default_color = Color(0.8, 0.7, 0.5)
	_line.points = PackedVector2Array([Vector2.ZERO, Vector2(0.0, length)])
	add_child(_line)
	_ring = Polygon2D.new()
	_ring.color = Color(0.9, 0.7, 0.2)
	var pts := PackedVector2Array()
	for i in 12:
		pts.append(Vector2.from_angle(TAU * i / 12.0) * 9.0)
	_ring.polygon = pts
	_ring.position = Vector2(0.0, length)
	_ring.material = LightTex.unshaded()
	add_child(_ring)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("start_swing") and body.start_swing(self, global_position, length):
		_user = body


func release() -> void:
	_user = null
	_line.points = PackedVector2Array([Vector2.ZERO, Vector2(0.0, length)])
	_ring.position = Vector2(0.0, length)


func _process(_delta: float) -> void:
	if _user:
		var end := _user.global_position - Vector2(0.0, 40.0) - global_position
		_line.points = PackedVector2Array([Vector2.ZERO, end])
		_ring.position = end
