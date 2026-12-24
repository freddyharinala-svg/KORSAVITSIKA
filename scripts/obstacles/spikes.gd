extends Area2D
## Obstacle : pénalité de vitesse, sans interrompre la course.


const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var size := Vector2(120, 30)
const TOOTH := 30.0


func _ready() -> void:
	add_to_group("hazard")
	var rect := RectangleShape2D.new()
	rect.size = Vector2(size.x - 10.0, size.y - 6.0)
	var cs := CollisionShape2D.new()
	cs.shape = rect
	cs.position.y = 3.0
	add_child(cs)
	var count := int(size.x / TOOTH)
	for i in count:
		var x0 := -size.x * 0.5 + i * TOOTH
		var tri := Polygon2D.new()
		tri.color = Color(0.66, 0.68, 0.74)
		tri.polygon = PackedVector2Array([Vector2(x0, size.y * 0.5), Vector2(x0 + TOOTH * 0.5, -size.y * 0.5), Vector2(x0 + TOOTH, size.y * 0.5)])
		add_child(tri)
		var tip := Polygon2D.new()
		tip.color = Color(0.9, 0.25, 0.2)
		tip.polygon = PackedVector2Array([Vector2(x0 + TOOTH * 0.5, -size.y * 0.5), Vector2(x0 + TOOTH * 0.5 + 3.0, -size.y * 0.5 + 8.0), Vector2(x0 + TOOTH * 0.5 - 3.0, -size.y * 0.5 + 8.0)])
		tip.material = LightTex.unshaded()
		add_child(tip)
	var plate := Polygon2D.new()
	plate.color = Color(0.18, 0.18, 0.22)
	plate.polygon = PackedVector2Array([Vector2(-size.x * 0.5, size.y * 0.5 - 5.0), Vector2(size.x * 0.5, size.y * 0.5 - 5.0), Vector2(size.x * 0.5, size.y * 0.5), Vector2(-size.x * 0.5, size.y * 0.5)])
	add_child(plate)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("hit_obstacle"):
		body.hit_obstacle()
