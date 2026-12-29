extends Button

#@onready var click : Button = $Prompt
var power = 1
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(func(): _on_button_pressed(GameState.click_power))
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_button_pressed(amt: int):
	GameState.add_tokens(amt)
	spawn_popup()
	
func spawn_popup():
	var l = Label.new()
	l.text = "+" + GameState.format_num(GameState.click_power)
	l.position = get_local_mouse_position()
	add_child(l)
	var tw = create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y-40, .6)
	tw.tween_property(l,"modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(l.queue_free)
