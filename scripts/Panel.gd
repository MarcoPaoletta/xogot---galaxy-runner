extends Node2D
## Shared canvas controls with the same hit rectangles for mouse and touch.
const CYAN = Color("83f8ff")
const GOLD = Color("ffcf53")
const INK = Color("110d36")
const LIGHT = Color("f6f6ff")
var buttons := {}
var face := FontVariation.new()
var heavy := FontVariation.new()
var w := 1280.
var h := 720.
var t := 0.
var hover := ""
var box := StyleBoxFlat.new()
@onready var game = get_parent().get_parent()

func _ready() -> void:
	face.base_font=preload("res://assets/fonts/LilitaOne-Regular.ttf")
	face.variation_embolden=.08
	heavy.base_font=preload("res://assets/fonts/LilitaOne-Regular.ttf")
	heavy.variation_embolden=.4
	heavy.variation_transform=Transform2D(Vector2.RIGHT,Vector2(-.21,1),Vector2.ZERO)
	box.set_corner_radius_all(26)
	box.set_border_width_all(2)
	box.anti_aliasing=true

func _process(dt: float) -> void:
	t+=dt
	w=get_viewport_rect().size.x
	h=get_viewport_rect().size.y
	queue_redraw()

func hit(p: Vector2) -> String:
	for id in buttons:
		if buttons[id].has_point(p): return id
	return ""

func label(s: String, x: float, y: float, sz: int=24, color: Color=LIGHT, title: bool=false) -> void:
	var f := heavy if title else face
	var pos := Vector2(round(x-f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*.5),round(y+sz*.34))
	draw_string_outline(f,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,9 if title else 4,INK)
	draw_string(f,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)

func panel(rect: Rect2, color: Color, border: Color) -> void:
	box.bg_color=color
	box.border_color=border
	draw_style_box(box,rect)

func button(id: String, s: String, x: float, y: float, width: float, height: float=60, prime: bool=false, sz: int=24) -> void:
	var rect := Rect2(x-width*.5,y-height*.5,width,height)
	buttons[id]=rect
	var active := id==hover
	if active: rect=rect.grow(3)
	panel(Rect2(rect.position+Vector2(0,5),rect.size),Color("492353") if prime else INK,INK)
	panel(rect,Color("078dd3") if prime else Color("241e58ed"),GOLD if prime else (CYAN if active else Color("8074e5")))
	label(s,x,y,sz,LIGHT if not active else GOLD,prime)

func toast() -> void:
	if game.notice_time>0:
		label(game.notice,w*.5,h*.21,31,GOLD)

const COIN=preload("res://art/Stargold.svg")
func wallet(amount: int) -> void:
	panel(Rect2(45,28,166,50),Color("151333ed"),Color("bba1ff"))
	draw_texture_rect(COIN,Rect2(6,8,88,88),false)
	label(str(amount),137,52,28,GOLD)
