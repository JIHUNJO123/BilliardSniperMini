extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_interval = 2.0
@export var max_enemies = 10

var spawn_timer = 0.0
var enemy_count = 0

func _ready():
	# Enemy 씬 로드
	if enemy_scene == null:
		enemy_scene = load("res://Enemy.tscn")

func _process(delta):
	spawn_timer += delta
	
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		update_enemy_count()
		
		if enemy_count < max_enemies:
			spawn_enemy()

func spawn_enemy():
	if enemy_scene == null:
		return
	
	var enemy = enemy_scene.instantiate()
	
	# 화면 밖 랜덤 위치에 스폰
	var spawn_pos = get_random_spawn_position()
	enemy.global_position = spawn_pos
	
	add_child(enemy)
	enemy_count += 1

func get_random_spawn_position() -> Vector2:
	var viewport_size = get_viewport_rect().size
	var player = get_tree().get_first_node_in_group("player")
	
	if player == null:
		return Vector2(randf_range(0, viewport_size.x), randf_range(0, viewport_size.y))
	
	# 플레이어 주변 랜덤 위치
	var angle = randf() * TAU
	var distance = randf_range(400, 600)
	return player.global_position + Vector2(cos(angle), sin(angle)) * distance

func update_enemy_count():
	enemy_count = get_tree().get_nodes_in_group("enemies").size()
