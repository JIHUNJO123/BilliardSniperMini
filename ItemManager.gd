extends Node

signal item_activated(item_type: String)
signal item_deactivated(item_type: String)

var active_items = {}  # {item_type: {duration: float, ...}}

# 아이템 타입
enum ItemType {
	MIRACLE_SIGN,    # 예상 궤적 표시
	POWER_BOOST,     # 파워 증가
	MULTI_SHOT,      # 멀티샷
	MAGNET,          # 자석
	GOLDEN_BALL      # 골든 볼
}

func _process(delta):
	# 아이템 지속 시간 감소
	for item_type in active_items.keys():
		if active_items[item_type].has("duration"):
			active_items[item_type].duration -= delta
			if active_items[item_type].duration <= 0:
				deactivate_item(item_type)

func activate_item(item_type: String, duration: float = 0, data = {}):
	active_items[item_type] = {
		"duration": duration,
		"data": data
	}
	item_activated.emit(item_type)
	print("Item activated: ", item_type)

func deactivate_item(item_type: String):
	if active_items.has(item_type):
		active_items.erase(item_type)
		item_deactivated.emit(item_type)
		print("Item deactivated: ", item_type)

func is_item_active(item_type: String) -> bool:
	return active_items.has(item_type)

func get_item_data(item_type: String):
	if active_items.has(item_type):
		return active_items[item_type].data
	return null

func clear_all_items():
	for item_type in active_items.keys():
		deactivate_item(item_type)
