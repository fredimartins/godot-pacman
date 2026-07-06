extends Node2D
class_name Pellet

signal pellet_eaten(pellet: Pellet)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		pellet_eaten.emit(self)
		queue_free()
