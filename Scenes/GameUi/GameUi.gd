extends Control

@onready var score_label: Label = $MC/ScoreLabel
@onready var audio_player: AudioStreamPlayer = $AudioPlayer
@onready var you_won_label: Label = $YouWonLabel
@onready var game_over_label: Label = $GameOverLabel

var _total_pickups : int
var _pickups_remaining : int


func _ready() -> void:
	call_deferred("_deferred_setup")
	
	
func _deferred_setup() -> void:
	_total_pickups = len(get_tree().get_first_node_in_group("Pickups").get_children())
	_pickups_remaining = _total_pickups
	_update_label()


func _enter_tree() -> void:
	SignalHub._on_pickup_collected.connect(_on_pickup_collected)
	SignalHub._on_reached_exit.connect(_on_reached_exit)
	SignalHub._on_player_died.connect(_on_player_died)
	
	
func _on_reached_exit() -> void:
	you_won_label.show()
	get_tree().paused = true
	

func _on_player_died() -> void:
	game_over_label.show()
	get_tree().paused = true


func _on_pickup_collected() -> void:
	_pickups_remaining -= 1
	_update_label()
	if _pickups_remaining == 0:
		SignalHub.emit_on_show_exit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit"):
		GameManager.load_main_scene()
		

func _update_label() -> void:
	score_label.text = "%d/%d" % [_total_pickups-_pickups_remaining, _total_pickups]
