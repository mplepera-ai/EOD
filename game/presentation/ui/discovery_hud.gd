extends Control
## One layout pass produces both the visible controls and the pointer map.
## Text is measured with the same font, pixel size and bounds used for drawing.
const INK := Color("112932")
const PLATE := Color("102b32fb")
const EDGE := Color("72867c")
const PAPER := Color("fff7df")
const GOLD := Color("ffdb91")
const SEA := Color("9fe7d3")
const WARN := Color("ffb38b")
const DIM := Color("bdcbc4")
var font := ThemeDB.fallback_font
var icons := {}
var hits := {}
var regions := []
var paint := []
var overflow := []
var safe := Rect2()
var large := false
var unit := 52.0
var pressed := ""
var page := 0
var pages := 1

func setup(glyphs: Dictionary) -> void:
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var paths := glyphs.duplicate()
	paths["Pause"]="M5 4H10V20H5ZM14 4H19V20H14Z"
	paths["lens"]="M11 23V18Q3 17 3 11Q9 11 11 15V11Q4 10 4 4Q10 5 11 8Q9 4 12 1Q15 4 13 8Q14 5 20 4Q20 10 13 11V15Q15 11 21 11Q21 17 13 18V23Z"
	paths["camera"]="M12 1A11 11 0 1 0 12 23A11 11 0 1 0 12 1ZM12 3A9 9 0 1 0 12 21A9 9 0 1 0 12 3ZM18 6L14 14L6 18L10 10Z"
	for key: String in paths:
		var img := Image.new()
		img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="64" height="64"><path fill="white" fill-rule="evenodd" d="'+paths[key]+'"/></svg>')
		icons[key]=ImageTexture.create_from_image(img)

func hit(point: Vector2) -> String:
	if not safe.has_point(point): return "block"
	for key: String in hits:
		if hits[key].has_point(point): return key
	for r: Rect2 in regions:
		if r.has_point(point): return "block"
	return ""

func plate(r: Rect2, fill := PLATE, edge := EDGE, radius := 15) -> void:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(radius)
	style.set_border_width_all(1)
	style.border_color=edge
	style.bg_color=fill
	paint.append(["plate",style,r])

func panel_rect(r: Rect2) -> void:
	regions.append(r)
	plate(r)
	var style: StyleBoxFlat = paint.back()[1]
	style.shadow_color=Color("091c28a0")
	style.shadow_offset=Vector2(0,3)
	style.shadow_size=5

func measure(s: String, px: int) -> float:
	return font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x

func label(r: Rect2, s: String, px := 15, color := PAPER, centered := false) -> void:
	if s.is_empty(): return
	if large: px+=3
	var width := measure(s,px)
	if width>r.size.x+1 or font.get_height(px)>r.size.y+2: overflow.append([s,r.size,width,font.get_height(px)])
	var start := r.position+Vector2((r.size.x-width)*0.5 if centered else 0,(r.size.y-font.get_height(px))*0.5+font.get_ascent(px))
	paint.append(["text",start.round(),s,px,color])

func icon(key: String, center: Vector2, diameter: float, color: Color) -> void:
	var extent := Vector2.ONE*diameter
	paint.append(["icon",icons[key],Rect2(center-extent/2,extent),color])

func button(key: String, r: Rect2, title: String, active := false, enabled := true) -> void:
	hits[key]=r
	var down := pressed==key and enabled
	plate(r.grow(-3 if down else -2),GOLD if active else Color("30565b") if down else Color("1e4047") if enabled else INK,GOLD if active or down else Color("43626a"),11)
	if title: label(r.grow(-4),title,15,INK if active else PAPER if enabled else DIM,true)

