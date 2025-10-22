class_name Bullet
extends Area2D

const SPEED : float = 300.0
const BOOM = preload("res://Scenes/Boom/Boom.tscn")


var _dir : Vector2 


func _ready() -> void:
	var _player_ref : Player = get_tree().get_first_node_in_group(Player.GROUP_NAME)
	if !_player_ref:
		push_error("Bullet can't find player")
		queue_free()
	_dir = global_position.direction_to(_player_ref.global_position)
	look_at(_player_ref.global_position)


func _physics_process(delta: float) -> void:
	position += _dir * SPEED * delta


func _on_body_entered(_body: Node2D) -> void:
	var boom : Boom = BOOM.instantiate()
	boom.position = global_position
	get_tree().get_first_node_in_group("Bullets").add_child(boom)
	queue_free()
