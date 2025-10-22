class_name Exit
extends Area2D


func _enter_tree() -> void:
	SignalHub._on_show_exit.connect(_on_show_exit)
	

func _on_show_exit() -> void:
	show()
	set_deferred("monitorable", true)
	set_deferred("monitoring", true)


func _on_body_entered(_body: Node2D) -> void:
	hide()
	SignalHub.emit_on_reached_exit()