func layout(area: Rect2, state: Dictionary) -> void:
	safe=area
	large=state.large
	unit=48 if area.size.y<425 or area.size.x<790 else 56
	paint.clear()
	hits.clear()
	regions.clear()
	overflow.clear()
	var a := area.grow(-8 if unit==48 else -14)
	var clock_width := minf(243 if state.elapsed.begins_with("After") else 196,a.size.x-unit*4-264)
	var top := Rect2(a.position,Vector2(unit*3+clock_width,unit+8))
	panel_rect(top)
	for i in 3:
		var r := Rect2(top.position+Vector2(4+i*unit,4),Vector2.ONE*unit)
		var speed: String = ["Pause","1x","Fast"][i]
		var on: bool = state.speed==speed
		button(speed,r,["","1×","4×"][i],on)
		if state.busy or state.modal: hits.erase(speed)
		if i==0: icon(speed,r.get_center(),21,INK if on else PAPER)
	var clock_box := Rect2(top.position.x+unit*3+6,top.position.y+3,clock_width-10,(unit+2)/2)
	var status: String=state.time
	if state.queued and state.speed=="Pause": status+=" · "+state.queued
	if measure(status,17 if large else 14)>clock_box.size.x:
		status=state.time+" · Queued"
	label(clock_box,status,14,GOLD,true)
	clock_box.position.y+=clock_box.size.y
	var elapsed: String=state.elapsed
	if measure(elapsed,17 if large else 14)>clock_box.size.x:
		elapsed=elapsed.replace("After the drought  ·  ","After dry ").replace("Dry spell  ·  ","Dry · ")
	label(clock_box,elapsed,14,PAPER,true)
	var right := Rect2(a.end.x-unit-8,a.position.y,unit+8,unit+8)
	panel_rect(right)
	button("help",right.grow(-4),"?" if not state.modal else "×",false,not state.busy)
	if state.busy: hits.erase("help")
	var b := Rect2(right.position.x-242,a.position.y,234,unit+8)
	panel_rect(b)
	var row := Rect2(b.position.x+6,b.position.y+3,80,(unit+2)/2)
	label(row,"Reserve",13,SEA,true)
	row.position.y+=row.size.y
	label(row,state.reserve,15,GOLD,true)
	plate(Rect2(row.end.x+3,b.position.y+11,1,b.size.y-22),EDGE,EDGE,0)
	row.position.x+=90
	row.size.x=133
	label(row,"Devotion  "+str(state.counts.devotion),13)
	row.position.y-=row.size.y
	label(row,"Recognition  "+str(state.counts.recognition),13)
	var start := top.end.y+8
	if state.modal!="":
		menu(Rect2(a.position.x,start,a.size.x,a.end.y-start),state)
		queue_redraw()
		return
	var bottom := a.end.y-unit-12
	var cell_width := clampf(floorf((a.size.x-330)/5),58,84)
	var dock_width := cell_width*5+12
	var w := minf(210,(a.size.x-dock_width-16)*0.5)
	var dock := Rect2(a.get_center().x-dock_width/2,bottom,dock_width,unit+12)
	panel_rect(dock)
	var x := dock.position.x+6
	for key: String in state.powers:
		var r := Rect2(x,bottom+6,cell_width,unit)
		var on: bool = state.power==key
		var wait: int = state.powers[key]
		button(key,r,"",on,wait==0 and not state.busy)
		if state.busy: hits.erase(key)
		var tint := INK if on else DIM if wait or state.busy else GOLD
		var pos := r.get_center()
		var line := str(wait)+"s" if wait>0 else "Low" if wait<0 else str(state.costs[key])
		var extent := measure(line,14 if large else 12)
		var dia := minf(unit-28,cell_width-extent-13)
		var y := pos.y-10
		icon(key,Vector2(pos.x-extent/2-2,y),dia,tint)
		label(Rect2(pos.x+dia/2+2-extent/2,y-10,extent,20),line,11 if large else 12,tint,true)
		label(Rect2(x+2,r.end.y-25,cell_width-4,23),state.labels[key],13,INK if on else DIM if wait else PAPER,true)
		x+=cell_width
	var lens := Rect2(a.position.x,bottom,w,unit+12)
	panel_rect(lens)
	if not state.busy: hits.lens=lens
	var offset := 44 if w>=195 else 10
	if offset>10: icon("lens",lens.position+Vector2(23,lens.size.y/2),26,GOLD)
	var field := Rect2(lens.position+Vector2(offset,4),Vector2(w-offset-4,(lens.size.y-8)/2))
	label(field,state.field,15,GOLD)
	field.position.y+=field.size.y
	label(field,state.soil,14)
	var view := Rect2(a.end.x-unit-12,bottom,unit+12,unit+12)
	panel_rect(view)
	button("camera",view.grow(-6),"",state.camera)
	icon("camera",view.get_center(),28,INK if state.camera else GOLD)
	var middle := Rect2(a.position.x,start,a.size.x,bottom-start-8)
	if state.busy:
		# Keep a readable status even with the one-handed camera pad open.
		var note := {"left":true,"message":state.progress}
		message(middle,note,false)
		if state.camera: camera_pad(middle)
	elif state.camera:
		camera_pad(middle)
	elif state.has("detail"):
		detail(middle,state.detail)
	elif state.has("message"):
		message(middle,state)
	queue_redraw()

