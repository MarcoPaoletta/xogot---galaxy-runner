extends RefCounted
## One local save. Resource purchases commit immediately, including queued boosts.
const FILE := "user://galaxy_runner.cfg"
const PRICES := [[5,6,9],[0,0,0,0,0],[10,14,18],[6,12,20,28]]
const ITEMS := [["Double gold","Magnet","Rescue"],["Pearl","Aqua","Coral","Iris","Lime"],["George","Stan","Leela"],["Gardens","Mech bay","Starship","Observatory"]]
var bank := 0
var best := 0
var color := 0
var pet := -1
var owned := 0
var built := 0
var boost := 0
var sound := true
var route := false
var saved := true

func _init() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(FILE)!=OK: return
	for key in ["bank","best","color","pet","owned","built","boost","sound","route"]:
		var value: Variant = cfg.get_value("pilot",key,get(key))
		if typeof(value)==typeof(get(key)): set(key,value)
	color = clampi(color,0,4)
	pet = clampi(pet,-1,2)
	route = route and bool(built & 8)

func save() -> void:
	var cfg := ConfigFile.new()
	for key in ["bank","best","color","pet","owned","built","boost","sound","route"]:
		cfg.set_value("pilot",key,get(key))
	saved = cfg.save(FILE)==OK

func status(page: int, i: int) -> String:
	var bit := 1<<i
	match page:
		0:
			if boost & bit: return "Ready"
		1: return "Wearing" if color==i else "Wear"
		2:
			if owned & bit: return "Following" if pet==i else "Equip"
		3:
			if built & bit: return "Built"
	return str(PRICES[page][i])+" gold"

func purchase(page: int, i: int) -> String:
	if page==2 and not built&2: return "Build the mech bay first"
	var cost: int = PRICES[page][i]
	var bit := 1<<i
	if status(page,i) in ["Ready","Wearing","Following","Built"]: return "Already selected"
	if page==2 and owned&bit: cost=0
	if bank<cost: return "Need %d more gold" % (cost-bank)
	bank -= cost
	match page:
		0: boost |= bit
		1: color=i
		2:
			owned |= bit
			pet=i
		3:
			built |= bit
			if i==3: route=true
	save()
	return ""
