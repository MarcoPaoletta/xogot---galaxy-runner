extends Node3D
## Follows with spring-like damping while the mech plays its own idle cycle.
func equip(index: int) -> void:
	visible = index >= 0
	for child in get_children():
		child.visible = child.get_index() == index
		var animator: AnimationPlayer = child.find_children("*","AnimationPlayer",true,false)[0]
		if child.visible:
			animator.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
			animator.play("Idle")
		else: animator.stop()

func follow(target: Node3D, dt: float, time: float) -> void:
	if not visible: return
	position = position.lerp(target.position+Vector3(1.3,.85+.2*sin(time*4),.65),1-exp(-8*dt))
	rotation.y = lerp_angle(rotation.y,target.rotation.y+PI,dt*7)
