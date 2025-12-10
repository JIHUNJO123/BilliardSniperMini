extends Area2D

@export var item_type = "MIRACLE_SIGN"  # MIRACLE_SIGN, POWER_BOOST, MULTI_SHOT, MAGNET, GOLDEN_BALL
@export var duration = 10.0  # 지속 시간 (0이면 1회용)

func _ready():
	add_to_group("items")
	body_entered.connect(_on_body_entered)
	
	# 시각적 표시
	var visual = ColorRect.new()
	visual.custom_minimum_size = Vector2(30, 30)
	visual.position = Vector2(-15, -15)
	
	# 아이템 타입별 색상
	match item_type:
		"MIRACLE_SIGN":
			visual.color = Color(0.5, 0.5, 1.0, 0.8)  # 파랑
		"POWER_BOOST":
			visual.color = Color(1.0, 0.3, 0.3, 0.8)  # 빨강
		"MULTI_SHOT":
			visual.color = Color(1.0, 1.0, 0.3, 0.8)  # 노랑
		"MAGNET":
			visual.color = Color(1.0, 0.5, 1.0, 0.8)  # 보라
		"GOLDEN_BALL":
			visual.color = Color(1.0, 0.8, 0.0, 0.8)  # 금색
	
	add_child(visual)
	
	# 충돌 모양
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 15
	collision.shape = shape
	add_child(collision)

func _on_body_entered(body):
	if body.is_in_group("player"):
		activate(body)
		queue_free()

func activate(player):
	var main = get_tree().current_scene
	if main.has_node("ItemManager"):
		var item_manager = main.get_node("ItemManager")
		
		match item_type:
			"MIRACLE_SIGN":
				item_manager.activate_item("MIRACLE_SIGN", duration)
			"POWER_BOOST":
				item_manager.activate_item("POWER_BOOST", duration)
			"MULTI_SHOT":
				item_manager.activate_item("MULTI_SHOT", duration, {"count": 3})
			"MAGNET":
				item_manager.activate_item("MAGNET", duration)
			"GOLDEN_BALL":
				item_manager.activate_item("GOLDEN_BALL", 0)  # 1회용
