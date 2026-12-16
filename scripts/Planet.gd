extends Node3D
## One reusable sphere. Landing tests sample the same radius as the visible mesh.
const SOIL = ["b878ff","39d9a2","ff7445","59c6fc","ff73bf"]
const NAMES = ["Luna","Canopy","Ember","Glacier","Aurora"]
const GRAVITY = [17.,15.,19.,16.,14.]
var index := 0
var kind := 0
var gold: Array[Node] = []
var surface: ShaderMaterial

func _ready() -> void:
	surface = $Crust.mesh.material.duplicate()
	$Crust.material_override = surface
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
	$Launch.position.x = 0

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
