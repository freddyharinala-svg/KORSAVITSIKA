extends StaticBody2D
## Plateforme fragile : disparaît 0,4 s après qu'on marche dessus, revient 2 s plus tard.

@export var size := Vector2(120, 20)

var _triggered := false
var _cs: CollisionShape2D
var _poly: Polygon2D


func _ready() -> void:
	add_to_group("unsafe")
	var rect := RectangleShape2D.new()
	rect.size = size
	_cs = CollisionShape2D.new()
	_cs.shape = rect
	add_child(_cs)
	var h := size * 0.5
	_poly = Polygon2D.new()
	_poly.color = Color(0.7, 0.55, 0.45)
	_poly.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	add_child(_poly)
	var sensor := Area2D.new()
	var srect := RectangleShape2D.new()
	srect.size = Vector2(size.x - 10.0, 8.0)
	var scs := CollisionShape2D.new()
	scs.shape = srect
	scs.position.y = -h.y - 4.0
	sensor.add_child(scs)
	add_child(sensor)
	sensor.body_entered.connect(_on_step)


func _on_step(body: Node2D) -> void:
	if _triggered or not body is CharacterBody2D:
		return
	_triggered = true
	await get_tree().create_timer(0.4).timeout
	_cs.set_deferred("disabled", true)
	_poly.visible = false
	await get_tree().create_timer(2.0).timeout
	_cs.set_deferred("disabled", false)
	_poly.visible = true
	_triggered = false
