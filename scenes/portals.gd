extends Area2D
class_name Portal

@export var next_portal: Portal

func _on_body_entered(body: Node2D) -> void:
	var marker: Marker2D = next_portal.get_node_or_null("Marker2D")
	if body is Player and next_portal and marker:
		body.teleport_to_position(marker.global_position)
