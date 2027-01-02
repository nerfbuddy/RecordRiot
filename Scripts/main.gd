extends Node2D

var level = 1
var current_level_root: Node = null



# Loads level upon startup
func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	_load_level(level)

# Tells where to load the next level
func _load_level(level_number: int) -> void:
	if current_level_root:
		current_level_root.queue_free()
		
	var level_path = "res://Scenes/Levels/Level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	
func _setup_level(level_root: Node) -> void:
	var level_exit = level_root.get_node_or_null("Level Exit")
	if level_exit:
		level_exit.body_entered.connect(_on_level_exit_body_entered)
		
		
func _on_level_exit_body_entered(body: Node2D) -> void:
	print("hi")
	if body.name == "DJ_Simon":
		level += 1
		call_deferred("_load_level", level)

func _process(_delta: float) -> void:
	if GlobalScript.exit_title:
		level += 1
		call_deferred("_load_level", level)
		GlobalScript.exit_title = false
