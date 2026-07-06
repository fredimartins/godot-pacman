extends CanvasLayer
class_name GameClearMenu

signal restart_game_requested

@onready var points = $PanelContainer/VBoxContainer/PointsLabelValue
@onready var restartGameButton = $PanelContainer/VBoxContainer/RestartGameButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	points.text = str(GameManager.total_points)
	restartGameButton.pressed.connect(_on_restart_game_pressed)

func _on_restart_game_pressed() -> void:
	restart_game_requested.emit()
