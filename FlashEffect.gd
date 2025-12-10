extends CanvasLayer

@onready var flash_rect: ColorRect

func _ready():
	# 플래시 효과용 ColorRect 생성
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 1, 1, 0)  # 투명한 흰색
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_rect)

func flash_white(duration: float = 0.3, intensity: float = 0.6):
	if flash_rect:
		var tween = create_tween()
		tween.tween_property(flash_rect, "color:a", intensity, duration * 0.3)
		tween.tween_property(flash_rect, "color:a", 0.0, duration * 0.7)

func flash_color(color: Color, duration: float = 0.3, intensity: float = 0.6):
	if flash_rect:
		flash_rect.color = Color(color.r, color.g, color.b, 0)
		var tween = create_tween()
		tween.tween_property(flash_rect, "color:a", intensity, duration * 0.3)
		tween.tween_property(flash_rect, "color:a", 0.0, duration * 0.7)

func flash_score(points: int):
	# 점수에 따라 다른 색상
	if points >= 20:
		flash_color(Color(1, 0.8, 0), 0.4, 0.5)  # 금색
	elif points >= 10:
		flash_color(Color(0.5, 1, 0.5), 0.3, 0.4)  # 녹색
	else:
		flash_color(Color(1, 1, 1), 0.2, 0.3)  # 흰색

func flash_stage_clear():
	flash_color(Color(0.3, 0.8, 1), 0.6, 0.7)  # 파란색
