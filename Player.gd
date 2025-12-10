extends CharacterBody2D

@export var speed = 200.0
@export var max_health = 100.0
@export var attack_damage = 10.0
@export var attack_range = 50.0
@export var attack_cooldown = 3.0
@export var projectile_count = 1
@export var min_shot_power = 300.0
@export var max_shot_power = 1200.0
@export var charge_speed = 600.0  # 기본 충전 속도
@export var max_movement_per_turn = 225.0  # 턴당 최대 이동 거리

var health: float
var experience = 0
var level = 1
var score = 0  # 포켓에 넣은 공 개수
var can_attack = true
var projectile_scene = preload("res://Projectile.tscn")
var aim_line: Line2D
var power_gauge: Line2D
var is_charging = false
var current_power = 0.0
var movement_remaining = 0.0  # 이번 턴에 남은 이동 거리
var turn_start_position: Vector2  # 턴 시작 위치
var can_move = false  # 이동 가능 여부
var virtual_joystick: Control = null  # 가상 조이스틱 참조

func _ready():
	health = max_health
	add_to_group("player")
	print("=== Player _ready called ===")
	
	# physics_process 활성화
	set_physics_process(true)
	print("Physics process enabled")
	
	# 충돌 레이어 설정 (플레이어는 레이어 1)
	collision_layer = 1
	collision_mask = 3  # 레이어 1(플레이어), 2(적)과 충돌
	
	# 조준선 생성
	aim_line = Line2D.new()
	aim_line.width = 3.0
	aim_line.default_color = Color(1, 1, 1, 0.7)
	add_child(aim_line)
	
	# 파워 게이지 생성
	power_gauge = Line2D.new()
	power_gauge.width = 8.0
	power_gauge.default_color = Color(1, 0.3, 0.3, 0.8)
	add_child(power_gauge)
	
	# 미라클 사인 (예상 궤적) 라인
	if not has_node("MiracleLine"):
		var miracle_line = Line2D.new()
		miracle_line.name = "MiracleLine"
		miracle_line.width = 2.0
		miracle_line.default_color = Color(0.5, 0.5, 1.0, 0.5)
		add_child(miracle_line)
	
	# 이동 거리 게이지 바 생성
	var movement_gauge_bg = ColorRect.new()
	movement_gauge_bg.name = "MovementGaugeBG"
	movement_gauge_bg.size = Vector2(120, 12)
	movement_gauge_bg.position = Vector2(-60, 50)  # 플레이어 아래
	movement_gauge_bg.color = Color(0.2, 0.2, 0.2, 0.8)
	add_child(movement_gauge_bg)
	
	var movement_gauge = ColorRect.new()
	movement_gauge.name = "MovementGauge"
	movement_gauge.size = Vector2(120, 12)
	movement_gauge.position = Vector2(-60, 50)
	movement_gauge.color = Color(0.3, 0.7, 1, 1)
	add_child(movement_gauge)
	
	# 턴 시작
	reset_movement()
	
	# 가상 조이스틱 찾기
	await get_tree().process_frame
	virtual_joystick = get_tree().root.get_node_or_null("Main/UI/VirtualJoystick")

