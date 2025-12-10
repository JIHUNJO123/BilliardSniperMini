@tool
extends ColorRect

@export var radius: float = 35.0:
	set(value):
		radius = value
		queue_redraw()

func _draw():
	# 원형 구멍 그리기
	draw_circle(Vector2(radius, radius), radius, Color(0.15, 0.1, 0.05))  # 외곽
	draw_circle(Vector2(radius, radius), radius * 0.8, Color(0.1, 0.05, 0))  # 중간
	draw_circle(Vector2(radius, radius), radius * 0.6, Color(0, 0, 0))  # 안쪽 검정

func _ready():
	custom_minimum_size = Vector2(radius * 2, radius * 2)
	size = Vector2(radius * 2, radius * 2)
	color = Color(0, 0, 0, 0)  # 투명 배경
