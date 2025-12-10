extends Node2D

@export var item_scene: PackedScene
@export var spawn_interval = 15.0  # 15초마다 아이템 스폰
@export var max_items = 3

var spawn_timer = 0.0
var item_types = ["MIRACLE_SIGN", "POWER_BOOST", "MULTI_SHOT", "MAGNET", "GOLDEN_BALL"]

func _ready():
	if item_scene == null:
		item_scene = load("res://Item.tscn")

func _process(delta):
	spawn_timer += delta
	
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		var current_items = get_tree().get_nodes_in_group("items")
		if current_items.size() < max_items:
			spawn_random_item()

func spawn_random_item():
	if item_scene == null:
		return
	
	var item = item_scene.instantiate()
	
	# 랜덤 위치 (구멍 피하기)
	var pocket_positions = [
		Vector2(40, 40), Vector2(800, 40), Vector2(1560, 40),
		Vector2(40, 860), Vector2(800, 860), Vector2(1560, 860)
	]
	
	var valid_position = false
	var spawn_pos = Vector2.ZERO
	for attempt in range(20):
		spawn_pos = Vector2(
			randf_range(100, 1500),
			randf_range(100, 800)
		)
		valid_position = true
		for pocket_pos in pocket_positions:
			if spawn_pos.distance_to(pocket_pos) < 80:
				valid_position = false
				break
		if valid_position:
			break
	
	item.global_position = spawn_pos
	
	# 랜덤 아이템 타입
	item.item_type = item_types[randi() % item_types.size()]
	item.duration = 20.0  # 지속시간 2배 증가
	
	add_child(item)
