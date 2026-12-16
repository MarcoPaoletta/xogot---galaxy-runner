extends Node3D
## Six recycled worlds. The departure planet owns gravity until touchdown.
signal event(kind: String)
var worlds: Array[Node]
var pilot: Node3D
var stage := 0
var coins := 0
var chain := 0
var speed := 10.0
var vy := 0.0
var vx := 0.0
var air := false
var boost := 0
var special := false
var age := 0.0
var centers: Array[float] = []
var drift := 0.0
var takeoff := 0.0
var carried := 0.0
var jump_queue := 0.0
var coyote := 0.0
var gravity := 17.0
var distance := 0.0
var cue := false

func reset(actor: Node3D, flags: int, route: bool) -> void:
	worlds=get_children()
	if centers.is_empty():
		for world in worlds: centers.append(world.position.x)
	drift=0
	carried=0
	pilot=actor
	boost=flags
	special=route
	stage=0
	coins=0
	chain=0
	age=0
	vx=0
	vy=0
	distance=0
	air=false
	cue=false
	jump_queue=0
	coyote=0
	speed=10
	for i in worlds.size(): place(i)
	pilot.position=Vector3(0,-1.52,5)
	pilot.rotation=Vector3.ZERO

func place(i: int) -> void:
	var x := centers[i] if i<centers.size() else float([1,-9,-4,7,12,2,-10,-2,9][(i-6)%9])
	if special: x = -x
	worlds[i%6].arrange(i,x,special)

func current() -> Node:
	return worlds[stage%6]

func step(dt: float, axis: float) -> void:
	age+=dt
	speed=minf(15.,10.+age*.082)
	var p := pilot.position
	var here = current()
	var next = worlds[(stage+1)%6]
	vx=move_toward(vx,axis*8.5,dt*48.)
	p.x+=vx*dt
	# The launch tangent follows the authored bend. Steering remains additive.
	if air and drift!=0.0:
		var progress := smoothstep(0.,13.5,takeoff-p.z)
		p.x+=drift*(progress-carried)
		carried=progress
	p.z-=speed*dt
	distance=5-p.z
	var depth: float=here.position.z-p.z
	var floor_y: float=here.height(p)
	var safe := floor_y>=-3.35
	cue=not air and depth>2.4 and safe
	if not air:
		gravity=here.GRAVITY[here.kind]*(speed/10.)
		if safe:
			p.y=floor_y
			coyote=.105
		else:
			air=true
			vy=-2
			drift=0
	if jump_queue>0 and coyote>0:
		takeoff=p.z
		carried=0.
		drift=next.position.x-here.position.x
		vy=12.25+.21*(speed-10.)
		air=true
		coyote=0
		jump_queue=0
		event.emit("jump")
	jump_queue-=dt
	coyote-=dt
	if air:
		vy-=gravity*dt
		p.y+=vy*dt
		var target: float=next.height(p)
		if vy<0 and target>=-4.8 and p.y<=target and p.y>=target-1.35:
			stage+=1
			chain+=1
			p.y=target
			air=false
			vy=0
			coins+=mini(chain,5)
			place(stage+5)
			event.emit("land")
		elif vy<0 and safe and p.y<=floor_y and depth<6:
			p.y=floor_y
			air=false
			vy=0
		elif p.y < -9:
			if boost&4:
				boost &= ~4
				stage+=1
				place(stage+5)
				p=next.position+Vector3(0,-.51,3)
				vy=0
				vx=0
				chain=0
				air=false
				event.emit("rescue")
			else:
				event.emit("fall")
				return
	pilot.position=p
	pilot.rotation.z=lerpf(pilot.rotation.z,-vx*.027,dt*9)
	var bend := -atan2(drift,17.) if air else -atan2(next.position.x-here.position.x,21.)*smoothstep(-1.,5.,depth)
	pilot.rotation.y=lerp_angle(pilot.rotation.y,bend-vx*.065,dt*9)
	pilot.animate("RunningJump" if air and vy>-6 else ("Swimming" if air else "Run"))
	for world in [here,next]:
		var got: int=world.harvest(p,4.6 if boost&2 else 1.48,age)
		if got:
			coins+=got*(2 if boost&1 else 1)
			event.emit("coin")
