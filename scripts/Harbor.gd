extends Node3D
## Four walkable districts. Both tap routing and free movement share the deck footprint.
const RADII := [7.4,6.3,8.9,9.85]
var centers: Array[Vector2]=[]
var route := PackedVector2Array()
var grid := AStarGrid2D.new()
var near := -1
var flags := -1
var district := 3
var at_dock := false
var obstacles: Array[Vector3]=[]

func _ready() -> void:
	for zone in [$Sol,$Iris,$Polar,$Atoll]:
		centers.append(Vector2(zone.position.x,zone.position.z))
	grid.region=Rect2i(-86,-78,174,103)
	grid.cell_size=Vector2(.5,.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()

const SITES = [Vector3(-4,0,3.4),Vector3(0,0,-4.7),Vector3(4,0,3.4),Vector3(-4,0,-3.4),Vector3(0,0,5)]
func site(index: int) -> Vector3:
	return $Polar.position+SITES[index]

func preview(i: int, index: int, shown: bool) -> void:
	var obj: Node3D=[$Garden1,$Bots,$Habitat,$Observatory][i]
	obj.visible=shown
	obj.position=site(index)
	if i==0:
		$Garden2.visible=shown
		$Garden1.position.x-=.78
		$Garden2.position=site(index)+Vector3(.73,0,.4)
	if i==1: obj.scale=Vector3.ONE*.445
	if i==2:
		obj.scale=Vector3.ONE*.42
		obj.position.x+=.85

func refresh(upgrades: int, plots: Array) -> void:
	if upgrades==flags: return
	flags=upgrades
	$Bots.visible=bool(flags&2)
	$Observatory.visible=bool(flags&8)
	$Habitat.visible=bool(flags&4)
	for i in 12: get_node("Garden"+str(i)).visible = i%3==0 or bool(flags&1)
	for i in 4: preview(i,plots[i],bool(flags&(1<<i)))
	obstacles.clear()
	for obj in [$Boost,$Suit,$Bots,$Docked,$Observatory,$Habitat,$Operations,$Surveyor]:
		if not obj.visible: continue
		var radius: float={"Boost":2.65,"Suit":2.35,"Bots":2.1,"Docked":2.03,"Observatory":1.2,"Habitat":2.2,"Operations":3.15,"Surveyor":1.65}[str(obj.name)]
		obstacles.append(Vector3(obj.position.x-(.85 if obj==$Habitat else 0.),obj.position.z,radius))
	for x in range(-86,88):
		for y in range(-78,25):
			grid.set_point_solid(Vector2i(x,y),not allowed(Vector2(x,y)*.5))

func allowed(p: Vector2) -> bool:
	var valid := (absf(p.y)<1.55 and p.x>=-30 and p.x<=32) or (absf(p.x)<1.55 and p.y>=-30 and p.y<=0)
	for i in 4:
		if p.distance_squared_to(centers[i])<=RADII[i]*RADII[i]: valid=true
	if not valid: return false
	for obstacle in obstacles:
		if p.distance_squared_to(Vector2(obstacle.x,obstacle.y))<obstacle.z*obstacle.z: return false
	return true

func local_point(world: Vector3) -> Vector2:
	var offset := to_local(world)
	return Vector2(offset.x,offset.z)

func navigate(actor: Node3D, target: Vector2) -> bool:
	if not allowed(target): return false
	var start := Vector2i((local_point(actor.position)*2).round())
	var end := Vector2i((target*2).round())
	if grid.is_point_solid(start):
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
			if not grid.is_point_solid(start+d):
				start+=d
				break
	route=grid.get_point_path(start,end)
	return not route.is_empty()

func walk(actor: Node3D, axis: Vector2, dt: float) -> void:
	var p := local_point(actor.position)
	if axis.length()>0: route.clear()
	while not route.is_empty() and p.distance_to(route[0])<.16: route.remove_at(0)
	if not route.is_empty(): axis=(route[0]-p).normalized()
	var next := p+axis.limit_length()*dt*8.6
	if not allowed(next):
		if allowed(Vector2(p.x,next.y)): next.x=p.x
		elif allowed(Vector2(next.x,p.y)): next.y=p.y
		else: next=p
	var on_bridge := (absf(next.x)>9.2 and absf(next.y)<1.7) or (next.y < -9.4 and absf(next.x)<1.7)
	actor.position=position+Vector3(next.x,.095 if on_bridge else .035,next.y)
	if axis.length()>.1: actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-axis.x,-axis.y),dt*14)
	actor.animate("Run" if next.distance_to(p)>.001 else "Idle")
	near=-1
	at_dock=next.distance_to(local_point($Docked.global_position))<4.05
	district=-1
	for i in 4:
		var distance := next.distance_to(centers[i])
		if distance<RADII[i]: district=i
		if i<3 and distance<2.55: near=i
