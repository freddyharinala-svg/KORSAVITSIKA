extends Area2D
## Bassin : ralentit fortement le coureur tant qu'il est dedans (fond des fosses).

const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var size := Vector2(300, 40)


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var cs := CollisionShape2D.new()
	cs.shape = rect
	add_child(cs)
	var h := size * 0.5
	var poly := Polygon2D.new()
	poly.color = Color(0.15, 0.45, 0.8, 0.55)
	poly.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	poly.material = LightTex.unshaded()
	add_child(poly)
	var surface := Line2D.new()
	surface.points = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y)])
	surface.width = 3.0
	surface.default_color = Color(0.6, 0.85, 1.0, 0.9)
	surface.material = LightTex.unshaded()
	add_child(surface)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)


func _on_enter(body: Node2D) -> void:
	if "slow_count" in body:
		body.slow_count += 1
		body.splash()


func _on_exit(body: Node2D) -> void:
	if "slow_count" in body:
		body.slow_count = maxi(body.slow_count - 1, 0)
