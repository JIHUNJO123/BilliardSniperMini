extends CharacterBody2D

@export var speed = 100.0
@export var max_health = 30.0
@export var attack_damage = 5.0
@export var attack_range = 40.0
@export var detection_range = 300.0
@export var xp_value = 20

var health: float
var player: Node2D = null

func _ready():
	health = max_health
	add_to_group("enemies")
	
	# 충돌 레이어 설정 (적은 레이어 2)
	collision_layer = 2
	collision_mask = 1  # 플레이어(레이어 1)하고만 충돌

func _physics_process(delta):
	if player == null:
		find_player()
	
	if player != null:
		var distance = global_position.distance_to(player.global_position)
		
		if distance <= detection_range:
			# 플레이어를 향해 이동
			var direction = (player.global_position - global_position).normalized()
			velocity = direction * speed
			move_and_slide()
			
			# 공격 범위 내면 공격
			if distance <= attack_range:
				attack_player()

func find_player():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]

func attack_player():
	if player != null and player.has_method("take_damage"):
		player.take_damage(attack_damage)

func take_damage(damage: float):
	health -= damage
	print("Enemy hit! Health: ", health)
	if health <= 0:
		die()

func die():
	# 플레이어에게 경험치 부여
	if player != null and player.has_method("add_experience"):
		player.add_experience(xp_value)
	queue_free()
