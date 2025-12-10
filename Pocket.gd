extends Area2D

signal ball_pocketed(ball, shot_distance, travel_distance)
signal projectile_pocketed()

var processing_bodies = []  # 이미 처리 중인 body 추적

func _ready():
	add_to_group("pockets")
	body_entered.connect(_on_body_entered)
	# 포켓이 모든 RigidBody와 충돌 감지하도록
	collision_mask = 10  # 적(2) + 투사체(8) = 2 + 8 = 10
	collision_layer = 0  # 포켓은 다른 것과 물리적으로 충돌하지 않음
	monitoring = true
	monitorable = true
	print("Pocket initialized at position: ", global_position)

func _process(delta):
	# 구멍 근처 적 흡입
	var bodies = get_overlapping_bodies()
	for body in bodies:
		if processing_bodies.has(body):  # 이미 처리 중이면 스킵
			continue
			
		if body.is_in_group("enemies") or body.is_in_group("projectiles"):
			var direction = (global_position - body.global_position).normalized()
			var distance = global_position.distance_to(body.global_position)
			
			# 너무 가까우면 즉시 처리
			if distance < 20:
				_on_body_entered(body)
				continue
			
			if distance < 56:  # 포켓 크기 60에 맞춰 조정
				var pull_strength = (56 - distance) / 56.0 * 500.0
				if body is RigidBody2D:
					body.apply_central_impulse(direction * pull_strength * delta * 60)

func _on_body_entered(body):
	# 이미 처리 중이면 무시
	if processing_bodies.has(body):
		return
	
	print("Pocket detected body: ", body.name, " Groups: ", body.get_groups())
	
	# 구멍 중심까지 거리 확인
	var distance = global_position.distance_to(body.global_position)
	print("Distance from center: ", distance)
	
	processing_bodies.append(body)  # 처리 중 표시
	
	if body.is_in_group("enemies"):
		# 샷 거리와 이동 거리 가져오기
		var shot_dist = body.shot_distance if "shot_distance" in body else 0
		var travel_dist = body.travel_distance if "travel_distance" in body else 0
		
		print("Enemy pocketed - shot_distance: ", shot_dist, " travel_distance: ", travel_dist)
		ball_pocketed.emit(body, shot_dist, travel_dist)
		
		# 포켓에 빨려들어가는 효과 (비동기로 처리)
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(body, "scale", Vector2.ZERO, 0.3)
		tween.tween_property(body, "modulate:a", 0.0, 0.3)
		tween.finished.connect(func(): 
			if is_instance_valid(body):
				body.queue_free()
			processing_bodies.erase(body)
		)
	
	elif body.is_in_group("projectiles"):
		print("Projectile pocketed")
		# 투사체가 구멍에 들어가면 턴 종료
		if body.has_method("end_turn_and_remove"):
			body.end_turn_and_remove()
		else:
			# 메서드가 없으면 직접 처리
			var main = get_tree().current_scene
			if main and main.has_method("end_turn"):
				main.end_turn()
			body.queue_free()
		processing_bodies.erase(body)
	else:
		print("Unknown body type in pocket!")
		processing_bodies.erase(body)
