extends Area2D
## Échelle : maintenir « saut » dans la zone pour grimper, « glisser » pour descendre.

@export var size := Vector2(80, 300)


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var cs := CollisionShape2D.new()
	cs.shape = rect
	add_child(cs)
	var h := size * 0.5
	for sx in [-12.0, 12.0]:
		var rail := Polygon2D.new()
		rail.color = Color(0.42, 0.28, 0.14)
		rail.polygon = PackedVector2Array([Vector2(sx - 3, -h.y), Vector2(sx + 3, -h.y), Vector2(sx + 3, h.y), Vector2(sx - 3, h.y)])
		add_child(rail)
	var y := -h.y + 15.0
	while y < h.y:
		var rung := Polygon2D.new()
		rung.color = Color(0.42, 0.28, 0.14)
		rung.polygon = PackedVector2Array([Vector2(-12, y - 2), Vector2(12, y - 2), Vector2(12, y + 2), Vector2(-12, y + 2)])
		add_child(rung)
		y += 30.0
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if "ladder_count" in body:
		body.ladder_count += 1
		body.ladder_x = global_position.x


func _on_body_exited(body: Node2D) -> void:
	if "ladder_count" in body:
		body.ladder_count -= 1
