extends Node

const SAVE_PATH = "user://save.json"
const SELL_RATIO= 0.5
var tokens = 0
signal tokens_changed(new_tokens: float)
var SHOP := [
	{"id": "gpu", "name": "GPU", "base cost": 10, "rate": .05, "count": 0, "mult": 1.0, "revealed": false, "desc":"attention is all you need.. +1000 of these"},
	{"id": "rack", "name": "Server Rack", "base cost": 100, "rate": .3, "count": 0, "mult":1.0, "revealed": false, "desc":"get it while you can!"},
	{"id": "datacenter", "name": "Datacenter", "base cost":1500, "rate": 1, "count":0, "mult":1.0, "revealed": false, "desc":"built in a rich NOVA suburban neighborhood"}
]
var UPGRADES := [
	{"id": "cuda", "name": "CUDA Cores (GPU x2)", "cost": 100, "bought": false, "target": "gpu", "mult": 2.0, "revealed":false, "desc":"how many cores you said??"},
	{"id": "prompt_eng", "name": "Prompt Engineering", "cost":50, "target":"click", "mult":2.0, "bought":false, "revealed":false, "desc":""}
]
var lifetime_tokens = 0.0
var model_version=0.0
var click_power =1.0

func sell_price(item:Dictionary)->float:
	return item["base cost"]*pow(1.15, item.count-1)*SELL_RATIO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_game()
	var t = Timer.new()
	t.wait_time = 30
	t.autostart= true
	t.timeout.connect(save_game)
	add_child(t)
	#pass # Replace with function body.

func prestige_points() -> float:
	return floor(sqrt(lifetime_tokens/1e6))
	
func prestige():
	model_version += prestige_points()
	tokens=0
	lifetime_tokens=0
	click_power=1.0
	for item in SHOP:
		item.count=0
		item.mult=1.0
		item.revealed=false
	for upgrade in UPGRADES:
		upgrade.bought=false
		upgrade.revealed=false
	tokens_changed.emit(tokens)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	add_tokens(total_rate()* delta)
	
#func _on_button_pressed(power: int) -> void:
func add_tokens(amount: float):
	tokens+=amount
	tokens_changed.emit(tokens);
	if(amount>0):
		lifetime_tokens+=amount

func total_rate() -> float:
	var total = 0
	for item in SHOP:
		total+=item["count"] * item["rate"] *item["mult"]
	return total * (1 + 0.1*model_version)

func get_item(id: String) -> Dictionary:
	for item in SHOP:
		if item.id == id:
			return item
	return {}

func get_upgrade(id: String) -> Dictionary:
	for upgrade in UPGRADES:
		if upgrade.id == id:
			return upgrade
	return {}
	
func cost(item: Dictionary):
	return item["base cost"]*pow(1.15, item["count"])

func buy(item_id: String):
	var item = get_item(item_id)
	var price = cost(item)
	if tokens >= price:
		item["count"] +=1
		add_tokens(-price)
		tokens_changed.emit(tokens)
	else:
		return

func sell(item_id: String):
	var item = get_item(item_id)
	if item.count>=1:
		tokens+=sell_price(item)
		item.count-=1
		tokens_changed.emit(tokens)
	else:
		return
		
func buy_upgrade(item_id: String):
	var item = get_upgrade(item_id)
	if tokens>=item.cost:
		item.bought = true
		add_tokens(-item.cost)
		tokens_changed.emit(tokens)
		if item.target=="click":
			click_power*=item.mult
		else:
			get_item(item.target).mult *= item.mult
	else:
		return
		
func save_game():
	var counts = {}
	var upgrades={}
	for item in SHOP:
		counts[item.id] = item.count
	for item in UPGRADES:
		upgrades[item.id] = item.bought
	var data = {"tokens": tokens, "lifetime_tokens": lifetime_tokens, "model version": model_version, "counts": counts, "upgrades": upgrades}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func load_game():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if data == null:
		return
	tokens = data.get("tokens", 0.0)
	lifetime_tokens = data.get("lifetime_tokens", 0.0)
	model_version = data.get("model version", 0.0)
	for item in SHOP:
		item.count = int(data.get("counts", {}).get(item.id, 0))
	for item in UPGRADES:
		item.bought = bool(data.get("upgrades", {}).get(item.id, false))
		if item.bought:
			get_item(item.target).mult *= item.mult
			
	tokens_changed.emit(tokens)

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
		
func format_num(n: float)-> String:
	if n<1:
		return "%f" %n
	var suffixes = ["", "K", "M", "B", "T", "Qa", "Qi"]
	var i = 0
	while abs(n)>=1000 and i < suffixes.size()-1:
		n/=1000
		i+=1
	if i==0:
		return "%d" %n
	return "%.2f%s" % [n, suffixes[i]]
