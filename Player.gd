extends CharacterBody2D

@export var speed = 200.0
@export var max_health = 100.0
@export var attack_damage = 10.0
@export var attack_range = 50.0
@export var attack_cooldown = 0.5
@export var projectile_count = 1
@export var min_shot_power = 200.0
@export var max_shot_power = 800.0
@export var charge_speed = 500.0

var health: float
var experience = 0
var level = 1
var can_attack = true
var projectile_scene = preload("res://Projectile.tscn")
var aim_line: Line2D
var power_gauge: Line2D
var is_charging = false
var current_power = 0.0

func _ready():
	health = max_health
	add_to_group("player")
	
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

func _physics_process(delta):
	# 이동 입력 처리
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	
	# 조준선 및 파워 게이지 업데이트
	update_aim_visuals(delta)
	
	# 마우스 버튼을 누르고 있으면 충전
	if Input.is_action_pressed("attack") and can_attack:
		if not is_charging:
			is_charging = true
			current_power = min_shot_power
		else:
			# 파워 충전
			current_power += charge_speed * delta
			if current_power > max_shot_power:
				current_power = max_shot_power
	
	# 마우스 버튼을 떼면 발사
	if Input.is_action_just_released("attack") and is_charging:
		var mouse_pos = get_global_mouse_position()
		shoot_projectile(mouse_pos)
		is_charging = false
		current_power = 0.0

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

func shoot_projectile(target_pos: Vector2):
	can_attack = false
	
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
		projectile.set_direction(base_direction)
		projectile.damage = attack_damage
	
	# 공격 쿨다운
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true
	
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
