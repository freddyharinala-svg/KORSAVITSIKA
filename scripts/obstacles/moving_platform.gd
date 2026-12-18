extends AnimatableBody2D
## Plateforme mobile : va-et-vient entre sa position et position + travel.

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
	var poly := Polygon2D.new()
	poly.color = Color(0.3, 0.6, 0.9)
	poly.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	add_child(poly)
	var start := position
	var tw := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position", start + travel, duration)
	tw.tween_property(self, "position", start, duration)
