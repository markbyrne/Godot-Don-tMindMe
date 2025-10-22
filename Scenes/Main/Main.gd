extends Control

@onready var hint_label: Label = $HintLabel


func _ready() -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quit"):
		get_tree().quit()
	elif event.is_action_pressed("space"):
		GameManager.load_level_scene()
