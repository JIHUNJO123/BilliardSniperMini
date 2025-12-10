extends Node2D

@onready var player = $Player
@onready var enemy_spawner = $EnemySpawner
@onready var ui = $UI
@onready var stage_manager = $StageManager
@onready var flash_effect = $FlashEffect

var score_history = []  # 점수 기록 배열
var max_history_lines = 3  # 최대 표시 줄 수
var combo_count = 0  # 한 턴에 넣은 적 수
var turn_active = false  # 현재 턴 진행 중

func _ready():
	print("=== Main _ready start ===")
	# 포켓 홀 시그널 연결
	var pockets = get_tree().get_nodes_in_group("pockets")
	print("Pockets found: ", pockets.size())
	for pocket in pockets:
		if pocket.has_signal("ball_pocketed"):
			pocket.ball_pocketed.connect(_on_ball_pocketed)
		if pocket.has_signal("projectile_pocketed"):
			pocket.projectile_pocketed.connect(_on_projectile_pocketed)
	
	# 스테이지 매니저 시그널 연결
	stage_manager.stage_completed.connect(_on_stage_completed)
	stage_manager.stage_failed.connect(_on_stage_failed)
	stage_manager.all_stages_completed.connect(_on_all_stages_completed)
	
	# 스테이지 1 시작
	stage_manager.start_stage(1)
	spawn_stage_enemies()
	
	# 첫 턴 시작 - 플레이어 이동 가능하게
	if player and player.has_method("reset_movement"):
		player.reset_movement()
	
	print("=== Main _ready complete. UI nodes: ScoreLabel exists=", ui.has_node("ScoreLabel"), " LevelLabel exists=", ui.has_node("LevelLabel"), " ===")

func _process(delta):
	# UI 업데이트
	if ui != null and player != null:
		update_ui()

func update_ui():
	# 플레이어 아래 게이지만 사용하므로 UI 바는 제거됨
	
	if ui.has_node("ScoreLabel"):
		ui.get_node("ScoreLabel").text = "%s: %d / %d" % [Localization.get_text("ui_score"), stage_manager.current_score, stage_manager.get_target_score()]
	if ui.has_node("LevelLabel"):
		ui.get_node("LevelLabel").text = "%s: %d | %s: %d / %d" % [Localization.get_text("ui_stage"), stage_manager.current_stage, Localization.get_text("ui_turns"), stage_manager.current_turns, stage_manager.get_current_config().max_turns]
	if ui.has_node("ScoreInfoLabel"):
		# 로그 형식으로 표시
		var display_text = "[Score Log]\n"
		for i in range(score_history.size()):
			display_text += score_history[i]
			if i < score_history.size() - 1:
				display_text += "\n"
		ui.get_node("ScoreInfoLabel").text = display_text

func _on_ball_pocketed(ball, shot_distance, travel_distance):
	combo_count += 1  # 콤보 증가
	
	if player.has_method("add_score"):
		var score_info = ""
		var total = 10  # 모든 적 고정 10점
		
		score_info = "+10"
		
		player.add_score(total)
		stage_manager.add_score(total)
		
		# 플래시 효과
		if flash_effect:
			flash_effect.flash_score(total)
		
		# 기록 추가 (맨 앞에)
		score_history.insert(0, score_info)
		if score_history.size() > max_history_lines:
			score_history.resize(max_history_lines)
	
	# 모든 적 제거 확인
	await get_tree().create_timer(0.5).timeout
	stage_manager.check_all_enemies_cleared()

func _on_projectile_pocketed():
	# 투사체 구멍 진입 시 아무 처리 안함 (감점 제거)
	pass

func start_turn():
	turn_active = true
	combo_count = 0

func end_turn():
	if turn_active:
		turn_active = false
		stage_manager.add_turn()
		# 다음 턴을 위해 이동 리셋
		if player and player.has_method("reset_movement"):
			player.reset_movement()

func spawn_stage_enemies():
	var enemy_count = stage_manager.get_enemy_count()
	enemy_spawner.max_enemies = enemy_count
	# 기존 적 제거
	var existing_enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in existing_enemies:
		enemy.queue_free()

func _on_stage_completed():
	print("Stage ", stage_manager.current_stage, " completed!")
	# 플래시 효과
	if flash_effect:
		flash_effect.flash_stage_clear()
	# 다음 스테이지로
	await get_tree().create_timer(1.0).timeout
	stage_manager.next_stage()
	spawn_stage_enemies()

func _on_stage_failed():
	print("Stage failed! Game Over")
	# 게임 오버 UI 표시
	if ui.has_node("GameOverLabel"):
		var label = ui.get_node("GameOverLabel")
		label.text = Localization.get_text("game_over")
		label.visible = true
	
	# 3초 후 스타트 화면으로
	await get_tree().create_timer(3.0).timeout
	get_tree().change_scene_to_file("res://StartScreen.tscn")

func _on_all_stages_completed():
	print("All stages completed! You win!")
	# 승리 UI 표시
	if ui.has_node("GameOverLabel"):
		var label = ui.get_node("GameOverLabel")
		label.text = Localization.get_text("you_win")
		label.add_theme_color_override("font_color", Color(0.2, 1, 0.2, 1))  # 녹색
		label.visible = true
	
	# 5초 후 스타트 화면으로
	await get_tree().create_timer(5.0).timeout
	get_tree().change_scene_to_file("res://StartScreen.tscn")
