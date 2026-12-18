extends AnimatableBody2D
## Plateforme mobile : va-et-vient entre sa position et position + travel.

const Surface := preload("res://scripts/decor/surface.gd")

@export var size := Vector2(160, 30)
@export var travel := Vector2(300, 0)
@export var duration := 2.0


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var cs := CollisionShape2D.new()
	cs.shape = rect
	add_child(cs)
	var h := size * 0.5
	var pts := Surface.rect_pts(size)
	var poly := Polygon2D.new()
	poly.polygon = pts
	Surface.apply(poly, 2, Vector2.ZERO)
	add_child(poly)
	var strip := PackedVector2Array([Vector2(-h.x, h.y - 7.0), Vector2(h.x, h.y - 7.0), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	var yellow := Polygon2D.new()
	yellow.polygon = strip
	yellow.color = Color(0.95, 0.75, 0.1)
	add_child(yellow)
	Surface.stripes(self, strip, Color(0.08, 0.08, 0.1), 16.0, 8.0, Vector2(-h.x, h.y - 7.0), Vector2(h.x, h.y))
	var occ := LightOccluder2D.new()
	var op := OccluderPolygon2D.new()
	op.polygon = pts
	occ.occluder = op
	add_child(occ)
	var start := position
	var tw := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position", start + travel, duration)
	tw.tween_property(self, "position", start, duration)
