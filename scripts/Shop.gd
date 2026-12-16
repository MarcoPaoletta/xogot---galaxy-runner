extends "res://scripts/Panel.gd"
## Walkable showroom and construction tools.
const GUIDES=["Double every pickup","Pull nearby coins toward you","Recover from one fall"]
const COLORS=["ffaf3f","ff7abd","57deff"]
var page:=0
var focus:=-1
var last_preview:=-2
var target:=Vector2.ZERO
var walking:=false
var display: Node3D
var deck: ShaderMaterial
var spacing:=3.7

func arrive() -> void:
	focus=-1
	last_preview=-2
	walking=false
	var hall: Node3D=game.room
	game.runner.position=hall.position+Vector3(0,0,2.6)
	game.runner.rotation=Vector3(0,PI,0)
	game.get_node("Companion").position=game.runner.position+Vector3.RIGHT
	display=hall.get_node(["Booster","Suit","Mech"][page])
	for n in ["Booster","Suit","Mech"]: hall.get_node(n).visible=hall.get_node(n)==display
	spacing=2.35 if page==1 else 3.7
	deck=hall.get_node("Deck").mesh.surface_get_material(0)
	deck.set_shader_parameter("spacing",spacing)
	deck.set_shader_parameter("neon",Color(COLORS[page]))
	deck.set_shader_parameter("choice",-30.)
	hall.get_node("Strips").mesh.surface_get_material(0).albedo_color=Color(COLORS[page])
	for n in ["LeftLamp","RightLamp"]: hall.get_node(n).light_color=Color(COLORS[page]).lightened(.36)
	for i in display.get_child_count():
		var model=display.get_child(i)
		if page==1: model.dye(i)
		if page==2:
			var player: AnimationPlayer=model.find_children("*","AnimationPlayer",true,false)[0]
			player.get_animation("Idle").loop_mode=Animation.LOOP_LINEAR
			player.play("Idle")
	frame_room()

func frame_room() -> void:
	var hall: Vector3=game.room.position
	var lateral: float=(game.runner.position.x-hall.x)*.21
	var camera: Camera3D=game.lens
	camera.fov=51.
	camera.position=hall+Vector3(lateral,5.85,10.8)*maxf(1.,1.42/game.get_viewport_rect_size())
	camera.look_at(hall+Vector3(lateral,.89,-.23))

func walk_to(index: int) -> void:
	target=Vector2(display.get_child(index).position.x,1.55)
	walking=true

func point(screen: Vector2) -> void:
	var camera: Camera3D=game.lens
	var pt: Variant=Plane(Vector3.UP,game.room.position.y).intersects_ray(camera.project_ray_origin(screen),camera.project_ray_normal(screen))
	if pt!=null:
		var local: Vector3=game.room.to_local(pt)
		target=Vector2(local.x,local.z).clamp(Vector2(-5,.88),Vector2(5,3.7))
		walking=true

func explore(dt: float,axis: float) -> void:
	var actor=game.runner
	var p: Vector3=game.room.to_local(actor.position)
	var here:=Vector2(p.x,p.z)
	var dy:=float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var dir:=Vector2(axis,dy).limit_length()
	if dir.length_squared()>.01: walking=false
	if walking:
		dir=(target-here).normalized()
		if target.distance_to(here)<.12:
			dir=Vector2.ZERO
			walking=false
	var dest:=(here+dir*dt*5.4).clamp(Vector2(-5,.88),Vector2(5,3.7))
	actor.position=game.room.to_global(Vector3(dest.x,0,dest.y))
	var moving:=dest.distance_to(here)>.001
	actor.animate("Run" if moving else "Idle")
	actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-dir.x,-dir.y) if moving else PI,dt*12)
	var next:=-1
	for i in display.get_child_count():
		var model: Node3D=display.get_child(i)
		if absf(dest.x-model.position.x)<spacing*.46 and dest.y<2.06: next=i
		if page==0:
			model.rotation.y=sin(t*1.6+i)*.57
			model.position.y=1.27+.12*sin(t*3+i)+(.45 if next==i else 0.)
		else: model.rotation.y=(PI if page==1 else 0.)+.25*sin(t+i)
	if next!=focus:
		focus=next
		deck.set_shader_parameter("choice",display.get_child(focus).position.x if focus>=0 else -30.)
		if focus>=0: game.sound("tap")
		last_preview=-2
	if page==1: actor.dye(focus if focus>=0 else game.data.color)
	if page==2:
		var desired: int=focus if focus>=0 else game.data.pet
		if desired!=last_preview:
			game.get_node("Companion").equip(desired)
			last_preview=desired
	if dest.y>3.56 and absf(dest.x)<1.5: game.action("back")
	else: frame_room()

func _draw() -> void:
	buttons.clear()
	if not game.is_node_ready(): return
	if page==3:
		builder()
		return
	if not display: return
	var data=game.data
	var cx:=w*.5
	wallet(data.bank)
	button("back","‹  Leave",w-116,56,174,55)
	label(["BOOSTERS","DRESSING ROOM","MECH BAY"][page],cx,48,34,Color(COLORS[page]),true)
	for i in display.get_child_count():
		var pos: Vector2=game.lens.unproject_position(display.get_child(i).global_position)
		var loc: Vector2=game.lens.unproject_position(game.room.to_global(Vector3(display.get_child(i).position.x,2.75,-1.45)))
		var id:="stand"+str(i)
		buttons[id]=Rect2(loc.x-71,loc.y-22,142,pos.y-loc.y+75)
		panel(Rect2(loc.x-72,loc.y-20,144,40),Color("110d36df"),GOLD if focus==i or hover==id else Color(COLORS[page]))
		label(data.ITEMS[page][i],loc.x,loc.y,20)
	if focus>=0:
		var status: String=data.status(page,focus)
		var info: String=GUIDES[focus] if page==0 else ("Suit preview" if page==1 else "Companion preview")
		label(info,cx-151,h-65,22)
		button("confirm","E    "+status,cx+151,h-65,240,61,true,23)
	else:
		label("Walk up to a display or select one",cx,h-63,23)
	if page==2 and data.pet>=0 and focus<0: button("remove","Unequip",w-120,h-64,188,54)
	toast()
	if game.blend_frame: draw_texture_rect(game.blend_frame,Rect2(0,0,w,h),false,Color(Color.WHITE,smoothstep(0.,.48,game.blend_time)))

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
	var center: Vector3=game.harbor.get_node("Polar").global_position+Vector3(0,0,1.8)
	game.lens.position=center+Vector3(0,15,12)*maxf(1.,1.14/game.get_viewport_rect_size())
	game.lens.fov=54
	game.lens.look_at(center)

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
