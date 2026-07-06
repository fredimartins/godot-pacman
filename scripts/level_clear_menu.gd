extends CanvasLayer
class_name LevelClearMenu

signal next_level_requested

@onready var next_level_button: Button = $PanelContainer/VBoxContainer/NextLevelButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	next_level_button.pressed.connect(_on_next_level_pressed)


func _on_next_level_pressed() -> void:
	next_level_requested.emit()
