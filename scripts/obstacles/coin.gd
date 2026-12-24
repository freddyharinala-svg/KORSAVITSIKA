extends Area2D
## Pièce à ramasser.

const LightTex := preload("res://scripts/decor/light_tex.gd")


var _collected := false


func _ready() -> void:
	var circle := CircleShape2D.new()
	circle.radius = 12.0
	var cs := CollisionShape2D.new()
	cs.shape = circle
	add_child(cs)
	var pts := PackedVector2Array()
	for i in 16:
		pts.append(Vector2.from_angle(TAU * i / 16.0) * 10.0)
	var poly := Polygon2D.new()
	poly.color = Color(1.0, 0.8, 0.1)
	poly.polygon = pts
	poly.material = LightTex.unshaded()
	add_child(poly)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _collected or not ("coins" in body) or body.is_ai or body.finished:
		return
	_collected = true
	body.coins += 1
	_sparkle()
	queue_free()


func _sparkle() -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/particles/star_01.png")
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 8
	p.lifetime = 0.45
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 140.0
	p.gravity = Vector2.ZERO
	p.scale_amount_min = 0.025
	p.scale_amount_max = 0.05
	p.color = Color(1.0, 0.85, 0.3)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = mat
	p.position = global_position
	get_parent().add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
