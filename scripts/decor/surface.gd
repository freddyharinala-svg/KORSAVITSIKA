extends RefCounted
## Matières réalistes : textures Poly Haven (CC0) avec cartes de relief, éclairées par les lampadaires.
## Types : 0 pavés, 1 bois, 2 tôle à damier, 3 béton, 4 tôle rouge peinte.

const NAMES := {0: "cobble", 1: "wood", 2: "plate", 3: "concrete", 4: "redmetal"}
const TINT := {
	0: Color(0.85, 0.85, 0.95), 1: Color(1.0, 0.92, 0.85), 2: Color(0.9, 0.95, 1.0),
	3: Color(0.9, 0.9, 1.0), 4: Color(1.0, 0.88, 0.88),
}
## Taille (en pixels du jeu) couverte par une répétition de la texture.
const TILE := {0: 256.0, 1: 200.0, 2: 160.0, 3: 300.0, 4: 200.0}

static var _cache := {}


static func canvas_texture(kind: int) -> CanvasTexture:
	if not _cache.has(kind):
		var n: String = NAMES[kind]
		var ct := CanvasTexture.new()
		ct.diffuse_texture = load("res://assets/textures/%s_diff.jpg" % n)
		ct.normal_texture = load("res://assets/textures/%s_nor.jpg" % n)
		ct.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_cache[kind] = ct
	return _cache[kind]


## Habille un polygone. `origin` : position monde de son parent (texture continue d'un bloc à l'autre).
static func apply(poly: Polygon2D, kind: int, origin: Vector2) -> void:
	poly.texture = canvas_texture(kind)
	poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	poly.color = TINT[kind]
	var s: float = 512.0 / TILE[kind]
	var uv := PackedVector2Array()
	for p in poly.polygon:
		uv.append((p + origin) * s)
	poly.uv = uv


static func rect_pts(size: Vector2) -> PackedVector2Array:
	var h := size * 0.5
	return PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)])


## Bandes diagonales (danger) découpées dans `area`.
static func stripes(parent: Node2D, area: PackedVector2Array, color: Color, period: float, width: float, lo: Vector2, hi: Vector2) -> void:
	var x := lo.x - (hi.y - lo.y)
	while x < hi.x:
		var para := PackedVector2Array([
			Vector2(x, hi.y), Vector2(x + width, hi.y),
			Vector2(x + width + (hi.y - lo.y), lo.y), Vector2(x + (hi.y - lo.y), lo.y),
		])
		for piece in Geometry2D.intersect_polygons(area, para):
			var p := Polygon2D.new()
			p.polygon = piece
			p.color = color
			parent.add_child(p)
		x += period


static func dot(parent: Node2D, pos: Vector2, radius: float, color: Color) -> void:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(pos + Vector2.from_angle(TAU * i / 8.0) * radius)
	p.polygon = pts
	p.color = color
	parent.add_child(p)
