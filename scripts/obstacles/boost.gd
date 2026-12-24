extends Area2D
## Bonus éclair : accélération temporaire.


const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var duration := 3.0
var _collected := false


func _ready() -> void:
	var circle := CircleShape2D.new()
	circle.radius = 22.0
	var cs := CollisionShape2D.new()
	cs.shape = circle
	add_child(cs)
	var hex := PackedVector2Array()
	for i in 6:
		hex.append(Vector2.from_angle(TAU * i / 6.0) * 22.0)
	var poly := Polygon2D.new()
	poly.color = Color(1.0, 0.6, 0.1)
	poly.polygon = hex
	poly.material = LightTex.unshaded()
	add_child(poly)
	var bolt := Polygon2D.new()
	bolt.color = Color(1.0, 0.95, 0.4)
	bolt.polygon = PackedVector2Array([Vector2(4, -16), Vector2(-9, 3), Vector2(-1, 3), Vector2(-4, 16), Vector2(9, -4), Vector2(1, -4)])
	bolt.material = LightTex.unshaded()
	add_child(bolt)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("boost") and not body.is_ai and not body.finished and not _collected:
		_collected = true
		body.boost(duration)
		queue_free()
