extends Node3D
## The shop pads share one walkable concourse. Fingers can tap a destination.
var destination := Vector2.INF
var near := -1

func refresh(flags: int) -> void:
	$Bots.visible=bool(flags&2)
	$Ship.visible=bool(flags&4)
	$Observatory.visible=bool(flags&8)
	$Habitat.visible=bool(flags&4)
	for i in 12: get_node("Garden"+str(i)).visible = i%3==0 or bool(flags&1)

func walk(actor: Node3D, axis: Vector2, dt: float) -> void:
	var p := Vector2(actor.position.x,actor.position.z-position.z)
	if axis.length()>0: destination=Vector2.INF
	if destination!=Vector2.INF:
		axis=(destination-p).normalized()
		if p.distance_to(destination)<.15:
			destination=Vector2.INF
			axis=Vector2.ZERO
	var next := p+axis.limit_length()*dt*6
	next.x=clampf(next.x,-7.7,7.7)
	next.y=clampf(next.y,.1,5)
	if absf(next.x)>3.4: next.y=minf(next.y,2.65)
	actor.position=position+Vector3(next.x,.065,next.y)
	if axis.length()>.1: actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-axis.x,-axis.y),dt*14)
	actor.animate("Run" if axis.length()>.1 else "Idle")
	near=-1
	for i in 3:
		if next.distance_to(Vector2(i*6-6,.55))<2.25: near=i
