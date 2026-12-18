extends Area2D
## Ressort / tremplin : propulse le joueur vers le haut.


const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var size := Vector2(60, 20)
@export var force := 1100.0


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var cs := CollisionShape2D.new()
	cs.shape = rect
	add_child(cs)
	var h := size * 0.5
	var poly := Polygon2D.new()
	poly.color = Color(0.2, 0.8, 0.4)
	poly.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	poly.material = LightTex.unshaded()
	add_child(poly)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.velocity.y = -force
