class_name NPC
extends CharacterBody2D


enum STATE{Patrol,Chase,Search}


const FOV : Dictionary[STATE, float] = {STATE.Patrol: 60.0, STATE.Chase: 90.0, STATE.Search: 120.0}
const SPEED : Dictionary[STATE, float] = {STATE.Patrol: 100.0, STATE.Chase: 200.0, STATE.Search: 200.0}
const BULLET = preload("res://Scenes/Bullet/Bullet.tscn")


@onready var debug_label: Label = $DebugLabel
@onready var nav_agent: NavigationAgent2D = $NavAgent2D
@onready var player_detect: RayCast2D = $PlayerDetect
@onready var search_timer: Timer = $SearchTimer
@onready var chasing_sprite: Sprite2D = $ChasingSprite
@onready var searching_sprite: Sprite2D = $SearchingSprite
@onready var gasp_sound: AudioStreamPlayer2D = $GaspSound
@onready var shoot_timer: Timer = $ShootTimer
@onready var gun_loc: Marker2D = $GunLoc
@onready var gun_sound: AudioStreamPlayer2D = $GunSound


var _state : STATE = STATE.Patrol
var _partol_path : Path2D
var _patrol_point : int = 0
var _player_ref : Player
var _search_rotation = 0.0
var _can_shoot : bool = true



func _ready() -> void:
	if get_parent() is not Path2D:
		push_error("NPC must be a child of a Patrol Path (Path2D). Removing orphan NPC.")
		queue_free()
	else: 
		_partol_path = get_parent()
	_process_patrolling()
	
	_set_new_search_rotation()
	
	_player_ref = get_tree().get_first_node_in_group(Player.GROUP_NAME)
	if !_player_ref:
		push_error("Unable to find player.")
		queue_free()


func _physics_process(_delta: float) -> void:
	_update_behavior()
	_process_behavior(_delta)
	_update_movement()
	_update_raycast()
	_set_label()


func _update_raycast() -> void:
	player_detect.look_at(_player_ref.global_position)


func is_in_FOV() -> bool:
	return abs(rad_to_deg(transform.x.angle_to(global_position.direction_to(_player_ref.global_position)))) < FOV[_state]


func _player_is_seen() -> bool:
	return is_in_FOV() and player_detect.get_collider() is Player


func _update_behavior() -> void:
	if _player_is_seen():
		if _state != STATE.Chase:
			gasp_sound.play()
			_state = STATE.Chase
		search_timer.stop()
	elif _state == STATE.Chase:
		_state = STATE.Search
		search_timer.start()
	else:
		pass


func _face_target_point() -> void:
	rotation = global_position.direction_to(nav_agent.get_next_path_position()).angle()


func _set_velocity() -> void:
	velocity = transform.x * SPEED[_state]
	

func _update_movement() -> void:
	if not nav_agent.is_navigation_finished():
		_face_target_point()
		_set_velocity()
		move_and_slide()
		


func _process_patrolling() -> void:
	if nav_agent.is_navigation_finished():
		_patrol_point += 1
		nav_agent.target_position = _partol_path.curve.get_point_position(_patrol_point % _partol_path.curve.point_count)


func _shoot() -> void:
	_can_shoot = false
	var bullet : Bullet = BULLET.instantiate()
	bullet.position = gun_loc.global_position
	get_tree().get_first_node_in_group("Bullets").add_child(bullet)
	gun_sound.play()
	shoot_timer.start()

func _process_chase() -> void:
	nav_agent.target_position = _player_ref.global_position
	if _can_shoot:
		_shoot()


func _set_new_search_rotation():
	_search_rotation = randf_range(-PI, PI)
	await get_tree().create_timer(2.0).timeout
	_set_new_search_rotation()
	

func _look_around(_delta: float) -> void:
	rotation = lerp_angle(rotation, _search_rotation, 2.0 * _delta)
	
	
func _process_search(_delta: float) -> void:
	if nav_agent.is_navigation_finished():
		_look_around(_delta)
	

func _process_behavior(_delta: float) -> void:
	match _state:
		STATE.Patrol:
			_process_patrolling()
			chasing_sprite.hide()
			searching_sprite.hide()
		STATE.Chase:
			_process_chase()
			chasing_sprite.show()
			searching_sprite.hide()
		STATE.Search:
			_process_search(_delta)
			searching_sprite.show()
			chasing_sprite.hide()


func _set_label() -> void:
	debug_label.text = """
		State: %s
		Finished: %s
		Reached: %s
		Reachable: %s
		Tgt Pos: %s
		""" % [STATE.keys()[_state], nav_agent.is_navigation_finished(), nav_agent.is_target_reached(), nav_agent.is_target_reachable(), nav_agent.target_position]
	debug_label.rotation = -rotation


func _on_search_timer_timeout() -> void:
	_state = STATE.Patrol


func _on_shoot_timer_timeout() -> void:
	_can_shoot = true
