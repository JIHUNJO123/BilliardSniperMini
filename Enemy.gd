extends RigidBody2D

@export var speed = 100.0
@export var detection_range = 300.0
@export var xp_value = 20

var player: Node2D = null
var hit_by_projectile: Node2D = null  # 어떤 투사체에 맞았는지
var shot_distance = 0.0  # 쏜 순간 플레이어와 적과의 거리
var travel_distance = 0.0  # 충돌 후 구멍까지 이동한 거리
var collision_position: Vector2  # 투사체와 충돌한 위치
var last_position: Vector2  # 적의 마지막 위치

func _ready():
	add_to_group("enemies")
	
	# 물리 설정
	gravity_scale = 0.0
	linear_damp = 0.3  # 마찰 감소 (0.5 -> 0.3)
	mass = 1.0  # 투사체와 동일한 질량
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = 0.98  # 탄성 증가 (0.95 -> 0.98)
	physics_material_override.friction = 0.05  # 마찰 감소 (0.1 -> 0.05)
	
	# 충돌 레이어 설정 (적은 레이어 2)
	collision_layer = 2
	collision_mask = 14  # 플레이어(1) + 적(2) + 벽(4) + 투사체(8) = 1+2+4+8 = 15
	
	# RigidBody2D 충돌 감지 활성화
	contact_monitor = true
	max_contacts_reported = 10
	
	# 충돌 감지
	body_entered.connect(_on_body_entered)
	
	# 초기 위치 저장
	last_position = global_position
	
	print("Enemy spawned at: ", global_position, " collision_layer: ", collision_layer)

func _on_body_entered(body):
	# 벽 충돌 처리 제거
	pass

func _physics_process(delta):
	# 투사체와 충돌 후 이동 거리 계산
	if hit_by_projectile != null:
		var distance_moved = global_position.distance_to(last_position)
		travel_distance += distance_moved
	last_position = global_position

func find_player():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
