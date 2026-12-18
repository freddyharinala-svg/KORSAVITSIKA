extends StaticBody2D
## Plateforme fragile : disparaît 0,4 s après qu'on marche dessus, revient 2 s plus tard.

const Surface := preload("res://scripts/decor/surface.gd")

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
	_poly.polygon = Surface.rect_pts(size)
	Surface.apply(_poly, 1, Vector2.ZERO)
	_poly.color = Color(0.85, 0.75, 0.65)
	add_child(_poly)
	# Fissures : elles disparaissent avec la plateforme.
	for cx in [-0.25, 0.2]:
		var crack := Line2D.new()
		crack.width = 1.6
		crack.default_color = Color(0.05, 0.03, 0.02, 0.9)
		crack.points = PackedVector2Array([Vector2(size.x * cx, -h.y), Vector2(size.x * cx + 5.0, -h.y * 0.3), Vector2(size.x * cx - 4.0, h.y * 0.3), Vector2(size.x * cx + 3.0, h.y)])
		_poly.add_child(crack)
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
