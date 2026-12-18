extends Node
## Décor nocturne d'Antananarivo : ciel, Rova sur sa colline, maisons, jacarandas, immeubles.
## Tout est dessiné par le code (voir layer_draw.gd), sans image.

const LayerDraw := preload("res://scripts/decor/layer_draw.gd")


func _ready() -> void:
	_sky()
	_vignette()
	var pb := ParallaxBackground.new()
	add_child(pb)
	_add_layer(pb, "palace", Vector2(0.12, 1.0), 3200.0)
	_add_layer(pb, "town", Vector2(0.3, 1.0), 2400.0)
	_add_layer(pb, "near", Vector2(0.6, 1.0), 1600.0)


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
