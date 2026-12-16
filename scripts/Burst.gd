extends Node2D
## Pickup and landing sparks with a short outward impulse.
var age := 0.0
var tint := Color("ffdb57")
func _process(delta: float) -> void:
	age += delta
	if age>.46: queue_free()
	queue_redraw()

func _draw() -> void:
	var t := age/.46
	for i in 12:
		var v := Vector2.from_angle(i*TAU/12)
		var p := v*(18+90*t)*(1-.3*(i%2))+Vector2.DOWN*t*t*38
		draw_line(p,p+v*(1-t)*18,Color(tint,1-t),4,true)
