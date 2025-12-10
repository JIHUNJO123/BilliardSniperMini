extends RigidBody2D

@export var damage = 15.0
@export var lifetime = 5.0
@export var initial_speed = 600.0
@export var bounciness = 1.0  # 완벽한 탄성 충돌

var wall_bounces = 0  # 벽 튕김 횟수 (사용 안함)
var total_distance = 0.0  # 총 이동 거리 (사용 안함)
var last_position: Vector2  # 마지막 위치
var shot_distance = 0.0  # 발사 시점 플레이어-적 거리

func _ready():
	# 물리 설정
	gravity_scale = 0.0  # 중력 무시
	linear_damp = 0.3  # 마찰 감소 (0.5 -> 0.3)
	mass = 1.0
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = 0.98  # 탄성 증가 (0.95 -> 0.98)
	physics_material_override.friction = 0.05  # 마찰 감소 (0.1 -> 0.05)
	
	# 충돌 설정: 벽(레이어 3), 적(레이어 2)과 충돌
	collision_mask = 6  # 레이어 2(적) + 레이어 3(벽) = 2 + 4 = 6
	collision_layer = 8  # 레이어 4 (2^3 = 8)
	
	# RigidBody2D 충돌 감지 활성화
	contact_monitor = true
	max_contacts_reported = 10
	
	# 그룹 추가 (포켓이 투사체를 감지하도록)
	add_to_group("projectiles")
	
	# 충돌 감지 (중복 연결 방지)
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# 초기 위치 저장
	last_position = global_position
	
	# 타이머로 총알 제거
	await get_tree().create_timer(lifetime).timeout
	end_turn_and_remove()

func _physics_process(delta):
	# 이동 거리 계산
	var distance_moved = global_position.distance_to(last_position)
	total_distance += distance_moved
	last_position = global_position

func set_direction(dir: Vector2):
	linear_velocity = dir * initial_speed

func _on_body_entered(body):
	# 적과 충돌 시 정보 전달
	if body.is_in_group("enemies"):
		body.hit_by_projectile = self
		body.shot_distance = shot_distance
		body.collision_position = body.global_position
		print("Projectile -> Enemy: shot_distance=", shot_distance)
	# 벽 충돌 카운트 제거

func end_turn_and_remove():
	print("=== Projectile end_turn_and_remove called ===")
	# Main에 턴 종료 알림
	var main = get_tree().current_scene
	if main and main.has_method("end_turn"):
		print("Calling main.end_turn()")
		main.end_turn()
	else:
		print("ERROR: Main scene not found or no end_turn method")
	queue_free()
