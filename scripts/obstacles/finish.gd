extends Area2D
## Ligne d'arrivée.


const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var size := Vector2(40, 400)


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var cs := CollisionShape2D.new()
	cs.shape = rect
	add_child(cs)
	var h := size * 0.5
	var poly := Polygon2D.new()
	poly.color = Color(0.9, 0.1, 0.2, 0.5)
	poly.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	poly.material = LightTex.unshaded()
	add_child(poly)
	var lbl := Label.new()
	lbl.text = "ARRIVÉE"
	lbl.position = Vector2(-40.0, -h.y)
	add_child(lbl)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("finish_race"):
		body.finish_race()
