extends Node3D
## Coordinates the title fly-in, orbit runs, return flight and city economy.
const Profile = preload("res://scripts/Profile.gd")
const SPARK = preload("res://scenes/Burst.tscn")
const SOUNDS = {"discovery":preload("res://audio/discovery.wav"),"coin":preload("res://audio/coin.wav"),"jump":preload("res://audio/jump.wav"),"land":preload("res://audio/land.wav"),"buy":preload("res://audio/buy.wav"),"tap":preload("res://audio/tap.wav"),"deny":preload("res://audio/deny.wav"),"fall":preload("res://audio/fall.wav")}
@onready var ship = $Harbor/Docked
@onready var runner = $Runner
@onready var lens: Camera3D = $Lens
@onready var track = $Track
@onready var harbor = $Harbor
@onready var overlay = $Interface/Overlay
@onready var shop = $Interface/Shop
var data := Profile.new()
var touch_controls := false
var debug_open := false
var mode := "menu"
var notice := ""
var notice_time := 0.
var result_time := 0.
var fade := 0.
var clock := 0.
var impulse := 0.
var held := {}
var visit := -1
var elapsed := 0.
var city_yaw:=0.
var move_yaw:=0.
var manual:=false
var map_open := false
var returning := false
var summary := ""
var blend_frame: ImageTexture
var blend_time := 0.
var door: Transform3D
@onready var room=$Showroom
var start_camera: Transform3D
var look_ahead := 0.

func _ready() -> void:
	touch_controls=OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	if OS.has_feature("web"):
		touch_controls=bool(JavaScriptBridge.eval("/Android|iPhone|iPad|iPod/i.test(navigator.userAgent) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1)"))
	track.event.connect(feedback)
	$Music.finished.connect($Music.play)
	refresh()
	title()

func refresh() -> void:
	runner.dye(data.color)
	$Companion.equip(data.pet)
	harbor.refresh(data.built,data.plots)
	ship.select(data.level)
	AudioServer.set_bus_mute(0,not data.sound)

func title() -> void:
	mode="menu"
	map_open=false
	city_yaw=0
	manual=false
	room.hide()
	$Runway.hide()
	result_time=0
	harbor.hide()
	$DeepSpace.hide()
	track.show()
	track.reset(runner,0,data.route)
	runner.position=Vector3(1.1,-.13,1)
	runner.rotation.y=3.55
	runner.animate("Idle")
	$Companion.position=runner.position+Vector3.RIGHT
	for item in track.current().gold: item.hide()
	frame_menu()

func frame_menu() -> void:
	var tall: bool = get_viewport().size.y>get_viewport().size.x
	lens.fov=47
	lens.position=Vector3(1.1,1.8,5.6) if tall else Vector3(.25,1.55,4.25)
	lens.look_at(Vector3(1.1,.97,1) if tall else Vector3(-.17,.95,1))

func launch() -> void:
	if mode=="city":
		if not harbor.navigate(runner,Vector2(0,-35)):
			say("Step toward the plaza first")
			return
		map_open=false
		visit=-1
		mode="approach"
		manual=false
		returning=false
		elapsed=0
		start_camera=lens.global_transform
		result_time=0
		return
	start_camera=lens.global_transform
	elapsed=0
	mode="launch"
	look_ahead=0
	held.clear()
	harbor.hide()
	$DeepSpace.hide()
	track.show()
	track.reset(runner,data.boost,data.route)
	if data.built&4: track.coins=2
	data.boost=0
	data.save()
	runner.animate("Idle")
	$Companion.position=runner.position+Vector3.RIGHT
	notice_time=0

func home(bank: bool) -> void:
	if bank:
		data.bank+=track.coins
		data.best=maxi(data.best,int(track.distance))
		data.save()
	returning=bank
	summary="+%d gold    •    %d m    •    %d landings" % [track.coins,track.distance,track.stage]
	mode="return"
	result_time=5 if bank else 0
	elapsed=0
	held.clear()
	start_camera=lens.global_transform
	visit=-1
	harbor.route.clear()
	harbor.near=-1
	notice_time=0

func dissolve() -> void:
	var frame:=get_viewport().get_texture().get_image()
	if frame and not frame.is_empty():
		blend_frame=ImageTexture.create_from_image(frame)
		blend_time=.48

