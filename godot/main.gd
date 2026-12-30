extends Node2D

var shop_buttons={}
var upgrade_buttons={}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameState.tokens_changed.connect(_on_tokens_changed)
	for item in GameState.SHOP:
		var row = HBoxContainer.new()
		var buy_b = Button.new()
		var sell_b = Button.new()
		buy_b.tooltip_text=item.desc
		buy_b.pressed.connect(GameState.buy.bind(item.id))
		sell_b.pressed.connect(GameState.sell.bind(item.id))
		row.add_child(buy_b)
		row.add_child(sell_b)
		$CanvasLayer/UI/Shop.add_child(row)
		shop_buttons[item.id]= {"row": row, "buy": buy_b, "sell": sell_b}
	for item in GameState.UPGRADES:
		var b = Button.new()
		b.tooltip_text=item.desc
		b.pressed.connect(GameState.buy_upgrade.bind(item.id))
		$CanvasLayer/UI/Upgrades.add_child(b)
		upgrade_buttons[item.id]=b
	$CanvasLayer/UI/VBoxContainer/Prestige.pressed.connect(GameState.prestige)
	update_shop()
	update_upgrades()

func update_shop():
	for item in GameState.SHOP:
		var price=GameState.cost(item)
		var buy_b=shop_buttons[item.id]["buy"]
		buy_b.text = "%s (Current Stock: %d) (Buy $%s)" % [item.name, item.count, GameState.format_num(price)]
		buy_b.disabled=GameState.tokens<price
		var sell_b = shop_buttons[item.id]["sell"]
		sell_b.text = "Sell $%d" % GameState.sell_price(item)
		sell_b.disabled=item.count<=0
		
		if GameState.tokens>=.3*price or item.count>0:
			item.revealed=true
		buy_b.visible=item.revealed
		sell_b.visible=item.revealed and item.count>0
		
func update_upgrades():
	for item in GameState.UPGRADES:
		var price = item.cost
		var b = upgrade_buttons[item.id]
		b.text = "%s (%d)" % [item.name, price]
		b.disabled=GameState.tokens<price
		
		if GameState.tokens>=.3*price:
			item.revealed=true
		b.visible = item.revealed and not item.bought

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_tokens_changed(amount: float):
	#GameState.add_tokens(amount);
	$CanvasLayer/UI/VBoxContainer/Label.text = "Tokens: %s" % GameState.format_num(GameState.tokens)
	$CanvasLayer/UI/VBoxContainer/RateLabel.text = "%s tokens/sec" % GameState.format_num(GameState.total_rate())
	var pts = GameState.prestige_points()
	$CanvasLayer/UI/VBoxContainer/Prestige.text = "Release v%d (+%s)" % [GameState.model_version, GameState.format_num(pts)]
	$CanvasLayer/UI/VBoxContainer/Prestige.disabled = pts < 1
	update_shop()
	update_upgrades()

#func buy(item_id: String):
#	GameState.buy(item_id)
#	"%s (%d)" % [name, GameState.cost(GameState.get_item(name))];
	
	
