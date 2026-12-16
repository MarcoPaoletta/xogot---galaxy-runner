extends "res://scripts/Panel.gd"
## Flight instruments, title and city navigation.
func _draw() -> void:
	buttons.clear()
	if not game.is_node_ready(): return
	var data=game.data
	var track=game.track
	var cx := w*.5
	var cy := h*.5
	var portrait := h>w
	match game.mode:
		"menu":
			var x := cx if portrait else w*.266
			var y := h*.17 if portrait else h*.32
			draw_set_transform(Vector2(x,y+sin(t*2)*5),-.09)
			draw_line(Vector2(-210,8),Vector2(210,8),CYAN,4)
			for i in 2:
				var text: String = ["GALAXY","RUNNER"][i]
				for j in [9,5,0]:
					label(text,0,i*94-47+j,100,[CYAN,GOLD][i] if j==0 else [Color("1262ba"),Color("ed5810")][i],true)
			draw_set_transform(Vector2.ZERO)
			var py := h*.74 if portrait else h*.604
			button("play","PLAY   »",x,py,352,84,true,42)
			button("city","HOME CITY",x,py+94,265,58)
			label("BEST   %d m" % data.best,x,py+159,21,CYAN)
			button("audio","Sound  "+("on" if data.sound else "off"),w-111,58,170,52,false,19)
		"run":
			panel(Rect2(28,26,220,85),Color("14103bd9"),Color("6959bf"))
			label("%d m" % track.distance,138,53,30)
			label("%d  GOLD" % track.coins,138,87,21,GOLD)
			var planet=track.current()
			label(planet.NAMES[planet.kind].to_upper()+"    /    "+str(track.stage+1),cx,52,24,CYAN)
			label("Gravity %.1f    •    %d m/s" % [planet.GRAVITY[planet.kind]/17.,track.speed],cx,86,18)
			button("pause","II",w-72,61,80,61)
			if track.cue: label("JUMP!",cx,h*.29,43,GOLD,true)
			elif track.stage==0 and not track.air: label("Jump at the cyan arrow",cx,h*.28,25)
			if track.boost:
				var tags := ""
				for i in 3:
					if track.boost&(1<<i): tags+=data.ITEMS[0][i]+"   "
				label(tags,cx,122,20,GOLD)
			if game.touch_controls:
				button("left","‹",91,h-83,114,90,false,52)
				button("right","›",228,h-83,114,90,false,52)
				button("jump","JUMP",w-137,h-83,200,86,true,32)
			if track.stage<2 and not game.touch_controls: label("A / D   Steer      SPACE   Jump",cx,h-55,21)
		"city":
			var harbor=game.harbor
			if game.map_open:
				var titles:=["Boosters","Dressing room","Mech bay" if data.built&2 else "Build mech bay","Plaza","Ship dock"]
				for i in 5:
					var pos: Vector2=game.lens.unproject_position(game.harbor.to_global(Vector3(harbor.centers[i].x,0,harbor.centers[i].y) if i<4 else Vector3(5.6,0,4.55)))
					button("go"+str(i),titles[i],pos.x+(125 if i==4 else 0),pos.y-54 if i!=4 else pos.y+30,181,48,false,21)
				button("map","Close",cx,h-64,210)
				button("menu","Menu",w-122,h-64,185)
				wallet(data.bank)
				return
			button("map","Map",103,h-139,140,51,false,22)
			button("build","BUILD",135,h-65,204,64,true,29)
			button("play","RUN  »",w-152,h-65,228,67,true,30)
			if harbor.at_dock:
				button("enter","E   Board",cx-162,h-68,241,65,true,26)
				var level: int=data.level
				var txt: String="U   Upgrade   •   %d gold" % game.ship.COSTS[level] if level<3 else "Max level"
				if level<3: button("upgrade",txt,cx+137,h-68,323,64,false,23)
				else: label(txt,cx+126,h-68,26,GOLD)
				label("%s    /    LV %d" % [game.ship.HULLS[level],level+1],cx,h-133,26,CYAN)
			elif harbor.near>=0: button("enter","E    "+["Boosters","Dressing room","Mech bay" if data.built&2 else "Build mech bay"][harbor.near],cx,h-70,292,62,true)

			if data.built&8 and not harbor.at_dock: button("route","Route   /   "+("Aurora" if data.route else "Classic"),cx,h-139,276,48,false,20)
			if game.result_time>0 and not harbor.at_dock: label(game.summary,cx,h*.69,28,GOLD)
		"flight":
			var ship=game.ship
			if ship.reveal>=0:
				discovery(ship)
				return
			label("%s    /    LV %d" % [ship.HULLS[data.level],data.level+1],170,52,26,CYAN,true)
			label("%d / %d   DISCOVERED" % [ship.seen.size(),ship.sites.size()],cx,51,24,GOLD)
			button("dock","E   Dock",w-128,55,195,57)
			draw_arc(Vector2(cx,cy),9,0,TAU,28,Color("cefcffca"),2,true)
			if ship.target>=0:
				var obj: Node3D=ship.sites[ship.target]
				var rel: Vector3=game.lens.to_local(obj.global_position)
				var aim:=Vector2(rel.x,-rel.y)
				if rel.z>=0: aim=aim.normalized()*5000
				else: aim=game.lens.unproject_position(obj.global_position)-Vector2(cx,cy)
				aim=aim/ maxf(1.,maxf(absf(aim.x)/(cx-128),absf(aim.y)/(cy-133)))
				var at:=Vector2(cx,cy)+aim
				draw_arc(at,16,0,TAU,32,GOLD,2,true)
				label("%s  •  %d m" % [obj.name,obj.global_position.distance_to(ship.global_position)],at.x,at.y-37,20)
			if game.touch_controls:
				button("left","‹",83,h-72,100,86,false,44)
				button("right","›",203,h-72,100,86,false,44)
				button("forward","Forward",w-128,h-162,197,78,true)
				button("reverse","Reverse",w-128,h-66,197,78)
				label("Drag to steer",cx,h-54,22)
			else:
				label("WASD   Fly      •      Mouse   Steer      •      Esc   Release mouse      •      E   Dock",cx,h-51,22)
		"pause":
			draw_rect(Rect2(0,0,w,h),Color("08051bbc"))
			label("PAUSED",cx,cy-146,65,CYAN,true)
			button("resume","Resume",cx,cy-30,316,73,true,32)
			button("audio","Sound  "+("on" if data.sound else "off"),cx,cy+65,270)
			button("bank","Return to city",cx,cy+145,270)
	if game.mode!="shop":
		toast()
		if game.blend_frame: draw_texture_rect(game.blend_frame,Rect2(0,0,w,h),false,Color(Color.WHITE,smoothstep(0.,.48,game.blend_time)))
	if game.debug_open:
		lighting()
	if game.fade>0: draw_rect(Rect2(0,0,w,h),Color(.035,.018,.13,game.fade))

