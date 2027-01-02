extends Button



func _on_pressed() -> void:
	GlobalScript.exit_title = true
	print(GlobalScript.exit_title)
