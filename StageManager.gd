extends Node

signal stage_completed
signal stage_failed
signal all_stages_completed

var current_stage = 1
var current_turns = 0
var current_score = 0

# 스테이지별 설정
var stage_configs = {
	1: {"target_score": 30, "max_turns": 5, "enemy_count": 3},
	2: {"target_score": 50, "max_turns": 6, "enemy_count": 5},
	3: {"target_score": 70, "max_turns": 7, "enemy_count": 7},
	4: {"target_score": 90, "max_turns": 8, "enemy_count": 9},
	5: {"target_score": 110, "max_turns": 9, "enemy_count": 11},
	6: {"target_score": 130, "max_turns": 10, "enemy_count": 13},
	7: {"target_score": 150, "max_turns": 11, "enemy_count": 15},
	8: {"target_score": 170, "max_turns": 12, "enemy_count": 17},
	9: {"target_score": 190, "max_turns": 13, "enemy_count": 19},
	10: {"target_score": 210, "max_turns": 14, "enemy_count": 21},
	11: {"target_score": 240, "max_turns": 15, "enemy_count": 24},
	12: {"target_score": 270, "max_turns": 16, "enemy_count": 27},
	13: {"target_score": 300, "max_turns": 17, "enemy_count": 30},
	14: {"target_score": 330, "max_turns": 18, "enemy_count": 33},
	15: {"target_score": 360, "max_turns": 19, "enemy_count": 36},
	16: {"target_score": 400, "max_turns": 20, "enemy_count": 40},
	17: {"target_score": 440, "max_turns": 21, "enemy_count": 44},
	18: {"target_score": 480, "max_turns": 22, "enemy_count": 48},
	19: {"target_score": 520, "max_turns": 23, "enemy_count": 52},
	20: {"target_score": 560, "max_turns": 24, "enemy_count": 56},
	21: {"target_score": 610, "max_turns": 25, "enemy_count": 61},
	22: {"target_score": 660, "max_turns": 26, "enemy_count": 66},
	23: {"target_score": 710, "max_turns": 27, "enemy_count": 71},
	24: {"target_score": 760, "max_turns": 28, "enemy_count": 76},
	25: {"target_score": 810, "max_turns": 29, "enemy_count": 81},
	26: {"target_score": 870, "max_turns": 30, "enemy_count": 87},
	27: {"target_score": 930, "max_turns": 31, "enemy_count": 93},
	28: {"target_score": 990, "max_turns": 32, "enemy_count": 99},
	29: {"target_score": 1050, "max_turns": 33, "enemy_count": 105},
	30: {"target_score": 1110, "max_turns": 34, "enemy_count": 111}
}

func _ready():
	reset_stage()

func reset_stage():
	current_turns = 0
	current_score = 0

func start_stage(stage_num: int):
	current_stage = stage_num
	reset_stage()
	print("Stage ", stage_num, " started!")

func get_current_config():
	return stage_configs.get(current_stage, stage_configs[1])

func add_turn():
	current_turns += 1
	check_turn_limit()

func add_score(points: int):
	current_score += points
	check_score_goal()

func check_score_goal():
	var config = get_current_config()
	if current_score >= config.target_score:
		stage_completed.emit()

func check_turn_limit():
	var config = get_current_config()
	if current_turns >= config.max_turns:
		if current_score < config.target_score:
			print("Stage Failed: Turns exceeded. Score: ", current_score, " / ", config.target_score)
			stage_failed.emit()

func check_all_enemies_cleared():
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.size() == 0:
		stage_completed.emit()

func next_stage():
	if current_stage >= stage_configs.size():
		all_stages_completed.emit()
	else:
		start_stage(current_stage + 1)

func get_remaining_turns() -> int:
	var config = get_current_config()
	return config.max_turns - current_turns

func get_target_score() -> int:
	var config = get_current_config()
	return config.target_score

func get_enemy_count() -> int:
	var config = get_current_config()
	return config.enemy_count
