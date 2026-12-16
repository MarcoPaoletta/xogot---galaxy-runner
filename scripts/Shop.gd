extends "res://scripts/Panel.gd"
## Shop artwork comes from the project's supplied design boards.
const ROOMS = [preload("res://art/bay2.jpg"),preload("res://art/bay4.jpg"),preload("res://art/bay3.jpg")]
const NOTES = ["Applies to your next run   •   Rescue catches one fall","Choose your suit color","Choose a mech to follow you","Gardens decorate   •   Ship adds starting gold   •   Observatory opens Aurora"]
var page := 0
func _draw() -> void:
	buttons.clear()
	if not game.is_node_ready(): return
	var data=game.data
	var cx := w*.5
	var cy := h*.5
	var unit := minf(w/1280.,h/720.)
	var span := Vector2(1280,720)*unit
	draw_rect(Rect2(0,0,w,h),Color("110a30e8"))
	if page<3: draw_texture_rect(ROOMS[page],Rect2((Vector2(w,h)-span)*.5,span),false)
	else: draw_rect(Rect2(0,0,w,h),Color("151239"))
	label(["BOOSTERS","DRESSING ROOM","MECH BAY","CITY WORKS"][page],cx,cy-span.y*.39,45,CYAN,true)
	label("%d GOLD" % data.bank,134,59,28,GOLD)
	button("back","‹  Back",w-115,58,174)
	var count: int=data.ITEMS[page].size()
	for i in count:
		var x: float = cx+(i-(count-1)*.5)*[278.,215.,278.,276.][page]*unit
		var y := cy+span.y*.245 if page!=3 else cy+22
		if page==3:
			panel(Rect2(x-123,cy-133,246,265),Color("29225a"),Color("7665ed"))
			label(["Bloom","Pets"," +2 / run","New route"][i],x,cy-82,22,CYAN)
		if page==1: draw_circle(Vector2(x,y-86),21,Color(game.runner.COLORS[i]))
		label(data.ITEMS[page][i],x,y-39,24,GOLD)
		button("item"+str(i),data.status(page,i),x,y+23,191,61,true,23)
	label(NOTES[page],cx,cy+span.y*.43,22)
	if page==2 and data.pet>=0: button("remove","Unequip",w-140,h-53,203,54)
	toast()
