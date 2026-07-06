extends Area2D
class_name Ghost

const ghostStateS = {
	"PATROL": "PATROL",
	"CHASING": "CHASING",
	"SCARED": "SCARED"
}

@export var speed := 128.0
@export var ghost_color: Color = Color.RED
@export var tile_map: TileMapLayer
@export var vision_size := 100
@export var vision_percentage := 0.8
@export var scared_waypoint: Marker2D = null
@export var ghost_points := 100

@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var body: Sprite2D = $SpriteBody
@onready var eyes: Sprite2D = $SpriteEyes
@onready var animation := $AnimationPlayer
@onready var visionFront := $VisionFront
@onready var visionBack := $VisionBack

var waypoints: Array[Marker2D] = []
var current_waypoint_index := 0
var direction := Vector2.RIGHT
var pursuit: Player = null
var current_state = ghostStateS.PATROL

signal ghost_touch_player

func _ready() -> void:
	current_state = ghostStateS.PATROL
	animation.play("default")
	navigation_agent.path_desired_distance = 4.0
	navigation_agent.target_desired_distance = 4.0
	
	load_waypoints_by_name()
	call_deferred("setup_navigation")
	call_deferred("connect_powerups")

func connect_powerups() -> void:
	for powerup_node in get_tree().get_nodes_in_group("powerups"):
		var powerup := powerup_node as PowerUp
		if powerup == null:
			continue

		if not powerup.power_up_used.is_connected(_on_powerup):
			powerup.power_up_used.connect(_on_powerup)

		if not powerup.power_up_end.is_connected(_on_powerup_end):
			powerup.power_up_end.connect(_on_powerup_end)

func _on_powerup() -> void:
	if scared_waypoint == null:
		return

	animation.play("scared")
	current_state = ghostStateS.SCARED
	pursuit = null
	navigation_agent.target_position = scared_waypoint.global_position

func _on_powerup_end() -> void:
	current_state = ghostStateS.PATROL
	animation.play("default")
	setup_navigation()

func _physics_process(delta: float) -> void:
	verify_vision()
	verify_color()
	read_direction()
	navigation(delta)

func navigation(delta):
	if waypoints.is_empty():
		return

	var next_position := navigation_agent.get_next_path_position()
	direction = global_position.direction_to(next_position)
	global_position = global_position.move_toward(next_position, speed * delta)
	

	if global_position.distance_to(navigation_agent.target_position) <= navigation_agent.target_desired_distance:
		go_to_next_waypoint()
	
func verify_color():
	if current_state == ghostStateS.SCARED:
		body.modulate = Color.WHITE
	else:
		body.modulate = ghost_color
		
func verify_vision() -> void:
	if current_state == ghostStateS.SCARED:
		return

	if visionFront.get_collider() is Player:
		pursuit = visionFront.get_collider()
	elif visionBack.get_collider() is Player:
		pursuit = visionBack.get_collider()
		
	if not pursuit == null:
		navigation_agent.target_position = pursuit.global_position
		current_state = ghostStateS.CHASING

func read_direction() -> void:
	if absf(direction.x) > absf(direction.y):
		if direction.x > 0:
			eyes.texture = preload("res://assets/Ghost/Ghost_Eyes_Right.png")
			visionFront.target_position = Vector2.RIGHT * vision_size
			visionBack.target_position = Vector2.LEFT * ( vision_size * vision_percentage)
		elif direction.x < 0:
			eyes.texture = preload("res://assets/Ghost/Ghost_Eyes_Left.png")
			visionFront.target_position = Vector2.LEFT * vision_size
			visionBack.target_position = Vector2.RIGHT * ( vision_size * vision_percentage)
	elif direction.y > 0:
		eyes.texture = preload("res://assets/Ghost/Ghost_Eyes_Down.png")
		visionFront.target_position = Vector2.DOWN * vision_size
		visionBack.target_position = Vector2.UP * ( vision_size * vision_percentage)
	elif direction.y < 0:
		eyes.texture = preload("res://assets/Ghost/Ghost_Eyes_Up.png")
		visionFront.target_position = Vector2.UP * vision_size
		visionBack.target_position = Vector2.DOWN * ( vision_size * vision_percentage)

func load_waypoints_by_name() -> void:
	var waypoints_parent := get_node_or_null("../../MovementTargets/" + name + "/Waypoints")
	if waypoints_parent == null:
		push_warning("Nao achei os waypoints de " + name)
		return

	var index := 1
	while true:
		var waypoint := waypoints_parent.get_node_or_null(name + str(index))
		if waypoint == null:
			break

		if waypoint is Marker2D:
			waypoints.append(waypoint)

		index += 1


func setup_navigation() -> void:
	if tile_map == null or waypoints.is_empty():
		return

	navigation_agent.set_navigation_map(tile_map.get_navigation_map())
	navigate_to_current_waypoint()


func navigate_to_current_waypoint() -> void:
	navigation_agent.target_position = waypoints[current_waypoint_index].global_position


func go_to_next_waypoint() -> void:
	current_waypoint_index += 1

	if current_waypoint_index >= waypoints.size():
		current_waypoint_index = 0

	navigate_to_current_waypoint()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		ghost_touch_player.emit()
		if current_state == ghostStateS.SCARED:
			GameManager.add_points(ghost_points)
			queue_free()


func _on_pursuit_timer_timeout() -> void:
	if pursuit != null:
		navigation_agent.target_position = pursuit.global_position
