extends Node3D
## Coordinates the title fly-in, orbit runs, return flight and city economy.
const Profile = preload("res://scripts/Profile.gd")
const SPARK = preload("res://scenes/Burst.tscn")
const SOUNDS = {"coin":preload("res://audio/coin.wav"),"jump":preload("res://audio/jump.wav"),"land":preload("res://audio/land.wav"),"buy":preload("res://audio/buy.wav"),"tap":preload("res://audio/tap.wav"),"deny":preload("res://audio/deny.wav"),"fall":preload("res://audio/fall.wav")}
@onready var runner = $Runner
@onready var lens: Camera3D = $Lens
@onready var track = $Track
@onready var harbor = $Harbor
@onready var overlay = $Interface/Overlay
@onready var shop = $Interface/Shop
var data := Profile.new()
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
var start_camera: Transform3D

func _ready() -> void:
	track.event.connect(feedback)
	$Music.finished.connect($Music.play)
	refresh()
	title()

func refresh() -> void:
	runner.dye(data.color)
	$Companion.equip(data.pet)
	harbor.refresh(data.built)
	AudioServer.set_bus_mute(0,not data.sound)

func title() -> void:
	mode="menu"
	harbor.hide()
	track.show()
	track.reset(runner,0,data.route)
	runner.position=Vector3(1.1,-.13,1)
	runner.rotation.y=2.55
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
	start_camera=lens.global_transform
	elapsed=0
	mode="launch"
	held.clear()
	harbor.hide()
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
	mode="return"
	result_time=5 if bank else 0
	elapsed=0
	held.clear()
	start_camera=lens.global_transform
	visit=-1
	harbor.destination=Vector2.INF
	harbor.near=-1
	notice_time=0

func enter(page: int) -> void:
	if page==2 and not data.built&2: page=3
	shop.page=page
	mode="shop"
	shop.show()
	shop.modulate.a=0
	shop.create_tween().tween_property(shop,"modulate:a",1.,.2)
	visit=-1
	notice_time=0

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
	if not $Music.playing: $Music.play()
	if id=="jump":
		if mode=="run": track.jump_queue=.16
		return
	if id in ["left","right"]: return
	sound("tap")
	match id:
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
			if harbor.near>=0: enter(harbor.near)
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
				visit=id.right(1).to_int()
				harbor.destination=Vector2(visit*6-6,.55)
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
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT: pause_run()

func _input(e: InputEvent) -> void:
	if mode in ["launch","return"]: return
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
		action(id)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ENTER,KEY_SPACE:
				if mode in ["menu","city"]: action("play")
				elif mode=="run": action("jump")
				elif mode=="pause": action("resume")
			KEY_ESCAPE,KEY_P:
				if mode=="run": action("pause")
				elif mode=="pause": action("resume")
				elif mode=="shop": action("back")
				elif mode=="city": action("menu")
			KEY_E:
				if mode=="city": action("enter")
			KEY_B:
				if mode=="city": action("build")

func _physics_process(dt: float) -> void:
	var axis := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or held.values().has("right"))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or held.values().has("left"))
	if mode=="run":
		track.step(dt,axis)
	elif mode=="city":
		var dy := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		if axis!=0 or dy!=0: visit=-1
		harbor.walk(runner,Vector2(axis,dy),dt)
		if visit>=0 and visit==harbor.near:
			harbor.destination=Vector2.INF
			runner.animate("Idle")
			enter(visit)

func city_camera() -> void:
	var ratio := get_viewport_rect_size()
	lens.position=harbor.position+Vector3(0,11,15)*maxf(1.,1.32/ratio)
	lens.fov=52
	lens.look_at(harbor.position+Vector3(0,1,0))

func get_viewport_rect_size() -> float:
	return float(get_viewport().size.x)/get_viewport().size.y

func _process(dt: float) -> void:
	if mode=="pause": return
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
			lens.position.z=p.z+7.6
			lens.position.x=lerpf(lens.position.x,p.x*.82,1-exp(-8*dt))
			lens.position.y=lerpf(lens.position.y,4.8+clampf(p.y*.5,-1,2),1-exp(-6*dt))
			lens.look_at(Vector3(p.x*.79,-.65+clampf(p.y*.55,-1.6,1.8)+impulse,p.z-4.3))
			lens.fov=lerpf(lens.fov,61+track.speed-10,dt*4)
		"return":
			var t := smoothstep(0,1.12,elapsed)
			fade=sin(t*PI)
			if t<.5:
				lens.position=start_camera.origin+Vector3(0,7,4)*t
			else:
				if not harbor.visible:
					track.hide()
					harbor.show()
					runner.position=harbor.position+Vector3(0,.065,3.7)
					runner.rotation=Vector3(0,PI,0)
					runner.animate("Idle")
					$Companion.position=runner.position+Vector3.RIGHT
				city_camera()
				lens.position+=Vector3(0,14,12)*(1-t)
			if t>=1:
				fade=0
				mode="city"
				if not data.saved: say("Local save unavailable")
		"city": city_camera()
