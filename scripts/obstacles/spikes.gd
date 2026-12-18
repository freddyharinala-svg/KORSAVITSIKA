extends Area2D
## Pics : tuent le joueur (retour au départ).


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
		tri.color = Color(0.9, 0.2, 0.2)
		tri.polygon = PackedVector2Array([Vector2(x0, size.y * 0.5), Vector2(x0 + TOOTH * 0.5, -size.y * 0.5), Vector2(x0 + TOOTH, size.y * 0.5)])
		tri.material = LightTex.unshaded()
		add_child(tri)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
