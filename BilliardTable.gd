extends StaticBody2D

# 당구대 벽 - 완벽한 반사를 위한 물리 설정

func _ready():
	# 물리 머티리얼 설정
	var phys_mat = PhysicsMaterial.new()
	phys_mat.bounce = 1.0  # 완벽한 반사
	phys_mat.friction = 0.0  # 마찰 없음
	physics_material_override = phys_mat
	
	# 충돌 레이어 설정 (벽은 레이어 3)
	collision_layer = 4  # 레이어 3 = 2^2 = 4
	collision_mask = 0  # 벽은 아무것도 감지하지 않음
