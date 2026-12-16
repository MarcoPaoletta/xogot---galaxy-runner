extends Node3D
## Local flight in the city scene. The four hulls share a single flight model.
const HULLS := ["Skipper","Comet","Kestrel","Eclipse"]
const COSTS := [10,20,35]
const RADII := [14.,18.,15.,21.,18.,16.,25.,14.,14.,13.,12.,14.,10.]
@export var cruise_speed := 31.0
@export var sensitivity := .0032
var dock: Transform3D
var velocity := Vector3.ZERO
var yaw := 0.
var pitch := 0.
var roll := 0.
var steer := Vector2.ZERO
var progress := 0.
var start_pose: Transform3D
var start_ship: Transform3D
var sites: Array[Node]
var seen := {}
var target := -1
var camera: Camera3D
var world
var active := false
var reveal := -1
var reveal_time:=0.
var entry: Transform3D
var entry_fov:=63.
const DURATION:=3.65

func _ready() -> void:
	dock=transform
	world=get_parent().get_parent()
	camera=world.get_node("Lens")
	sites=world.get_node("DeepSpace").get_children()

func select(level: int) -> void:
	for i in 4: get_node(HULLS[i]).visible=i==level
	thrust(false)

func launch() -> void:
	active=true
	start_pose=camera.global_transform
	velocity=Vector3.ZERO
	yaw=0
	pitch=0
	roll=0
	progress=0
	world.mode="lift"
	thrust(true)
	world.runner.hide()
	world.get_node("Companion").hide()
	world.get_node("DeepSpace").show()
	world.held.clear()
	if not world.touch_controls: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	world.sound("jump")

func return_to_port() -> void:
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	reveal=-1
	world.mode="dock"
	thrust(false)
	world.held.clear()
	start_pose=camera.global_transform
	start_ship=transform
	progress=0
	world.sound("land")

func look(change: Vector2) -> void:
	yaw-=change.x*sensitivity
	pitch=clampf(pitch-change.y*sensitivity,-1.31,1.31)

