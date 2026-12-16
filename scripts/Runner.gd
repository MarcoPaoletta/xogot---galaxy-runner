extends Node3D
## Drives the supplied rig and keeps suit changes local to the player.
const COLORS = ["fff0d2","27e6fc","ff7851","9b72ff","87ff79"]
@onready var animator: AnimationPlayer = $Pilot.find_children("*","AnimationPlayer",true,false)[0]
@onready var skin: MeshInstance3D = $Pilot.find_child("BaseAlien",true,false)
var pose := ""

func _ready() -> void:
	for i in [0,1,2,5]:
		var mat: StandardMaterial3D = skin.mesh.surface_get_material(i).duplicate()
		mat.albedo_color = Color(["fff0d2","ff883a","7eeaff","ffffff","ffffff","fafaff"][i])
		mat.roughness = .23
		if i == 2:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.albedo_color.a = .23
		skin.set_surface_override_material(i,mat)
	animate("Idle")

func dye(index: int) -> void:
	skin.get_surface_override_material(0).albedo_color = Color(COLORS[index])

func animate(action: String) -> void:
	if action == pose: return
	pose = action
	var clip := "AlienArmature|Alien_"+action
	animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR if action in ["Run","Walk","Idle","Swimming"] else Animation.LOOP_NONE
	animator.play(clip,.13,1.2 if action=="Run" else 1.0)
