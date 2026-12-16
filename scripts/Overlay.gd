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
					label(text,0,i*87-43+j,100,[CYAN,GOLD][i] if j==0 else [Color("1262ba"),Color("ed5810")][i],true)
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
			button("pause","Ⅱ",w-72,61,80,61)
			if track.cue: label("JUMP!",cx,h*.29,43,GOLD,true)
			elif track.stage==0 and not track.air: label("Jump at the cyan ring",cx,h*.28,25)
			if track.boost:
				var tags := ""
				for i in 3:
					if track.boost&(1<<i): tags+=data.ITEMS[0][i]+"   "
				label(tags,cx,122,20,GOLD)
			button("left","‹",91,h-83,114,90,false,52)
			button("right","›",228,h-83,114,90,false,52)
			button("jump","JUMP",w-137,h-83,200,86,true,32)
			if track.stage<2: label("A / D   Steer      SPACE   Jump",cx,h-55,21)
		"city":
			label("HOME CITY",cx,59,41,CYAN,true)
			label("%d GOLD" % data.bank,134,57,28,GOLD)
			button("menu","Menu",w-106,56,152,56)
			for i in 3:
				var p: Vector2=game.lens.unproject_position(game.harbor.position+Vector3(6*i-6,4.2,-2))
				button("go"+str(i),["Boosters","Dressing room","Mech bay" if data.built&2 else "Build mech bay"][i],p.x,maxf(147,p.y),217,54,game.harbor.near==i,21)
			button("build","BUILD",147,h-72,226,70)
			button("play","RUN  »",w-157,h-72,248,74,true,32)
			if game.harbor.near>=0: button("enter","E    Enter shop",cx,h-79,245,62,true)
			else: label("WASD to walk   •   Tap a shop to visit",cx,h-77,22)
			if data.built&8: button("route","Route   /   "+("Aurora" if data.route else "Classic"),cx,h-151,276,48,false,20)
			if game.result_time>0: label("+%d gold    •    %d m    •    %d landings" % [track.coins,track.distance,track.stage],cx,h*.72,28,GOLD)
		"pause":
			draw_rect(Rect2(0,0,w,h),Color("08051bbc"))
			label("PAUSED",cx,cy-146,65,CYAN,true)
			button("resume","Resume",cx,cy-30,316,73,true,32)
			button("audio","Sound  "+("on" if data.sound else "off"),cx,cy+65,270)
			button("bank","Return to city",cx,cy+145,270)
	if game.mode!="shop": toast()
	if game.fade>0: draw_rect(Rect2(0,0,w,h),Color(.035,.018,.13,game.fade))
