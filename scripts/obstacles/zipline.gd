extends Area2D
## Tyrolienne : entrer dans la zone d'accroche (départ) pour s'y suspendre.
## « Saut » pour se décrocher. `end` est relatif au départ.

@export var end := Vector2(640, 160)


func _ready() -> void:
	var circle := CircleShape2D.new()
	circle.radius = 45.0
	var cs := CollisionShape2D.new()
	cs.shape = circle
	add_child(cs)
	var line := Line2D.new()
	line.width = 4.0
	line.default_color = Color(0.8, 0.75, 0.6)
	line.points = PackedVector2Array([Vector2.ZERO, end])
	add_child(line)
	var ring := Polygon2D.new()
	ring.color = Color(0.9, 0.7, 0.2)
	var pts := PackedVector2Array()
	for i in 12:
		pts.append(Vector2.from_angle(TAU * i / 12.0) * 9.0)
	ring.polygon = pts
	add_child(ring)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("start_zipline"):
		body.start_zipline(global_position, global_position + end)
