extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_interval = 4.0
@export var max_enemies = 5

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
	
	# 구멍 위치 피해서 랜덤 위치에 스폰
	var spawn_pos = get_random_spawn_position()
	enemy.global_position = spawn_pos
	
	add_child(enemy)
	enemy_count += 1

func get_random_spawn_position() -> Vector2:
	# 구멍 위치 목록 (4개 모서리 + 좌우 중앙)
	var pocket_positions = [
		Vector2(40, 40),       # Top-left corner
		Vector2(1040, 40),     # Top-right corner
		Vector2(40, 1880),     # Bottom-left corner
		Vector2(1040, 1880),   # Bottom-right corner
		Vector2(40, 960),      # Left-middle
		Vector2(1040, 960)     # Right-middle
	]
	var pocket_radius = 80.0  # 구멍 근처 피하기 반경
	
	var max_attempts = 20  # 최대 시도 횟수
	for attempt in range(max_attempts):
		# 당구대 내부 랜덤 위치 (여유 공간 포함)
		var spawn_pos = Vector2(
			randf_range(150, 930),
			randf_range(150, 1770)
		)
		
		# 모든 구멍과의 거리 확인
		var valid_position = true
		for pocket_pos in pocket_positions:
			if spawn_pos.distance_to(pocket_pos) < pocket_radius:
				valid_position = false
				break
		
		if valid_position:
			return spawn_pos
	
	# 모든 시도 실패 시 기본 위치 반환
	return Vector2(540, 960)

func update_enemy_count():
	enemy_count = get_tree().get_nodes_in_group("enemies").size()
