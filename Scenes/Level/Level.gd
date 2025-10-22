extends Node2D

const PICKUP = preload("res://Scenes/Pickup/Pickup.tscn")
const EXIT = preload("res://Scenes/Exit/Exit.tscn")

@export var _pickup_count : int = 5

@onready var pickups: Node = $Pickups
@onready var concrete: TileMapLayer = $Tiles/Concrete
@onready var cell_size : int = concrete.tile_set.tile_size.x

func _ready() -> void:
	var ground_tiles : Array[Vector2i] = concrete.get_used_cells()
	for i in range(_pickup_count):
		var pickup : Pickup = PICKUP.instantiate()
		pickup.position = ground_tiles.pick_random() * cell_size
		pickups.add_child(pickup)
	
	var exit : Exit = EXIT.instantiate()
	exit.hide()
	exit.position = ground_tiles.pick_random() * cell_size
	add_child(exit)