func controls(e: InputEvent) -> void:
	if reveal>=0:
		if e is InputEventKey and e.pressed and e.keycode==KEY_E:
			return_to_port()
		elif (e is InputEventKey and e.pressed and e.keycode in [KEY_SPACE,KEY_ESCAPE]) or ((e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed):
			reveal_time=maxf(reveal_time,DURATION-.38)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_E: return_to_port()
		elif e.keycode==KEY_ESCAPE: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	elif e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: look(e.screen_relative)
	elif e is InputEventScreenDrag and not world.held.has(e.index): look(e.relative*1.7)
	elif e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
		var id: int=e.index if e is InputEventScreenTouch else -1
		if not e.pressed:
			world.held.erase(id)
			return
		var key: String=world.overlay.hit(e.position)
		if key=="dock" and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED: return_to_port()
		elif key in ["forward","reverse","left","right"]: world.held[id]=key
		elif e is InputEventMouseButton: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func fly(dt: float) -> void:
	if reveal>=0:
		pan(dt)
		return
	progress+=dt
	if world.mode=="dock":
		var dock_t:=smoothstep(0.,1.,progress)
		world.fade=sin(PI*dock_t)
		if dock_t<.5:
			transform.origin=start_ship.origin+Vector3.UP*dock_t*6.
			camera.position=start_pose.origin+Vector3.UP*dock_t*10.
		else:
			transform=dock
			world.runner.show()
			world.get_node("Companion").visible=world.data.pet>=0
			world.get_node("DeepSpace").hide()
			world.city_camera()
			camera.position+=Vector3(0,9,7)*(1.-dock_t)
		if dock_t>=1.:
			world.fade=0.
			world.mode="city"
			active=false
		return
	var f:=smoothstep(0.,1.22,progress)
	if world.mode=="lift":
		position=dock.origin+Vector3(0,12,-6)*f
		if f>=1.: world.mode="flight"
	else:
		var held: Array=world.held.values()
		var x:=float(Input.is_key_pressed(KEY_D) or held.has("right"))-float(Input.is_key_pressed(KEY_A) or held.has("left"))
		var z:=float(Input.is_key_pressed(KEY_S) or held.has("reverse"))-float(Input.is_key_pressed(KEY_W) or held.has("forward"))
		steer=Vector2(x,z).limit_length()
		thrust(steer.length_squared()>0)
		roll=lerpf(roll,-x*.32,1.-exp(-6.*dt))
		var aim:=Basis.from_euler(Vector3(pitch,yaw,0))
		velocity=velocity.lerp(aim*Vector3(steer.x,0,steer.y)*cruise_speed,1.-exp(-4.4*dt))
		position+=velocity*dt
		if position.length()>355: position=position.limit_length(355)
		for center in get_parent().centers:
			avoid(get_parent().position+Vector3(center.x,-4,center.y),13.)
		scan()
		if reveal>=0: return
	rotation=Vector3(pitch,yaw,roll)
	var rig:=Basis.from_euler(Vector3(pitch,yaw,0))
	var focus:=global_position+rig*Vector3(0,.45,-3.8)
	var eye:=global_position+rig*Vector3(0,3.35,9.6)
	var goal:=Transform3D(Basis.IDENTITY,eye).looking_at(focus,rig.y)
	camera.global_transform=start_pose.interpolate_with(goal,f)
	camera.fov=lerpf(camera.fov,63.+velocity.length()*.18,1.-exp(-5.*dt))

func avoid(center: Vector3, radius: float) -> void:
	var d:=global_position-center
	if d.length_squared()<radius*radius:
		var n:=d.normalized()
		global_position=center+n*radius
		velocity-=n*minf(velocity.dot(n),0.)

func scan() -> void:
	var best:=INF
	target=-1
	for i in sites.size():
		var body: Node3D=sites[i]
		var dist: float=global_position.distance_to(body.global_position)-RADII[i]
		avoid(body.global_position,RADII[i]+2.8)
		if dist<21. and not seen.has(i) and reveal<0:
			seen[i]=true
			reveal=i
			reveal_time=0.
			entry=camera.global_transform
			entry_fov=camera.fov
			world.held.clear()
			velocity=Vector3.ZERO
			thrust(false)
			world.sound("discovery")
		if not seen.has(i) and dist<best:
			best=dist
			target=i

func thrust(on: bool) -> void:
	for i in 4:
		var jet: CPUParticles3D=get_node(HULLS[i]+"/Exhaust")
		jet.visible=on or jet.emitting
		jet.emitting=on and get_node(HULLS[i]).visible
		if get_node(HULLS[i]).visible: $EngineGlow.light_color=jet.color_ramp.colors[1]
	$EngineGlow.light_energy=5. if on else .55


func pan(dt: float) -> void:
	reveal_time+=dt
	var u:=minf(reveal_time/DURATION,1.)
	var weight:=smoothstep(0.,.22,u)*(1.-smoothstep(.75,1.,u))
	var center: Vector3=sites[reveal].global_position
	var radial:=global_position-center
	var up:=Vector3.UP if absf(radial.normalized().y)<.95 else Vector3.FORWARD
	var side:=up.cross(radial).normalized()
	var above:=radial.normalized().cross(side)
	var angle:=lerpf(-.53,.35,u)
	var axis:=radial.normalized()*cos(angle)+side*sin(angle)
	var distance:=maxf(radial.length()+14.,RADII[reveal]*3.36)
	var eye:=center+axis*distance+above*(6.+sin(u*PI)*4.)
	var shot:=Transform3D(Basis.IDENTITY,eye).looking_at(center-above*2.,above)
	camera.global_transform=entry.interpolate_with(shot,weight)
	camera.fov=lerpf(entry_fov,52.+u*4.,weight)
	if u>=1.: reveal=-1
