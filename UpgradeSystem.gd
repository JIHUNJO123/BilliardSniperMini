extends Node2D

enum UpgradeType {
	HEALTH,
	DAMAGE,
	SPEED,
	FIRE_RATE,
	PROJECTILE_COUNT
}

var upgrade_pool = [
	{"type": UpgradeType.HEALTH, "name": "체력 증가", "description": "+20 최대 체력"},
	{"type": UpgradeType.DAMAGE, "name": "공격력 증가", "description": "+5 공격력"},
	{"type": UpgradeType.SPEED, "name": "이동 속도", "description": "+30 이동 속도"},
	{"type": UpgradeType.FIRE_RATE, "name": "공격 속도", "description": "공격 쿨다운 감소"},
	{"type": UpgradeType.PROJECTILE_COUNT, "name": "투사체 증가", "description": "동시 발사 수 +1"}
]

func get_random_upgrades(count: int = 3) -> Array:
	var shuffled = upgrade_pool.duplicate()
	shuffled.shuffle()
	return shuffled.slice(0, min(count, shuffled.size()))

func apply_upgrade(player: Node2D, upgrade_type: UpgradeType):
	match upgrade_type:
		UpgradeType.HEALTH:
			player.max_health += 20
			player.health = player.max_health
			print("체력 증가!")
		UpgradeType.DAMAGE:
			player.attack_damage += 5
			print("공격력 증가!")
		UpgradeType.SPEED:
			player.speed += 30
			print("이동 속도 증가!")
		UpgradeType.FIRE_RATE:
			if player.has("attack_cooldown"):
				player.attack_cooldown = max(0.1, player.attack_cooldown - 0.1)
			print("공격 속도 증가!")
		UpgradeType.PROJECTILE_COUNT:
			if player.has("projectile_count"):
				player.projectile_count += 1
			print("투사체 개수 증가!")