func menu(area: Rect2, s: Dictionary) -> void:
	var w := minf(576,area.size.x)
	var r := Rect2(area.get_center()-Vector2(w/2,132),Vector2(w,264))
	panel_rect(r)
	var left := r.position+Vector2(12,10)
	label(Rect2(left,Vector2(w-128,48)),"Island controls",20,GOLD)
	button("close",Rect2(r.end.x-110,left.y,100,48),"Done",true)
	var lines := ["Tap a person or field. Drag empty ground to pan.",
		"Pinch or twist. The compass has zoom and turn buttons.",
		"Pick a power, then a target. Only Confirm spends reserve.",
		"Move a stone by dragging or tapping twice. Cancel exits."]
	for i in lines.size():
		label(Rect2(left+Vector2(0,50+i*23),Vector2(w-22,23)),lines[i],14)
	var entries: Dictionary = s.menu
	var cell := Vector2((w-20)/3,49)
	var index := 0
	for key: String in entries:
		@warning_ignore("integer_division")
		var pos := r.position+Vector2(10,156)+Vector2(index%3,index/3)*cell
		button(key,Rect2(pos,cell),entries[key])
		index+=1

func camera_pad(area: Rect2) -> void:
	var r := Rect2(area.end-Vector2(238,164),Vector2(238,164))
	panel_rect(r)
	var actions := {"in":"Zoom +","out":"Zoom −","left":"Turn left","right":"Turn right","home":"Recenter","close":"Done"}
	var i := 0
	for key: String in actions:
		@warning_ignore("integer_division")
		var pos := r.position+Vector2(6,6)+Vector2(i%2,i/2)*Vector2(113,50)
		button(key,Rect2(pos,Vector2(113,50)),actions[key],key=="close")
		i+=1

func lines_for(copy: String, width: float) -> Array:
	var lines := []
	for paragraph in copy.split("\n"):
		var line := ""
		for word in paragraph.split(" ",false):
			var next := word if line=="" else line+" "+word
			if line!="" and measure(next,18 if large else 15)>width:
				lines.append(line)
				line=word
			else: line=next
		if line!="": lines.append(line)
	return lines

func detail(area: Rect2, d: Dictionary) -> void:
	var w := minf(336,floorf(area.size.x*0.46))
	var step := 25 if large else 22
	var lines := lines_for(d.copy,w-28)
	var capacity := maxi(1,floori((area.size.y-106)/step))
	pages=maxi(1,ceili(float(lines.size())/capacity))
	page=clampi(page,0,pages-1)
	var h := 106+mini(capacity,lines.size())*step
	var r := Rect2(area.position.x if d.left else area.end.x-w,area.end.y-h,w,h)
	panel_rect(r)
	label(Rect2(r.position+Vector2(14,6),Vector2(w-24,34)),d.title,18,WARN if d.invalid else GOLD)
	for i in mini(capacity,lines.size()-page*capacity):
		label(Rect2(r.position+Vector2(14,41+i*step),Vector2(w-28,step)),lines[page*capacity+i],15)
	var keys: Dictionary = d.actions.duplicate()
	if pages>1: keys["more"]="More" if page+1<pages else "First"
	var span := (w-16)/keys.size()
	var x := r.position.x+8
	for key: String in keys:
		var caption: String = "Side" if key=="side" and span<115 else keys[key]
		button(key,Rect2(x,r.end.y-58,span,50),caption,key=="confirm" and d.valid,key!="confirm" or d.valid)
		x+=span

func message(area: Rect2, s: Dictionary, dismissible := true) -> void:
	var w := minf(338,area.size.x*0.47)
	var width := w-73 if dismissible else w-24
	var lines := lines_for(s.message,width)
	var step := 25 if large else 22
	var h := maxf(60,lines.size()*step+16)
	var r := Rect2(area.position.x if s.left else area.end.x-w,area.end.y-h,w,h)
	panel_rect(r)
	for i in lines.size(): label(Rect2(r.position+Vector2(12,8+i*step),Vector2(width,step)),lines[i],15)
	if dismissible: button("dismiss",Rect2(r.end.x-55,r.get_center().y-24,48,48),"×")

func _draw() -> void:
	for op: Array in paint:
		match op[0]:
			"plate": draw_style_box(op[1],op[2])
			"text": draw_string(font,op[1],op[2],HORIZONTAL_ALIGNMENT_LEFT,-1,op[3],op[4])
			"icon": draw_texture_rect(op[1],op[2],false,op[3])
