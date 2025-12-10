@tool
extends ColorRect

@export var radius: float = 8.0:
	set(value):
		radius = value
		queue_redraw()

@export var ball_color: Color = Color(1, 1, 0.8):
	set(value):
		ball_color = value
		queue_redraw()

func _draw():
	# 당구공 그리기
	draw_circle(Vector2(radius, radius), radius, ball_color)
	# 하이라이트
	draw_circle(Vector2(radius * 0.7, radius * 0.7), radius * 0.3, Color(1, 1, 1, 0.6))

func _ready():
	custom_minimum_size = Vector2(radius * 2, radius * 2)
	size = Vector2(radius * 2, radius * 2)
	color = Color(0, 0, 0, 0)  # 투명 배경
