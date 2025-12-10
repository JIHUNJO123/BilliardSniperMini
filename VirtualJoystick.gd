extends Control

# 가상 조이스틱 컨트롤

var is_pressed = false
var touch_index = -1
var joystick_vector = Vector2.ZERO
var base_position = Vector2.ZERO

@onready var base = $Base
@onready var stick = $Base/Stick

# 조이스틱 설정
var max_distance = 80.0  # 스틱이 움직일 수 있는 최대 거리

func _ready():
	base_position = base.global_position

func _input(event):
	# 터치/마우스 시작
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed:
			# 조이스틱 영역 내 터치인지 확인
			var touch_pos = event.position
			
			if is_in_joystick_area(touch_pos):
				is_pressed = true
				if event is InputEventScreenTouch:
					touch_index = event.index
				update_joystick(touch_pos)
		else:
			# 터치 종료
			if event is InputEventScreenTouch:
				if event.index == touch_index:
					reset_joystick()
			else:
				reset_joystick()
	
	# 터치/마우스 드래그
	elif event is InputEventScreenDrag or event is InputEventMouseMotion:
		if is_pressed:
			if event is InputEventScreenDrag:
				if event.index != touch_index:
					return
			
			var touch_pos = event.position
			update_joystick(touch_pos)

func is_in_joystick_area(pos: Vector2) -> bool:
	# 조이스틱 베이스 영역 내인지 확인
	var distance = pos.distance_to(base_position)
	return distance < max_distance + 50  # 여유 공간 포함

func update_joystick(pos: Vector2):
	# 베이스 중심으로부터의 벡터 계산
	var offset = pos - base_position
	var distance = offset.length()
	
	# 최대 거리 제한
	if distance > max_distance:
		offset = offset.normalized() * max_distance
	
	# 스틱 위치 업데이트
	stick.position = offset
	
	# 정규화된 벡터 (-1 ~ 1)
	joystick_vector = offset / max_distance

func reset_joystick():
	is_pressed = false
	touch_index = -1
	stick.position = Vector2.ZERO
	joystick_vector = Vector2.ZERO

func get_vector() -> Vector2:
	return joystick_vector
