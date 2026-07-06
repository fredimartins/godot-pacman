extends Node2D

const PELLET_SCENE := preload("res://scenes/pellet.tscn")
const NAVIGATION_LAYER_ID := 0

@export_file("*.tscn") var next_level_scene: String
@export var ghost_scared_time := 5

@onready var walls: TileMapLayer = $Navigation
@onready var pellets: Node2D = $Pellets
@onready var points_label: Label = $UI/LabelPointsValue
@onready var ghost_home_area: Area2D = $ghost_home_area
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	configure_mobile_web()
	GameManager.start_level(points_label, next_level_scene)
	spawn_pellets_on_navigation()

func configure_mobile_web() -> void:
	if OS.has_feature("web") and DisplayServer.is_touchscreen_available():
		camera.zoom = Vector2.ONE


func spawn_pellets_on_navigation() -> void:
	for child in pellets.get_children():
		child.queue_free()

	for cell in walls.get_used_cells():
		var tile_data := walls.get_cell_tile_data(cell)
		if tile_data == null:
			continue

		var navigation_polygon := tile_data.get_navigation_polygon(NAVIGATION_LAYER_ID)
		if navigation_polygon == null:
			continue

		var pellet_position := walls.to_global(walls.map_to_local(cell))

		var shape := ghost_home_area.get_child(0) as CollisionShape2D
		var local_pos := shape.to_local(pellet_position)
		var half_size = shape.shape.size / 2.0

		if absf(local_pos.x) <= half_size.x and absf(local_pos.y) <= half_size.y:
			continue

		var pellet := PELLET_SCENE.instantiate()
		pellets.add_child(pellet)
		pellet.global_position = pellet_position
		pellet.pellet_eaten.connect(GameManager._on_pellet_eaten)
		GameManager.register_pellet()