const NAMES=["Sunlight","Ambient","Sky brightness","Rim light","Sun direction","Sun height"]
const LOW=[0.,0.,0.,0.,-180.,5.]
const HIGH=[2.5,2.,3.,2.5,180.,89.]
var drag:=-1
var defaults: Array=[]
func light_values() -> Array:
	var env: Environment=game.get_node("Environment").environment
	var sun: DirectionalLight3D=game.get_node("Sun")
	return [sun.light_energy,env.ambient_light_energy,env.background_energy_multiplier,game.get_node("Edge").light_energy,sun.rotation_degrees.y,-sun.rotation_degrees.x]

func set_light(i: int,v: float) -> void:
	var env: Environment=game.get_node("Environment").environment
	var sun: DirectionalLight3D=game.get_node("Sun")
	match i:
		0: sun.light_energy=v
		1: env.ambient_light_energy=v
		2: env.background_energy_multiplier=v
		3: game.get_node("Edge").light_energy=v
		4: sun.rotation_degrees.y=v
		5: sun.rotation_degrees.x=-v

func reset_light() -> void:
	for i in defaults.size(): set_light(i,defaults[i])

func slider_input(e: InputEvent) -> bool:
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed:
			drag=-1
			return false
		for i in 6:
			if Rect2(33,119+i*67,314,42).has_point(e.position): drag=i
	elif not e is InputEventMouseMotion: return false
	if drag<0: return false
	set_light(drag,lerpf(LOW[drag],HIGH[drag],clampf((e.position.x-51.)/276.,0.,1.)))
	return true

func lighting() -> void:
	buttons.clear()
	var values:=light_values()
	if defaults.is_empty(): defaults=values.duplicate()
	panel(Rect2(16,16,346,665 if OS.is_debug_build() else 574),Color("130e33f8"),Color("9782fc"))
	label("LIGHTING",136,56,29,CYAN,true)
	button("tools","Close",292,55,97,46,false,18)
	for i in 6:
		var x:=51+276*inverse_lerp(LOW[i],HIGH[i],values[i])
		var y:=140+i*67
		label(NAMES[i],126,y-32,22)
		label("%.2f"%values[i] if i<4 else "%d°"%roundi(values[i]),293,y-32,20,GOLD)
		draw_line(Vector2(51,y),Vector2(327,y),Color("524588"),9)
		draw_line(Vector2(51,y),Vector2(x,y),CYAN,9)
		draw_circle(Vector2(x,y),13,INK)
		draw_circle(Vector2(x,y),10,GOLD)
	button("reset","Reset lighting",189,533,284,48)
	if OS.is_debug_build():
		button("fund","+100 gold",111,595,138,46,true,19)
		button("wealth","+1000 gold",266,595,149,46,true,19)
		button("restart","Start over",189,648,205,39,false,18)

func discovery(ship) -> void:
	var u: float=ship.reveal_time/ship.DURATION
	var f:=smoothstep(0.,.15,u)*(1.-smoothstep(.78,1.,u))
	var band:=h*.088*f
	draw_rect(Rect2(0,0,w,band),Color("07061a"))
	draw_rect(Rect2(0,h-band,w,band),Color("07061a"))
	var pulse:=smoothstep(.1,.18,u)*(1.-smoothstep(.18,.33,u))
	draw_rect(Rect2(0,0,w,h),Color(.7,.9,1.,.22*pulse))
	if f<.18: return
	var center:=Vector2(w*.5,h*.76+45.*(1.-f))
	var span:=smoothstep(.1,.33,u)*255.
	var kind: String="PLANET" if ship.reveal<9 else ("BLACK HOLE" if ship.reveal==9 else "STAR")
	draw_set_transform(center,0,Vector2.ONE*f)
	for signum in [-1,1]:
		draw_line(Vector2(153*signum,0),Vector2((153+span*.48)*signum,0),GOLD,2,true)
		for i in 8:
			var start:=Vector2((160+13*i)*signum,0)
			var end:=start+Vector2(signum*18,-28-i*5)*pulse
			draw_circle(end,1.6+2*pulse,Color(GOLD,pulse))
	label(kind+"   DISCOVERED",0,0,24,GOLD)
	label(str(ship.sites[ship.reveal].name).to_upper(),0,52,60,LIGHT,true)
	draw_set_transform(Vector2.ZERO)
	label("%02d    /    %02d" % [ship.seen.size(),ship.sites.size()],w*.5,band*.52,21,CYAN)
	label("Tap to skip" if game.touch_controls else "SPACE   Skip",w*.5,h-band*.52,19,LIGHT)
