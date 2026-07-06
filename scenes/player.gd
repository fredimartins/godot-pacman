extends CharacterBody2D
class_name Player

var player_audios = {
	"chomp": preload("res://assets/Sounds/pacman_chomp.wav"),
	"death": preload("res://assets/Sounds/pacman_death.wav"),
	"eat_ghost": preload("res://assets/Sounds/pacman_eatghost.wav"),
	"power": preload("res://assets/Sounds/pacman_power_pellet.wav")
}

var loop_audios = ["chomp", "power"]

@export_category("Variables")
@export var default_speed: float = 128.0
@export var swipe_deadzone := 48.0

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var sound: AudioStreamPlayer2D = $Sound
@onready var ghost: Ghost = $"../Ghosts/Red"
@onready var body: Sprite2D = $Sprite2D

var direction := Vector2.ZERO
var is_dead := false
var is_powered_up := false
var speed := default_speed
var current_loop_audio := ""
var touch_start_position := Vector2.ZERO
var touch_index := -1

func _ready() -> void:
	animation.play("default")
	sound.stream = player_audios["chomp"]
	ghost.ghost_touch_player.connect(_on_catched)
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
	body.modulate = Color.RED
	is_powered_up = true
	speed = default_speed + 50
	play_sounds("power")

func _on_powerup_end() -> void:
	body.modulate = Color.WHITE
	is_powered_up = false
	speed = default_speed
	stop_loop_sound("power")

func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	read_input()

	velocity = direction * speed
	move_and_slide()

	if is_powered_up:
		play_sounds("power")
	elif direction != Vector2.ZERO:
		play_sounds("chomp")
	else:
		stop_loop_sound()
	
func _input(event: InputEvent) -> void:
	if is_dead:
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			touch_index = event.index
			touch_start_position = event.position
		elif event.index == touch_index:
			touch_index = -1

	elif event is InputEventScreenDrag and event.index == touch_index:
		var drag_offset: Vector2 = event.position - touch_start_position

		if drag_offset.length() >= swipe_deadzone:
			apply_touch_direction(drag_offset)
			touch_start_position = event.position


func read_input() -> void:

	if Input.is_action_pressed("left"):
		set_direction(Vector2.LEFT)
	elif Input.is_action_pressed("right"):
		set_direction(Vector2.RIGHT)
	elif Input.is_action_pressed("up"):
		set_direction(Vector2.UP)
	elif Input.is_action_pressed("down"):
		set_direction(Vector2.DOWN)

func apply_touch_direction(drag_offset: Vector2) -> void:
	if absf(drag_offset.x) > absf(drag_offset.y):
		if drag_offset.x > 0.0:
			set_direction(Vector2.RIGHT)
		else:
			set_direction(Vector2.LEFT)
	else:
		if drag_offset.y > 0.0:
			set_direction(Vector2.DOWN)
		else:
			set_direction(Vector2.UP)

func set_direction(new_direction: Vector2) -> void:
	direction = new_direction

	if new_direction == Vector2.LEFT:
		rotation_degrees = 180
	elif new_direction == Vector2.RIGHT:
		rotation_degrees = 0
	elif new_direction == Vector2.UP:
		rotation_degrees = 270
	elif new_direction == Vector2.DOWN:
		rotation_degrees = 90


func play_sounds(audio_name: String) -> void:
	if not player_audios.has(audio_name):
		return

	if is_dead:
		return

	if audio_name == "death":
		stop_loop_sound()
		play_parallel_sound(audio_name)
		return

	if audio_name in loop_audios:
		play_loop_sound(audio_name)
		return

	play_parallel_sound(audio_name)


func play_loop_sound(audio_name: String) -> void:
	if current_loop_audio == audio_name and sound.playing:
		return

	current_loop_audio = audio_name
	sound.stream = player_audios[audio_name]

	if not sound.playing:
		sound.play()
	else:
		sound.stop()
		sound.play()


func stop_loop_sound(audio_name := "") -> void:
	if audio_name != "" and current_loop_audio != audio_name:
		return

	current_loop_audio = ""

	if sound.playing:
		sound.stop()


func play_parallel_sound(audio_name: String) -> AudioStreamPlayer2D:
	var audio_player := AudioStreamPlayer2D.new()
	audio_player.stream = player_audios[audio_name]
	add_child(audio_player)
	audio_player.finished.connect(audio_finished.bind(audio_player))
	audio_player.play()
	return audio_player


func audio_finished(audio_player: AudioStreamPlayer2D) -> void:
	audio_player.queue_free()

func game_over() -> void:
	is_dead = true
	direction = Vector2.ZERO
	velocity = Vector2.ZERO
	stop_loop_sound()
	animation.play("death")


func teleport_to_position(target_position: Vector2) -> void:
	global_position = target_position

func _on_catched() -> void:
	if is_dead or ghost.current_state == ghost.ghostStateS.SCARED:
		return
	
	game_over()
	var death_audio := play_parallel_sound("death")
	await death_audio.finished
	GameManager.game_over()
