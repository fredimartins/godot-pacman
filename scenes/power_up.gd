extends Area2D
class_name PowerUp

signal power_up_used
signal power_up_end

@onready var timer: Timer = $Timer

var is_active := false

func _ready() -> void:
	add_to_group("powerups")
	timer.wait_time = get_tree().current_scene.ghost_scared_time

func _on_body_entered(body: Node2D) -> void:
	if is_active:
		return

	if not body is Player:
		return

	is_active = true
	hide()
	monitoring = false
	power_up_used.emit()
	timer.start()

func _on_timer_timeout() -> void:
	power_up_end.emit()
	queue_free()
