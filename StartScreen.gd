extends Control

func _ready():
	print("=== StartScreen loaded ===")
	# 시작 버튼에 포커스
	$StartButton.grab_focus()
	
	# 시스템 언어 감지 및 자동 설정
	var os_locale = OS.get_locale()
	if os_locale.begins_with("ko"):
		Localization.set_language(Localization.Language.KOREAN)
	elif os_locale.begins_with("es"):
		Localization.set_language(Localization.Language.SPANISH)
	elif os_locale.begins_with("de"):
		Localization.set_language(Localization.Language.GERMAN)
	elif os_locale.begins_with("zh"):
		Localization.set_language(Localization.Language.CHINESE)
	elif os_locale.begins_with("ja"):
		Localization.set_language(Localization.Language.JAPANESE)
	elif os_locale.begins_with("fr"):
		Localization.set_language(Localization.Language.FRENCH)
	elif os_locale.begins_with("it"):
		Localization.set_language(Localization.Language.ITALIAN)
	elif os_locale.begins_with("pt"):
		Localization.set_language(Localization.Language.PORTUGUESE)
	elif os_locale.begins_with("ru"):
		Localization.set_language(Localization.Language.RUSSIAN)
	elif os_locale.begins_with("ar"):
		Localization.set_language(Localization.Language.ARABIC)
	elif os_locale.begins_with("hi"):
		Localization.set_language(Localization.Language.HINDI)
	else:
		Localization.set_language(Localization.Language.ENGLISH)
	
	# 언어 변경 신호 연결
	Localization.language_changed.connect(_update_texts)
	
	# 초기 텍스트 설정
	_update_texts()

func _update_texts():
	# 제목
	$TitleLabel.text = Localization.get_text("title")
	
	# 시작 버튼
	$StartButton.text = Localization.get_text("start_button")
	
	# 설명
	var instruction_text = Localization.get_text("how_to_play") + "\n"
	instruction_text += Localization.get_text("instruction_move") + "\n"
	instruction_text += Localization.get_text("instruction_shoot") + "\n"
	instruction_text += Localization.get_text("instruction_goal")
	$InstructionLabel.text = instruction_text

func _on_start_button_pressed():
	print("=== START button pressed, loading Main.tscn ===")
	# 메인 게임 씬으로 전환
	get_tree().change_scene_to_file("res://Main.tscn")
