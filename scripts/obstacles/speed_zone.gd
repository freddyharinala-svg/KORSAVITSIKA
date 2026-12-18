extends Area2D
## Zone d'accélération (chevrons).


const LightTex := preload("res://scripts/decor/light_tex.gd")

@export var size := Vector2(200, 60)
@export var duration := 1.2


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var cs := CollisionShape2D.new()
	cs.shape = rect
	add_child(cs)
	var x := -size.x * 0.5
	while x < size.x * 0.5 - 30.0:
		var chev := Polygon2D.new()
		chev.color = Color(1.0, 0.85, 0.2, 0.7)
		chev.polygon = PackedVector2Array([Vector2(x, -20), Vector2(x + 14, -20), Vector2(x + 30, 0), Vector2(x + 14, 20), Vector2(x, 20), Vector2(x + 16, 0)])
		chev.material = LightTex.unshaded()
		add_child(chev)
		x += 40.0
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("boost"):
		body.boost(duration)
