extends Node

const LEVEL_CLEAR_MENU_SCENE := preload("res://scenes/level_clear_menu.tscn")
const GAME_CLEAR_MENU_SCENE := preload("res://scenes/game_clear_menu.tscn")
const MAIN_SCENE := preload("res://scenes/main.tscn")

@export var points_per_pellet := 10

var next_level_scene := ""
var points_label: Label
var total_points := 0
var pellets_total := 0
var pellets_left := 0
var level_clear_menu: CanvasLayer
var game_clear_menu: CanvasLayer


func start_level(level_points_label: Label, level_next_scene := "") -> void:
	points_label = level_points_label
	next_level_scene = level_next_scene
	reset_level_values()
	update_points_label()
	
func add_points(_points: int):
	total_points += _points

func register_pellet() -> void:
	pellets_total += 1
	pellets_left += 1


func reset_level_values() -> void:
	pellets_total = 0
	pellets_left = 0
	level_clear_menu = null
	
func reset_game_values() -> void:
	reset_level_values()
	total_points = 0
	

func _on_pellet_eaten(_pellet: Pellet) -> void:
	total_points += points_per_pellet
	pellets_left -= 1
	update_points_label()

	if pellets_left <= 0:
		level_clear()

func game_over():
	show_game_clear_menu()
	get_tree().paused = true

func level_clear() -> void:
	get_tree().paused = true
	if not next_level_scene.is_empty():
		show_level_clear_menu()
	else:
		game_over()
	
func show_level_clear_menu() -> void:
	if level_clear_menu != null:
		return

	level_clear_menu = LEVEL_CLEAR_MENU_SCENE.instantiate()
	get_tree().current_scene.add_child(level_clear_menu)
	level_clear_menu.next_level_requested.connect(_on_next_level_requested)

func show_game_clear_menu() -> void:
	if game_clear_menu != null:
		return

	game_clear_menu = GAME_CLEAR_MENU_SCENE.instantiate()
	get_tree().current_scene.add_child(game_clear_menu)
	game_clear_menu.restart_game_requested.connect(_on_restart_game_requested)

func _on_restart_game_requested() -> void:
	reset_game_values()
	get_tree().current_scene = MAIN_SCENE.instantiate()
	get_tree().reload_current_scene()
	get_tree().paused = false
	
func _on_next_level_requested() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(next_level_scene)

func update_points_label() -> void:
	if points_label:
		points_label.text = str(total_points)
