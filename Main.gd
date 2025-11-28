extends Node2D

@onready var player = $Player
@onready var enemy_spawner = $EnemySpawner
@onready var ui = $UI

func _ready():
	pass

func _process(delta):
	# UI 업데이트
	if ui != null and player != null:
		update_ui()

func update_ui():
	if ui.has_node("HealthLabel"):
		ui.get_node("HealthLabel").text = "Health: %.0f / %.0f" % [player.health, player.max_health]
	if ui.has_node("LevelLabel"):
		ui.get_node("LevelLabel").text = "Level: %d" % player.level
	if ui.has_node("XPLabel"):
		ui.get_node("XPLabel").text = "XP: %d / %d" % [player.experience, player.level * 100]
