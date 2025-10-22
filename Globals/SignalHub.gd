extends Node


signal _on_pickup_collected()
signal _on_show_exit()
signal _on_reached_exit()
signal _on_player_died()


func emit_on_pickup_collected() -> void:
	_on_pickup_collected.emit()
	
	
func emit_on_show_exit() -> void:
	_on_show_exit.emit()


func emit_on_reached_exit() -> void:
	_on_reached_exit.emit()


func emit_on_player_died() -> void:
	_on_player_died.emit()