func enter(page: int) -> void:
	if page==2 and not data.built&2: page=3
	map_open=false
	shop.page=page
	harbor.route.clear()
	runner.animate("Idle")
	if page==3: shop.open_builder()
	else:
		dissolve()
		door=runner.global_transform
		room.show()
		harbor.hide()
		track.hide()
		$Runway.hide()
		shop.arrive()
	mode="shop"
	shop.show()
	visit=-1
	notice_time=0

func leave_store() -> void:
	dissolve()
	room.hide()
	harbor.show()
	track.show()
	$Runway.show()
	runner.global_transform=door
	$Companion.position=runner.position+Vector3.RIGHT
	runner.animate("Idle")
	refresh()
	city_camera()

func sound(id: String) -> void:
	if not data.sound: return
	var player: AudioStreamPlayer = $Chime if id=="coin" else $FX
	player.stream=SOUNDS[id]
	player.pitch_scale=randf_range(.97,1.06)
	player.play()

func say(s: String) -> void:
	notice=s
	notice_time=1.4

func feedback(id: String) -> void:
	if id=="fall":
		sound("fall")
		home(true)
		return
	if id=="rescue":
		say("Rescued!")
		sound("buy")
		return
	sound(id)
	if id=="jump": return
	var spark=SPARK.instantiate()
	$Interface.add_child(spark)
	spark.position=lens.unproject_position(runner.position+Vector3.UP*(1.0 if id=="coin" else .1))
	if id=="land":
		impulse=.18
		spark.tint=Color("6ffaff")
		say("Chain ×%d    +%d" % [track.chain,mini(track.chain,5)])

func action(id: String) -> void:
	if id=="": return
	if id=="tools":
		debug_open=not debug_open
		overlay.drag=-1
		return
	if debug_open:
		if id=="reset": overlay.reset_light()
		if id=="restart" and OS.is_debug_build():
			data=Profile.new()
			debug_open=false
			refresh()
			title()
		if id in ["fund","wealth"] and OS.is_debug_build():
			data.bank+=100 if id=="fund" else 1000
			sound("buy")
			say("%d gold" % data.bank)
		return
	if not $Music.playing: $Music.play()
	if id=="jump":
		if mode=="run": track.jump_queue=.16
		return
	if id in ["left","right"]: return
	sound("tap")
	if mode=="shop" and shop.page==3:
		if id=="back": shop.close_builder()
		elif id!="audio":
			shop.build_action(id)
			return
	if mode=="shop" and shop.page<3:
		if id.begins_with("stand"):
			shop.walk_to(id.right(1).to_int())
			return
		if id=="confirm":
			if shop.focus<0: return
			id="item"+str(shop.focus)
		if id=="back": leave_store()
	match id:
		"map":
			map_open=not map_open
			visit=-1
			harbor.route.clear()
		"play": launch()
		"menu": title()
		"city": home(false)
		"bank": home(true)
		"pause": pause_run()
		"resume":
			mode="run"
			$Runner.animator.play()
		"audio":
			data.sound=not data.sound
			refresh()
			data.save()
		"build": enter(3)
		"enter":
			if harbor.at_dock: ship.launch()
			elif harbor.near>=0: enter(harbor.near)
		"upgrade":
			if harbor.at_dock and data.level<3:
				var price: int=ship.COSTS[data.level]
				if data.bank<price:
					sound("deny")
					say("Need %d more gold" % (price-data.bank))
				else:
					data.bank-=price
					data.level+=1
					data.save()
					ship.select(data.level)
					sound("buy")
					say(ship.HULLS[data.level]+"  •  Level "+str(data.level+1))
		"back":
			mode="city"
			shop.hide()
			notice_time=0
		"route":
			data.route=not data.route
			data.save()
		"remove":
			data.pet=-1
			refresh()
			data.save()
		_:
			if id.begins_with("go"):
				map_open=false
				visit=id.right(1).to_int()
				var goal: Vector2=harbor.centers[visit] if visit<4 else Vector2(3.0,4.3)
				if not harbor.navigate(runner,goal):
					visit=-1
					say("Choose another approach")
			elif id.begins_with("item"):
				var index := id.right(1).to_int()
				var reason := data.purchase(shop.page,index)
				if reason.is_empty():
					refresh()
					sound("buy")
					say(data.ITEMS[shop.page][index]+" selected")
				else:
					sound("deny")
					say(reason)