func _physics_process(delta):
	# 디버그: 프레임마다 호출 확인 (처음 10프레임만)
	if Engine.get_frames_drawn() < 10:
		print("_physics_process called: frame=", Engine.get_frames_drawn())
	
	# 이동 입력 처리 (이동 가능할 때만)
	if can_move and movement_remaining > 0:
		var old_position = global_position
		var direction = Vector2.ZERO
		
		# 가상 조이스틱 입력 우선
		if virtual_joystick and virtual_joystick.is_pressed:
			direction = virtual_joystick.get_vector()
		else:
			# 키보드 입력 (PC 테스트용)
			direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		
		if direction != Vector2.ZERO:
			print("Trying to move: can_move=", can_move, " remaining=", movement_remaining)
		
		# 이동 범위 제한 체크
		var potential_velocity = direction * speed
		var potential_position = global_position + potential_velocity * delta
		var distance_from_start = turn_start_position.distance_to(potential_position)
		
		if distance_from_start <= max_movement_per_turn:
			velocity = potential_velocity
			move_and_slide()
			
			# 실제 이동 거리 계산
			var moved = old_position.distance_to(global_position)
			movement_remaining -= moved
			if movement_remaining < 0:
				movement_remaining = 0
		else:
			# 범위 밖으로 나가려고 하면 경계에 붙임
			var to_edge = (potential_position - turn_start_position).normalized() * max_movement_per_turn
			global_position = turn_start_position + to_edge
			movement_remaining = 0
	else:
		velocity = Vector2.ZERO
		var direction = Vector2.ZERO
		if virtual_joystick and virtual_joystick.is_pressed:
			direction = virtual_joystick.get_vector()
		else:
			direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		
		if direction != Vector2.ZERO:
			print("Movement blocked: can_move=", can_move, " remaining=", movement_remaining)
	
	# 당구대 경계 제한 (세로 모드: 1080x1920)
	var margin = 50.0
	global_position.x = clamp(global_position.x, margin, 1080 - margin)
	global_position.y = clamp(global_position.y, margin, 1920 - margin)
	
	# 조준선 및 파워 게이지 업데이트
	update_aim_visuals(delta)
	
	# 이동 게이지 바 업데이트
	update_movement_gauge()
	
	# 마우스 버튼을 누르고 있으면 충전
	if Input.is_action_pressed("attack") and can_attack:
		if not is_charging:
			is_charging = true
			current_power = min_shot_power
		else:
			# 파워가 높아질수록 충전 속도 감소 (신중하게)
			var power_ratio = (current_power - min_shot_power) / (max_shot_power - min_shot_power)
			var dynamic_charge_speed = charge_speed * (1.0 - power_ratio * 0.7)  # 최대 70% 감속
			current_power += dynamic_charge_speed * delta
			if current_power > max_shot_power:
				current_power = max_shot_power
	
	# 마우스 버튼을 떼면 발사
	if Input.is_action_just_released("attack") and is_charging:
		var mouse_pos = get_global_mouse_position()
		
		# 턴 시작 알림 (발사 전에 호출)
		var main = get_parent()
		if main.has_method("start_turn"):
			main.start_turn()
		
		shoot_projectile(mouse_pos)
		is_charging = false
		current_power = 0.0
		
		# 발사 후 이동 잠금
		lock_movement()
		print("Shot fired, movement locked")

func update_aim_visuals(delta):
	var mouse_pos = get_global_mouse_position()
	var direction = (mouse_pos - global_position).normalized()
	var aim_length = 150.0
	
	# 조준선 (당구 큐 느낌)
	aim_line.clear_points()
	var start_offset = 25.0  # 플레이어에서 약간 떨어진 곳에서 시작
	aim_line.add_point(direction * start_offset)
	aim_line.add_point(direction * aim_length)
	
	# 파워 게이지 (조준선 옆에 표시)
	power_gauge.clear_points()
	if is_charging:
		var power_ratio = (current_power - min_shot_power) / (max_shot_power - min_shot_power)
		var gauge_length = power_ratio * 100.0
		var perpendicular = Vector2(-direction.y, direction.x) * 15.0  # 조준선에 수직
		var gauge_start = direction * start_offset + perpendicular
		power_gauge.add_point(gauge_start)
		power_gauge.add_point(gauge_start + direction * gauge_length)
		
		# 파워에 따라 색상 변경
		power_gauge.default_color = Color(1, 1 - power_ratio, 0, 0.8)
	
	# 미라클 사인 (예상 궤적)
	var miracle_line = get_node_or_null("MiracleLine")
	if miracle_line:
		miracle_line.clear_points()
		var main = get_parent()
		var item_manager = main.get_node_or_null("ItemManager")
		if item_manager and item_manager.is_item_active("MIRACLE_SIGN"):
			simulate_trajectory(miracle_line, direction, current_power if is_charging else min_shot_power)

