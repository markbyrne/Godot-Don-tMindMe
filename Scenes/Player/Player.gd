class_name Player
extends CharacterBody2D

const WALK : float = 300.0
const SPRINT : float = 500.0
const GROUP_NAME : String = "Player"


func _enter_tree() -> void:
	add_to_group(GROUP_NAME)


func _physics_process(_delta: float) -> void:
	velocity = _get_speed_from_input() * _get_direction_from_input()
	if velocity != Vector2.ZERO:
		rotation = velocity.angle()
	move_and_slide()


func _get_direction_from_input() -> Vector2:
	var direction : Vector2 = Vector2.ZERO
	direction.x = Input.get_axis("left","right")
	direction.y = Input.get_axis("up","down")
	return direction.normalized()


func _get_speed_from_input() -> float:
	return SPRINT if Input.is_action_pressed("sprint") else WALK


func _on_hit_box_area_entered(_area: Area2D) -> void:
	SignalHub.emit_on_player_died()
