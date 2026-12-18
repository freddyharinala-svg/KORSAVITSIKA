extends StaticBody2D
## Rampe montante vers la droite. L'origine est le coin bas-gauche.

@export var size := Vector2(240, 100)


func _ready() -> void:
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x, -size.y)])
	var cp := CollisionPolygon2D.new()
	cp.polygon = pts
	add_child(cp)
	var poly := Polygon2D.new()
	poly.color = Color(0.85, 0.5, 0.2)
	poly.polygon = pts
	add_child(poly)
	var occ := LightOccluder2D.new()
	var op := OccluderPolygon2D.new()
	op.polygon = pts
	occ.occluder = op
	add_child(occ)
