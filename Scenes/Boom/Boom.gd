class_name Boom
extends AnimatedSprite2D

@onready var boom: AnimatedSprite2D = $"."


func _on_animation_finished() -> void:
	queue_free()