func pause_run() -> void:
	if mode!="run": return
	mode="pause"
	runner.animator.pause()
	held.clear()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_run()
		if mode=="flight":
			held.clear()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _input(e: InputEvent) -> void:
	if mode=="flight":
		ship.controls(e)
		return
	if mode in ["launch","return","lift","dock","approach","crossing","arrive"]: return
	if debug_open and e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
		action("tools")
		return
	if debug_open and overlay.slider_input(e): return
	var ui=shop if mode=="shop" else overlay
	if e is InputEventMouseMotion:
		ui.hover=ui.hit(e.position)
	elif e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
		var finger: int=e.index if e is InputEventScreenTouch else -1
		if not e.pressed:
			held.erase(finger)
			return
		var id: String=ui.hit(e.position)
		if id in ["left","right"]: held[finger]=id
		if id=="" and mode=="run": id="jump"
		if id=="" and mode=="shop" and shop.page<3: shop.point(e.position)
		if id=="" and mode=="city" and not debug_open and not map_open:
			var point: Variant=Plane(Vector3.UP,0.).intersects_ray(lens.project_ray_origin(e.position),lens.project_ray_normal(e.position))
			if point!=null and harbor.navigate(runner,harbor.local_point(point)): visit=-1
		action(id)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_M: action("audio")
			KEY_F1:
				if mode in ["city","menu","run","pause"]: action("tools")
			KEY_ENTER,KEY_SPACE:
				if mode in ["menu","city"]: action("play")
				elif mode=="run": action("jump")
				elif mode=="pause": action("resume")
			KEY_ESCAPE,KEY_P:
				if mode=="run": action("pause")
				elif mode=="pause": action("resume")
				elif mode=="shop": action("back")
				elif mode=="city": action("map" if map_open else "menu")
			KEY_E:
				if mode=="city": action("enter")
				elif mode=="shop" and shop.page<3: action("confirm")
			KEY_U:
				if mode=="city" and harbor.at_dock: action("upgrade")
			KEY_B:
				if mode=="city": action("build")

func _physics_process(dt: float) -> void:
	var axis := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or held.values().has("right"))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or held.values().has("left"))
	if debug_open: return
	if mode=="run":
		track.step(dt,axis)
	elif mode=="shop" and shop.page<3:
		shop.explore(dt,axis)
	elif mode=="city":
		if map_open: return
		var dy := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		var movement:=Vector2(axis,dy)
		# Keep the input direction stable while the chase camera catches up.
		if movement.length_squared()>0:
			visit=-1
			if not manual: move_yaw=city_yaw
			manual=true
			movement=movement.rotated(-move_yaw)
		else: manual=false
		harbor.walk(runner,movement,dt)
		city_yaw=lerp_angle(city_yaw,runner.rotation.y,1.-exp(-4.8*dt))
		if runner.position.z<20.25 and absf(runner.position.x)<1.65 and movement.y<-.15:
			launch()
			return
		if visit>=3 and harbor.route.is_empty(): visit=-1
		if visit>=0 and visit<3 and visit==harbor.near:
			harbor.route.clear()
			runner.animate("Idle")
			enter(visit)

func city_camera() -> void:
	var ratio := get_viewport_rect_size()
	var center: Vector3=runner.position+Vector3(0,-.35,-3.7).rotated(Vector3.UP,city_yaw)
	if map_open:
		center=harbor.position+Vector3(0,0,-8)
	var offset:=Vector3(0,48,36) if map_open else Vector3(0,4.9,11.25).rotated(Vector3.UP,city_yaw)
	lens.position=center+offset*maxf(1.,1.62/ratio)
	lens.fov=55.
	lens.look_at(center)

