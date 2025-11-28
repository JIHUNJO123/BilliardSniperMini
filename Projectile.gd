extends RigidBody2D

@export var damage = 15.0
@export var lifetime = 10.0
@export var initial_speed = 400.0
@export var bounciness = 1.0  # 완벽한 탄성 충돌

func _ready():
	# 물리 설정
	gravity_scale = 0.0  # 중력 무시
	linear_damp = 0.0  # 감속 없음
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = bounciness
	physics_material_override.friction = 0.0
	
	# 플레이어와의 충돌 무시
	collision_mask = 2  # 레이어 2만 감지 (적)
	collision_layer = 4  # 레이어 4로 설정
	
	# 타이머로 총알 제거
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func set_direction(dir: Vector2):
	linear_velocity = dir * initial_speed

func _on_body_entered(body):
	if body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		# 적에 맞아도 계속 튀도록 제거하지 않음
