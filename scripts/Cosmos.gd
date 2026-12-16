extends Node2D
## A full-bleed nebula with independent drifting foreground stars.
const SKY = preload("res://art/nebula.jpg")
var time := 0.0
func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var size := get_viewport_rect().size
	var span := Vector2(SKY.get_size())*maxf(size.x/1920.,size.y/1080.)*1.06
	draw_texture_rect(SKY,Rect2((size-span)*.5+Vector2(18*sin(time*.06),0),span),false)
	for i in 85:
		var pt := Vector2(fposmod(i*719.3+time*4,size.x),fposmod(i*377.8+time*2,size.y))
		var k := .5+.5*sin(time*2+i*7)
		draw_circle(pt,1+k,Color(.75,.93,1,k))