func transit(dt: float) -> void:
	if mode=="approach" or mode=="arrive":
		harbor.walk(runner,Vector2.ZERO,dt*1.48)
		if harbor.route.is_empty():
			if mode=="arrive":
				mode="city"
				city_yaw=PI
				runner.rotation.y=PI
				runner.animate("Idle")
				result_time=3.4
				return
			mode="crossing"
			returning=false
			city_yaw=0
			runner.position=Vector3(0,.035,20)
	else:
		runner.position.z=move_toward(runner.position.z,20. if returning else 5.,dt*10.)
		runner.position.y=remap(runner.position.z,5.,20.,-1.52,.035)
		runner.rotation=Vector3(0,PI if returning else 0.,0)
		runner.animate("Run")
		if returning and runner.position.z>=20:
			mode="arrive"
			harbor.navigate(runner,Vector2(0,2.7))
		elif not returning and runner.position.z<=5:
			track.reset(runner,data.boost,data.route)
			if data.built&4: track.coins=2
			data.boost=0
			data.save()
			mode="run"
			look_ahead=0
			return
	var p: Vector3=runner.position
	var side:=1. if returning else -1.
	var chase_angle:=0.
	if mode=="approach":
		city_yaw=lerp_angle(city_yaw,runner.rotation.y,1.-exp(-5.*dt))
		chase_angle=city_yaw
	var eye:=p+Vector3(0,4.3,-6.35*side).rotated(Vector3.UP,chase_angle)
	var aim:=p+Vector3(0,-.6,4.4*side).rotated(Vector3.UP,chase_angle)
	var rig:=Transform3D(Basis.IDENTITY,eye).looking_at(aim)
	if mode=="arrive":
		city_yaw=PI
		city_camera()
		rig=rig.interpolate_with(lens.global_transform,smoothstep(22.,54.,p.z))
	lens.global_transform=start_camera.interpolate_with(rig,smoothstep(0.,.55,elapsed))
	lens.fov=lerpf(lens.fov,58.,minf(dt*6.,1.))

func get_viewport_rect_size() -> float:
	return float(get_viewport().size.x)/get_viewport().size.y

func _process(dt: float) -> void:
	if blend_time>0:
		blend_time-=dt
		if blend_time<=0: blend_frame=null
	if mode=="shop" and shop.page==3: shop.frame_site()
	if mode=="pause" or (debug_open and mode=="run"): return
	if ship.active:
		notice_time-=dt
		ship.fly(dt)
		return
	if mode!="return": fade=move_toward(fade,0.,dt*3.)
	clock+=dt
	elapsed+=dt
	notice_time-=dt
	result_time-=dt
	impulse*=exp(-14*dt)
	$Companion.follow(runner,dt,clock)
	match mode:
		"menu":
			frame_menu()
			lens.position.y+=.045*sin(clock*1.7)
		"launch":
			var t := smoothstep(0,.72,elapsed)
			lens.position=runner.position+Vector3(0,6,8)
			lens.look_at(Vector3(0,-.9,-2))
			lens.global_transform=start_camera.interpolate_with(lens.global_transform,t)
			lens.fov=lerpf(47,61,t)
			if t>=1: mode="run"
		"run":
			var p: Vector3=runner.position
			var toward: float=track.worlds[(track.stage+1)%6].position.x-p.x
			look_ahead=lerpf(look_ahead,toward*.14,1-exp(-5*dt))
			lens.position.z=p.z+6.35
			lens.position.x=lerpf(lens.position.x,p.x*.97,1-exp(-8*dt))
			lens.position.y=lerpf(lens.position.y,4.2+clampf(p.y*.5,-1,2),1-exp(-6*dt))
			lens.look_at(Vector3(p.x*.96+look_ahead,-.65+clampf(p.y*.55,-1.6,1.8)+impulse,p.z-4.4))
			lens.fov=lerpf(lens.fov,58+track.speed-10,dt*4)
		"approach","crossing","arrive": transit(dt)
		"return":
			fade=smoothstep(0.,.38,elapsed)
			if elapsed>=.38:
				harbor.show()
				$Runway.show()
				track.show()
				track.reset(runner,0,data.route)
				for item in track.current().gold: item.hide()
				runner.rotation.y=PI
				elapsed=0
				if returning:
					mode="crossing"
					lens.position=runner.position+Vector3(0,4.3,-6.35)
					lens.look_at(runner.position+Vector3(0,-.6,4.4))
					start_camera=lens.global_transform
				else:
					mode="city"
					city_yaw=0
					runner.rotation.y=0
					runner.position=harbor.position+Vector3(0,.035,2.7)
					runner.animate("Idle")
					city_camera()
				$Companion.position=runner.position+Vector3.RIGHT
				if not data.saved: say("Local save unavailable")
		"city": city_camera()
