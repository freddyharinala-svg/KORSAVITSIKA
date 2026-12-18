extends StaticBody2D
## Rampe montante vers la droite. L'origine est le coin bas-gauche.

const Surface := preload("res://scripts/decor/surface.gd")

@export var size := Vector2(240, 100)


func _ready() -> void:
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x, -size.y)])
	var cp := CollisionPolygon2D.new()
	cp.polygon = pts
	add_child(cp)
	var poly := Polygon2D.new()
	poly.polygon = pts
	Surface.apply(poly, 3, global_position)
	add_child(poly)
	var occ := LightOccluder2D.new()
	var op := OccluderPolygon2D.new()
	op.polygon = pts
	occ.occluder = op
	add_child(occ)
