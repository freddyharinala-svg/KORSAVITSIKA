extends StaticBody2D
## Bloc solide (sol, caisse, mur, plateforme). Taille, couleur et matière réglables.

const LightTex := preload("res://scripts/decor/light_tex.gd")
const SURFACE := preload("res://shaders/surface.gdshader")

@export var size := Vector2(100, 100)
@export var color := Color(0.5, 0.35, 0.2)
@export var glow := Color(1.0, 0.55, 0.15)
## 0 = pierre, 1 = bois, 2 = métal.
@export var material_kind := 0


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var cs := CollisionShape2D.new()
	cs.shape = rect
	add_child(cs)
	var h := size * 0.5
	var poly := Polygon2D.new()
	poly.color = color
	poly.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	var mat := ShaderMaterial.new()
	mat.shader = SURFACE
	mat.set_shader_parameter("kind", material_kind)
	poly.material = mat
	add_child(poly)
	# Ombres portées des lampadaires.
	var occ := LightOccluder2D.new()
	var op := OccluderPolygon2D.new()
	op.polygon = poly.polygon
	occ.occluder = op
	add_child(occ)
	# Bord néon : dessus toujours, contour complet pour les petits blocs.
	var outline := PackedVector2Array([Vector2(-h.x, h.y), Vector2(-h.x, -h.y), Vector2(h.x, -h.y)])
	if size.x <= 300.0 and size.y <= 160.0:
		outline = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y), Vector2(-h.x, -h.y)])
	var unshaded := LightTex.unshaded()
	for pass_i in 2:
		var line := Line2D.new()
		line.points = outline
		line.width = 7.0 if pass_i == 0 else 2.5
		line.default_color = Color(glow.r, glow.g, glow.b, 0.25 if pass_i == 0 else 1.0)
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.material = unshaded
		add_child(line)
