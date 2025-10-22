class_name Pickup
extends Area2D

const PILL_1 = preload("res://assets/images/pill1.png")
const PILL_2 = preload("res://assets/images/pill2.png")

const TEXTURES = [PILL_1, PILL_2]

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound


func _ready() -> void:
	sprite_2d.texture = TEXTURES.pick_random()


func _on_body_entered(_body: Node2D) -> void:
	hide()
	pickup_sound.play()
	SignalHub.emit_on_pickup_collected()


func _on_pickup_sound_finished() -> void:
	queue_free()
