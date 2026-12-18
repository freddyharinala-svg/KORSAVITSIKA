extends StaticBody2D
## Bloc solide (sol, caisse, mur, plateforme) avec matière réaliste.

const LightTex := preload("res://scripts/decor/light_tex.gd")
const Surface := preload("res://scripts/decor/surface.gd")

@export var size := Vector2(100, 100)
@export var color := Color(0.5, 0.35, 0.2)
@export var glow := Color(1.0, 0.55, 0.15)
## 0 pavés, 1 bois, 2 tôle à damier, 3 béton, 4 tôle rouge peinte.
@export var material_kind := 0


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
	Surface.apply(poly, material_kind, global_position)
	add_child(poly)
	# Ombres portées des lampadaires.
	var occ := LightOccluder2D.new()
	var op := OccluderPolygon2D.new()
	op.polygon = pts
	occ.occluder = op
	add_child(occ)
	_details(pts, h)
	# Fin liseré lumineux sur le dessus.
	var unshaded := LightTex.unshaded()
	for pass_i in 2:
		var line := Line2D.new()
		line.points = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y)])
		line.width = 5.0 if pass_i == 0 else 1.8
		line.default_color = Color(glow.r, glow.g, glow.b, 0.12 if pass_i == 0 else 0.8)
		line.material = unshaded
		add_child(line)


func _details(pts: PackedVector2Array, h: Vector2) -> void:
	var small := size.x <= 160.0 and size.y <= 160.0
	match material_kind:
		1:
			# Caisse : cadre, croix de renfort, clous.
			var dark := Color(0.16, 0.1, 0.06, 0.9)
			if small:
				var inner := h - Vector2(4, 4)
				var frame := Line2D.new()
				frame.points = PackedVector2Array([Vector2(-inner.x, -inner.y), Vector2(inner.x, -inner.y), Vector2(inner.x, inner.y), Vector2(-inner.x, inner.y), Vector2(-inner.x, -inner.y)])
				frame.width = 4.0
				frame.default_color = dark
				add_child(frame)
				var brace := Line2D.new()
				brace.points = PackedVector2Array([Vector2(-inner.x, -inner.y), Vector2(inner.x, inner.y)])
				brace.width = 4.0
				brace.default_color = dark
				add_child(brace)
				for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
					Surface.dot(self, Vector2(c.x * (h.x - 4.0), c.y * (h.y - 4.0)), 1.6, Color(0.55, 0.55, 0.6))
			else:
				var edge := Line2D.new()
				edge.points = PackedVector2Array([Vector2(-h.x, h.y - 2), Vector2(h.x, h.y - 2)])
				edge.width = 3.0
				edge.default_color = Color(0.1, 0.07, 0.04, 0.8)
				add_child(edge)
		2:
			# Poutre métallique : rivets et bande de danger en bas.
			var strip := PackedVector2Array([Vector2(-h.x, h.y - 10), Vector2(h.x, h.y - 10), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
			var base := Polygon2D.new()
			base.polygon = strip
			base.color = Color(0.95, 0.75, 0.1)
			add_child(base)
			Surface.stripes(self, strip, Color(0.08, 0.08, 0.1), 20.0, 10.0, Vector2(-h.x, h.y - 10), Vector2(h.x, h.y))
			var x := -h.x + 10.0
			while x < h.x - 6.0:
				Surface.dot(self, Vector2(x, -h.y + 7.0), 1.8, Color(0.2, 0.2, 0.24))
				x += 24.0
		4:
			# Barrière : bandes blanches et rouges.
			Surface.stripes(self, pts, Color(0.92, 0.92, 0.92, 0.88), 22.0, 11.0, Vector2(-h.x, -h.y), Vector2(h.x, h.y))