func simulate_trajectory(line: Line2D, direction: Vector2, speed: float):
	# 간단한 물리 시뮬레이션으로 예상 궤적 그리기
	var pos = global_position
	var velocity = direction * speed
	var steps = 50
	var time_step = 0.05
	
	for i in range(steps):
		line.add_point(pos - global_position)  # 로컬 좌표
		velocity *= 0.995  # 감속
		pos += velocity * time_step
		
		# 화면 경계 체크 (간단히)

func shoot_projectile(target_pos: Vector2):
	can_attack = false
	
	# 가장 가까운 적과의 거리 계산
	var enemies = get_tree().get_nodes_in_group("enemies")
	var closest_distance = 10000.0
	for enemy in enemies:
		var dist = global_position.distance_to(enemy.global_position)
		if dist < closest_distance:
			closest_distance = dist
	
	for i in range(projectile_count):
		var projectile = projectile_scene.instantiate()
		get_parent().add_child(projectile)
		projectile.global_position = global_position
		
		# 투사체 방향 설정 (여러 개일 경우 부채꼴로 발사)
		var base_direction = (target_pos - global_position).normalized()
		if projectile_count > 1:
			var angle_offset = (i - (projectile_count - 1) / 2.0) * 0.2
			base_direction = base_direction.rotated(angle_offset)
		
		# 충전된 파워로 속도 설정
		projectile.initial_speed = current_power
		projectile.shot_distance = closest_distance  # 발사 거리 전달
		projectile.set_direction(base_direction)
	
	# 공격 쿨다운
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func reset_movement():
	"""새 턴 시작 시 이동 거리 초기화"""
	movement_remaining = max_movement_per_turn
	turn_start_position = global_position
	can_move = true
	set_physics_process(true)  # 확실하게 활성화
	print("=== Movement reset: can_move=", can_move, " remaining=", movement_remaining, " pos=", global_position, " physics_process=", is_physics_processing(), " ===")

func lock_movement():
	"""이동 잠금 (발사 후)"""
	can_move = false

func update_movement_gauge():
	"""플레이어 위에 이동 거리 게이지 바 표시"""
	var gauge = get_node_or_null("MovementGauge")
	if not gauge:
		return
	
	var movement_ratio = movement_remaining / max_movement_per_turn
	gauge.size.x = 100 * movement_ratio
	
	# 이동 가능 여부에 따라 색상 변경
	if not can_move:
		gauge.color = Color(0.5, 0.5, 0.5, 0.5)  # 회색 (잠김)
	elif movement_ratio > 0.5:
		gauge.color = Color(0.3, 0.7, 1, 1)  # 파란색
	elif movement_ratio > 0.2:
		gauge.color = Color(1, 1, 0.3, 1)  # 노란색
	else:
		gauge.color = Color(1, 0.3, 0.3, 1)  # 빨간색

func add_score(points: int = 1):
	score += points
	print("Score: ", score)

func lose_score(points: int):
	score -= points
	if score < 0:
		score = 0
	print("Score -", points, " Total:", score)
	
	# 공격 쿨다운
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func attack():
	# 레거시 공격 (필요시 사용)
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if global_position.distance_to(enemy.global_position) <= attack_range:
			if enemy.has_method("take_damage"):
				enemy.take_damage(attack_damage)
			break

func take_damage(damage: float):
	health -= damage
	print("Player hit! Health: ", health)
	if health <= 0:
		die()

func die():
	print("Player died!")
	get_tree().reload_current_scene()

func add_experience(amount: int):
	experience += amount
	check_level_up()

func check_level_up():
	var required_xp = level * 100
	if experience >= required_xp:
		level += 1
		experience -= required_xp
		max_health += 10
		health = max_health
		attack_damage += 5
		print("Level Up! Level: ", level)

func heal(amount: float):
	health = min(health + amount, max_health)
