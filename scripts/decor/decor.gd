extends Node
## Décor nocturne d'Antananarivo : ciel, Rova sur sa colline, maisons, jacarandas, immeubles.
## Tout est dessiné par le code (voir layer_draw.gd), sans image.

const LayerDraw := preload("res://scripts/decor/layer_draw.gd")

@export var descent_mode := false


func _ready() -> void:
	_sky()
	_vignette()
	var pb := ParallaxBackground.new()
	add_child(pb)
	# Photos libres d'Antananarivo (voir assets/CREDITS.md), passées en nuit.
	_add_photo(pb, "res://assets/backgrounds/city_night.jpg", 0.08, 0.9, 40.0)
	_add_photo(pb, "res://assets/backgrounds/rova_hill_night.webp", 0.22, 0.8, 90.0)
	_add_layer(pb, "near", Vector2(0.6, 0.035 if descent_mode else 1.0), 1600.0)


func _vignette() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 2
	add_child(cl)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.45, 1.0])
	grad.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.5)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.9)
	tex.width = 256
	tex.height = 256
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(rect)


func _sky() -> void:
	var cl := CanvasLayer.new()
	cl.layer = -110
	add_child(cl)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([Color(0.03, 0.03, 0.12), Color(0.17, 0.09, 0.32), Color(0.45, 0.22, 0.42)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	tex.width = 8
	tex.height = 256
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(rect)
	var stars := Node2D.new()
	stars.set_script(LayerDraw)
	stars.set("kind", "stars")
	cl.add_child(stars)


## Bande de photo qui défile et se répète (l'image est déjà symétrique aux jonctions).
func _add_photo(pb: ParallaxBackground, path: String, motion_x: float, scale: float, bottom_y: float) -> void:
	var tex: Texture2D = load(path)
	var layer := ParallaxLayer.new()
	layer.motion_scale = Vector2(motion_x, 0.015 if descent_mode else 1.0)
	layer.motion_mirroring = Vector2(tex.get_width() * scale, 0.0)
	pb.add_child(layer)
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = false
	spr.scale = Vector2(scale, scale)
	spr.position = Vector2(0.0, bottom_y - tex.get_height() * scale)
	layer.add_child(spr)


func _add_layer(pb: ParallaxBackground, kind: String, scale: Vector2, period: float) -> void:
	var layer := ParallaxLayer.new()
	layer.motion_scale = scale
	layer.motion_mirroring = Vector2(period, 0.0)
	pb.add_child(layer)
	var d := Node2D.new()
	d.set_script(LayerDraw)
	d.set("kind", kind)
	d.set("period", period)
	layer.add_child(d)
