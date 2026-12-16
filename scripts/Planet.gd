@tool
extends Node3D
## One reusable Quaternius world. Landing tests sample the same radius as the visible mesh.
const SOIL = ["9556d3","f08a36","d94529","359de3","ef539f"]
const NAMES = ["Luna","Topaz","Ember","Glacier","Aurora"]
const GRAVITY = [17.,15.,19.,16.,14.]
@export_range(0,4) var preview_biome := 0:
	set(value):
		preview_biome=value
		if Engine.is_editor_hint() and is_node_ready(): preview()
var index := 0
var kind := 0
var gold: Array[Node] = []
var surface: ShaderMaterial

func preview() -> void:
	if not surface: return
	surface.set_shader_parameter("soil",Color(SOIL[preview_biome]))
	for i in 5: get_node("Biome"+str(i)).visible = i==preview_biome

func _ready() -> void:
	var ground: MeshInstance3D = $Terrain.find_children("*","MeshInstance3D",true,false)[0]
	surface = ground.material_override.duplicate()
	ground.material_override = surface
	if Engine.is_editor_hint():
		preview()
		return
	for i in 5: gold.append(get_node("Gold"+str(i)))

func arrange(number: int, center: float, special: bool) -> void:
	index = number
	position.x = center
	position.z = -21.0*index
	kind = 4 if special and number%3==1 else number%4
	surface.set_shader_parameter("soil",Color(SOIL[kind]))
	for i in 5:
		get_node("Biome"+str(i)).visible = i==kind
		var coin: Node3D = gold[i]
		coin.visible = true
		coin.position.x = sin(i*PI/4)*sin(number*2.1)*1.65
		coin.position.y = height(coin.global_position)+1.0


func height(point: Vector3) -> float:
	var flat := Vector2(point.x-position.x,point.z-position.z)
	if flat.length_squared() > 81: return -100.0
	return sqrt(81-flat.length_squared())-9

func harvest(point: Vector3, radius: float, time: float) -> int:
	var count := 0
	for coin in gold:
		if not coin.visible: continue
		coin.rotation.y = sin(time*3+coin.position.z)*1.15
		if coin.global_position.distance_squared_to(point+Vector3.UP) < radius*radius:
			count += 2 if kind==4 else 1
			coin.hide()
	return count
