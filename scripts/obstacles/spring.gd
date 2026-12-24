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
	var steel := Color(0.72, 0.74, 0.8)
	# Base, spirale et plateau.
	var base := Polygon2D.new()
	base.color = Color(0.2, 0.2, 0.24)
	base.polygon = PackedVector2Array([Vector2(-h.x, h.y - 4.0), Vector2(h.x, h.y - 4.0), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	add_child(base)
	var coil := Line2D.new()
	coil.width = 2.5
	coil.default_color = steel
	var pts := PackedVector2Array()
	var n := 6
	for k in n + 1:
		var t := float(k) / n
		pts.append(Vector2(h.x * 0.6 * (1.0 if k % 2 == 0 else -1.0), lerpf(h.y - 4.0, -h.y + 4.0, t)))
	coil.points = pts
	add_child(coil)
	var top := Polygon2D.new()
	top.color = Color(0.85, 0.7, 0.15)
	top.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, -h.y + 4.0), Vector2(-h.x, -h.y + 4.0)])
	top.material = LightTex.unshaded()
	add_child(top)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not ("finished" in body and body.finished):
		body.velocity.y = -force
