extends "res://scripts/Panel.gd"
## Shop artwork comes from the project's supplied design boards.
const ROOMS = [preload("res://art/bay2.jpg"),preload("res://art/bay4.jpg"),preload("res://art/bay3.jpg")]
const NOTES = ["Applies to your next run   •   Rescue catches one fall","Choose your suit color","Choose a mech to follow you","Gardens decorate   •   Habitat adds starting gold   •   Observatory opens Aurora"]
var page := 0
func _draw() -> void:
	buttons.clear()
	if not game.is_node_ready(): return
	if page==3:
		builder()
		return
	var data=game.data
	var cx := w*.5
	var cy := h*.5
	var unit := minf(w/1280.,h/720.)
	var span := Vector2(1280,720)*unit
	draw_rect(Rect2(0,0,w,h),Color("110a30e8"))
	draw_texture_rect(ROOMS[page],Rect2((Vector2(w,h)-span)*.5,span),false)
	label(["BOOSTERS","DRESSING ROOM","MECH BAY","CITY WORKS"][page],cx,cy-span.y*.39,45,CYAN,true)
	label("%d GOLD" % data.bank,134,59,28,GOLD)
	button("back","‹  Back",w-115,58,174)
	var count: int=data.ITEMS[page].size()
	for i in count:
		var x: float = cx+(i-(count-1)*.5)*[278.,215.,278.,276.][page]*unit
		var y := cy+span.y*.245
		if page==1: draw_circle(Vector2(x,y-86),21,Color(game.runner.COLORS[i]))
		label(data.ITEMS[page][i],x,y-39,24,GOLD)
		button("item"+str(i),data.status(page,i),x,y+23,191,61,true,23)
	label(NOTES[page],cx,cy+span.y*.43,22)
	if page==2 and data.pet>=0: button("remove","Unequip",w-140,h-53,203,54)
	toast()

const ICONS=[preload("res://art/Plot0.svg"),preload("res://art/Plot1.svg"),preload("res://art/Plot2.svg"),preload("res://art/Plot3.svg")]
const BENEFIT=["Bloom across the city","Unlock mech pets","+2 gold every run","Open Aurora route"]
var selected := -1
var plot := -1
var preferred := -1

func open_builder() -> void:
	selected=-1
	plot=-1
	preferred=-1
	frame_site()

func frame_site() -> void:
	var focus: Vector3=game.harbor.get_node("Polar").global_position+Vector3(0,0,1.8)
	game.lens.position=focus+Vector3(0,15,12)*maxf(1.,1.14/game.get_viewport_rect_size())
	game.lens.fov=54
	game.lens.look_at(focus)

func close_builder() -> void:
	if selected>=0:
		game.harbor.preview(selected,game.data.plots[selected],bool(game.data.built&(1<<selected)))
	selected=-1
	game.city_camera()

func occupant(index: int) -> int:
	for i in 4:
		if i!=selected and game.data.built&(1<<i) and game.data.plots[i]==index: return i
	return -1

func build_action(id: String) -> void:
	var data=game.data
	var port=game.harbor
	game.notice_time=0
	if id.begins_with("lot"):
		preferred=id.right(1).to_int()
	elif id.begins_with("pick") or id.begins_with("edit"):
		selected=id.right(1).to_int()
		plot=preferred if preferred>=0 else data.plots[selected]
		preferred=-1
		port.preview(selected,plot,true)
	elif id.begins_with("site") and selected>=0:
		var next:=id.right(1).to_int()
		if occupant(next)>=0: return
		plot=next
		port.preview(selected,plot,true)
	elif id=="cancel":
		close_builder()
		frame_site()
	elif id=="place" and selected>=0:
		if occupant(plot)>=0: return
		if port.local_point(game.runner.position).distance_to(port.local_point(port.to_global(port.site(plot))))<2.4:
			game.say("Move your pilot off this site")
			return
		var moving:=bool(data.built&(1<<selected))
		var other: int=data.plots.find(plot)
		var cost: int=0 if moving else data.PRICES[3][selected]
		if data.bank<cost:
			game.sound("deny")
			game.say("Need %d more gold" % (cost-data.bank))
			return
		if other>=0: data.plots[other]=data.plots[selected]
		data.plots[selected]=plot
		if not moving: data.purchase(3,selected)
		else: data.save()
		port.flags=-1
		game.refresh()
		var model: Node3D=[port.get_node("Garden1"),port.get_node("Bots"),port.get_node("Habitat"),port.get_node("Observatory")][selected]
		model.create_tween().tween_property(model,"position:y",0.,.42).from(2.).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		game.sound("buy")
		game.say(data.ITEMS[3][selected]+(" moved" if moving else " built"))
		selected=-1

func builder() -> void:
	var data=game.data
	var cx:=w*.5
	wallet(data.bank)
	button("back","‹  City",w-113,53,168,56)
	label("POLAR   /   "+("BUILD" if selected<0 else data.ITEMS[3][selected].to_upper()),cx,45,34,GOLD,true)
	label(("Select a building" if preferred<0 else "Site selected   •   Pick a building") if selected<0 else "Choose a glowing site",cx,84,22)
	for i in 5:
		var pt: Vector2=game.lens.unproject_position(game.harbor.to_global(game.harbor.site(i)))
		var taken:=occupant(i)
		if taken>=0:
			if selected<0: buttons["edit"+str(taken)]=Rect2(pt-Vector2(42,60),Vector2(84,85))
			continue
		var current:=(selected>=0 and plot==i) or preferred==i
		var ink:=GOLD if current else CYAN
		var ring:=PackedVector2Array()
		for j in 41:
			var a:=TAU*j/40.
			ring.append(pt+Vector2(cos(a)*57,sin(a)*31))
		draw_polyline(ring,INK,7,true)
		draw_polyline(ring,ink,3,true)
		if not current or selected<0:
			draw_circle(pt,20,Color("1a134cde"))
			label("+",pt.x,pt.y-2,31,ink)
		buttons[("site" if selected>=0 else "lot")+str(i)]=Rect2(pt-Vector2(50,32),Vector2(100,64))
	if selected<0:
		for i in 4:
			var id:="pick"+str(i)
			var x:=cx+(i-1.5)*282.
			var y:=h-91.-(7 if hover==id else 0)
			var rect:=Rect2(x-134,y-69,268,138)
			buttons[id]=rect
			var edge:=Color(["ff90bb","72efff","ffc164","cdb0ff"][i])
			panel(rect.grow(5),INK,INK)
			panel(rect,Color("332768"),GOLD if hover==id else edge)
			draw_texture_rect(ICONS[i],Rect2(x-132,y-54,108,108),false)
			label(data.ITEMS[3][i],x+43,y-38,23,edge)
			label(BENEFIT[i],x+43,y-10,17)
			var built:=bool(data.built&(1<<i))
			panel(Rect2(x-31,y+10,149,44),Color("2171b9") if built else Color("ae4b13"),GOLD if not built else CYAN)
			if not built: draw_texture_rect(COIN,Rect2(x-28,y+7,48,48),false)
			label("Move" if built else str(data.PRICES[3][i]),x+45,y+31,24)
	else:
		var owned:=bool(data.built&(1<<selected))
		button("cancel","Cancel",cx-151,h-66,212)
		button("place","Move here" if owned else "Build   •   %d gold"%data.PRICES[3][selected],cx+129,h-66,298,69,true,26)
	toast()
