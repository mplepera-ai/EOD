extends CanvasLayer
## Modal inspector for the direct prototype. Clock and camera stay put.
signal closed
const PAPER := "fff3d8"
const GOLD := "ffce7e"
const MINT := "8ae2c0"
const MUTED := "b3cfc5"
const INK := "163733"
var page := Control.new()
var veil := ColorRect.new()
var back: Button
var font: Font
var bold := FontVariation.new()
func _style(color: String, radius := 9) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.set_corner_radius_all(radius)
	return box

func _button(caption: String, rect: Rect2, callback: Callable, toggle := false) -> Button:
	var b := Button.new()
	page.add_child(b)
	b.text = caption
	b.toggle_mode = toggle
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_font_override("font",bold)
	b.add_theme_color_override("font_color",Color(PAPER))
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_pressed_color",Color(INK))
	b.add_theme_color_override("font_hover_pressed_color",Color(INK))
	b.add_theme_stylebox_override("normal",_style("30564e"))
	b.add_theme_stylebox_override("hover",_style("407568"))
	b.add_theme_stylebox_override("pressed",_style(MINT))
	b.add_theme_stylebox_override("hover_pressed",_style("a1f2d4"))
	b.pressed.connect(callback)
	return b

func mount_page(size: Vector2, paint: Callable) -> void:
	hide()
	layer = 5
	font = ThemeDB.fallback_font
	bold.base_font = font
	bold.variation_embolden = 0.7
	add_child(veil)
	veil.color = Color("091e20ad")
	add_child(page)
	page.size = size
	page.draw.connect(paint)
	back = _button("Back to village    ×",Rect2(size.x-210,22,178,40),close)
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var size := get_viewport().get_visible_rect().size
	veil.size = size
	var k := minf(1.0,minf((size.x-24)/page.size.x,(size.y-24)/page.size.y))
	page.scale = Vector2.ONE*k
	page.position = ((size-page.size*k)/2).round()

func close() -> void:
	hide()
	closed.emit()

func _box(x: int, y: int, w: float, h: int, color: String, radius := 10) -> void:
	page.draw_style_box(_style(color,radius),Rect2(x,y,w,h))

func _line(x: int, baseline: int, text: String, pixels: int, tint: String, strong := false, limit := 0) -> void:
	var face: Font = bold if strong else font
	if limit and OS.is_debug_build():
		var text_width := face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
		assert(text_width<=limit,text)
	page.draw_string(face,Vector2(x,baseline),text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color(tint))
