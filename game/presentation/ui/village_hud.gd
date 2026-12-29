extends "res://presentation/ui/discovery_hud.gd"
## A compact field notebook on the opposite side of the selected figure.
## The same rectangles serve the screen, touch and mouse.
const TRIM = ["7b372b","ffca61","337269","f49850","dddebd"]
var captions:={}

func layout(area: Rect2, state: Dictionary) -> void:
	captions.clear()
	super.layout(area,state)

func portrait(center: Vector2, person: int) -> void:
	plate(Rect2(center-Vector2(20,20),Vector2(40,40)),Color("254751"),Color("5a7c77"),20)
	if not person:
		for i in 3:
			var size:=Vector2(26-6*i,7)
			plate(Rect2(center+Vector2(-size.x/2,6-8*i),size),[Color("b39372"),Color("d9bb92"),GOLD][i],INK,3)
		return
	var trim:=Color(TRIM[person%5])
	plate(Rect2(center+Vector2(-12,5),Vector2(24,11)),trim,INK,5)
	plate(Rect2(center+Vector2(-9,-9),Vector2(18,18)),Color("d59862"),INK,7)
	plate(Rect2(center+Vector2(-10,-13),Vector2(20,10)),Color("663d29"),INK,5)
	plate(Rect2(center+Vector2(-11,-9),Vector2(22,5)),trim,INK,3)
	if person%3==0: plate(Rect2(center+Vector2(-5,-17),Vector2(10,6)),Color("663d29"),INK,3)
	for side in [-1,1]: plate(Rect2(center+Vector2(side*4-1,-1),Vector2(2,3)),INK,INK,1)

func detail(area: Rect2, d: Dictionary) -> void:
	if not d.has("chapter"):
		super.detail(area,d)
		return
	var w:=minf(408,floorf(area.size.x*0.46))
	var step:=25 if large else 22
	var lines:=lines_for(d.copy,w-32)
	var capacity:=clampi(floori((area.size.y-118)/step),1,12)
	pages=maxi(1,ceili(float(lines.size())/capacity))
	page=clampi(page,0,pages-1)
	var h:=118+mini(capacity,lines.size())*step
	var r:=Rect2(area.position.x if d.left else area.end.x-w,area.end.y-h,w,h)
	panel_rect(r)
	var p:=r.position
	portrait(p+Vector2(32,29),d.face)
	var head_width:=w-116
	label(Rect2(p+Vector2(60,4),Vector2(head_width,26)),d.title,16,GOLD)
	var sub: String=d.chapter
	if pages>1: sub+="  ·  %d/%d"%[page+1,pages]
	var px:=13
	while px>10 and measure(sub,px+int(large)*3)>head_width: px-=1
	if measure(sub,px+int(large)*3)>head_width: sub=sub.replace(" household","")
	label(Rect2(p+Vector2(60,28),Vector2(head_width,23)),sub,px,SEA)
	button("close",Rect2(r.end.x-54,p.y+4,48,48),"×")
	captions.close="Close"
	plate(Rect2(p+Vector2(14,54),Vector2(w-28,1)),Color("416263"),Color("416263"),0)
	for i in mini(capacity,lines.size()-page*capacity):
		var k:=page*capacity+i
		var line: String=lines[k]
		var color:=PAPER if k==0 else SEA if " → " in line or "used it" in line else Color("d7e4d9")
		label(Rect2(p+Vector2(16,59+i*step),Vector2(w-32,step)),line,15,color)
	var keys: Dictionary=d.actions.duplicate()
	keys.erase("close")
	if pages>1: keys.more="More" if page+1<pages else "First"
	var span:=(w-14)/maxi(1,keys.size())
	var x:=p.x+7
	for key: String in keys:
		var title: String=keys[key]
		captions[key]=title
		var size:=15
		while size>11 and measure(title,size+int(large)*3)>span-8: size-=1
		if measure(title,size+int(large)*3)>span-8:
			title={"newer":"›","older":"‹","back":"‹","next":"›","another":"Next","account":"Recall","values":"Levels","follow":"View"}.get(key,title)
		var box:=Rect2(x,r.end.y-55,span,49)
		var strong:=key in ["why","account","builders","follow"]
		button(key,box,"",strong)
		label(box.grow(-3),title,size,INK if strong else PAPER,true)
		x+=span
