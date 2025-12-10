extends Node

# 싱글톤 - 게임 전체에서 사용할 번역 시스템

enum Language {
	KOREAN,
	ENGLISH,
	SPANISH,
	GERMAN,
	CHINESE,
	JAPANESE,
	FRENCH,
	ITALIAN,
	PORTUGUESE,
	RUSSIAN,
	ARABIC,
	HINDI
}

var current_language = Language.ENGLISH

# 번역 데이터
var translations = {
	# 시작 화면
	"title": {
		Language.KOREAN: "빌리어드 싱글 미니",
		Language.ENGLISH: "BILLIARD SINGLE MINI",
		Language.SPANISH: "BILLAR SINGLE MINI",
		Language.GERMAN: "BILLARD SINGLE MINI",
		Language.CHINESE: "单人迷你台球",
		Language.JAPANESE: "ビリヤード シングル ミニ",
		Language.FRENCH: "BILLARD SINGLE MINI",
		Language.ITALIAN: "BILIARDO SINGLE MINI",
		Language.PORTUGUESE: "BILHAR SINGLE MINI",
		Language.RUSSIAN: "БИЛЬЯРД СИНГЛ МИНИ",
		Language.ARABIC: "بلياردو سينجل ميني",
		Language.HINDI: "बिलियर्ड सिंगल मिनी"
	},
	"start_button": {
		Language.KOREAN: "게임 시작",
		Language.ENGLISH: "START GAME",
		Language.SPANISH: "COMENZAR JUEGO",
		Language.GERMAN: "SPIEL STARTEN",
		Language.CHINESE: "开始游戏",
		Language.JAPANESE: "ゲーム開始",
		Language.FRENCH: "COMMENCER",
		Language.ITALIAN: "INIZIA GIOCO",
		Language.PORTUGUESE: "COMEÇAR JOGO",
		Language.RUSSIAN: "НАЧАТЬ ИГРУ",
		Language.ARABIC: "ابدأ اللعبة",
		Language.HINDI: "खेल शुरू करें"
	},
	"how_to_play": {
		Language.KOREAN: "게임 방법:",
		Language.ENGLISH: "HOW TO PLAY:",
		Language.SPANISH: "CÓMO JUGAR:",
		Language.GERMAN: "SPIELANLEITUNG:",
		Language.CHINESE: "游戏方法：",
		Language.JAPANESE: "遊び方：",
		Language.FRENCH: "COMMENT JOUER:",
		Language.ITALIAN: "COME GIOCARE:",
		Language.PORTUGUESE: "COMO JOGAR:",
		Language.RUSSIAN: "КАК ИГРАТЬ:",
		Language.ARABIC: "كيف تلعب:",
		Language.HINDI: "कैसे खेलें:"
	},
	"instruction_move": {
		Language.KOREAN: "- 터치: 이동 (턴당 제한된 거리)",
		Language.ENGLISH: "- Touch: Move (Limited distance per turn)",
		Language.SPANISH: "- Toque: Mover (Distancia limitada por turno)",
		Language.GERMAN: "- Tippen: Bewegen (Begrenzte Distanz pro Zug)",
		Language.CHINESE: "- 触摸：移动（每回合限制距离）",
		Language.JAPANESE: "- タッチ：移動（ターンごとに制限距離）",
		Language.FRENCH: "- Toucher: Déplacer (Distance limitée par tour)",
		Language.ITALIAN: "- Tocca: Muovi (Distanza limitata per turno)",
		Language.PORTUGUESE: "- Toque: Mover (Distância limitada por turno)",
		Language.RUSSIAN: "- Касание: Движение (Ограниченное расстояние за ход)",
		Language.ARABIC: "- اللمس: تحرك (مسافة محدودة لكل دور)",
		Language.HINDI: "- टच करें: चलें (प्रति टर्न सीमित दूरी)"
	},
	"instruction_shoot": {
		Language.KOREAN: "- 길게 누르기: 조준 및 파워 충전",
		Language.ENGLISH: "- Hold: Aim and charge power",
		Language.SPANISH: "- Mantener: Apuntar y cargar potencia",
		Language.GERMAN: "- Halten: Zielen und Kraft aufladen",
		Language.CHINESE: "- 长按：瞄准和充能",
		Language.JAPANESE: "- 長押し：狙いとパワーチャージ",
		Language.FRENCH: "- Maintenir: Viser et charger la puissance",
		Language.ITALIAN: "- Tieni premuto: Mira e carica potenza",
		Language.PORTUGUESE: "- Segurar: Mirar e carregar potência",
		Language.RUSSIAN: "- Удерживать: Прицеливание и зарядка",
		Language.ARABIC: "- اضغط مطولاً: صوب واشحن القوة",
		Language.HINDI: "- दबाए रखें: निशाना लगाएं और पावर चार्ज करें"
	},
	"instruction_goal": {
		Language.KOREAN: "- 목표: 30 스테이지 클리어!",
		Language.ENGLISH: "- Goal: Clear 30 stages!",
		Language.SPANISH: "- Objetivo: ¡Completa 30 niveles!",
		Language.GERMAN: "- Ziel: 30 Stufen abschließen!",
		Language.CHINESE: "- 目标：通关30个关卡！",
		Language.JAPANESE: "- 目標：30ステージクリア！",
		Language.FRENCH: "- Objectif: Terminer 30 niveaux!",
		Language.ITALIAN: "- Obiettivo: Completa 30 livelli!",
		Language.PORTUGUESE: "- Objetivo: Complete 30 fases!",
		Language.RUSSIAN: "- Цель: Пройти 30 уровней!",
		Language.ARABIC: "- الهدف: أكمل 30 مرحلة!",
		Language.HINDI: "- लक्ष्य: 30 स्टेज पूरे करें!"
	},
	
	# 게임 내 UI
	"ui_score": {
		Language.KOREAN: "점수",
		Language.ENGLISH: "Score",
		Language.SPANISH: "Puntuación",
		Language.GERMAN: "Punktzahl",
		Language.CHINESE: "分数",
		Language.JAPANESE: "スコア",
		Language.FRENCH: "Score",
		Language.ITALIAN: "Punteggio",
		Language.PORTUGUESE: "Pontuação",
		Language.RUSSIAN: "Очки",
		Language.ARABIC: "النقاط",
		Language.HINDI: "स्कोर"
	},
	"ui_stage": {
		Language.KOREAN: "스테이지",
		Language.ENGLISH: "Stage",
		Language.SPANISH: "Nivel",
		Language.GERMAN: "Stufe",
		Language.CHINESE: "关卡",
		Language.JAPANESE: "ステージ",
		Language.FRENCH: "Niveau",
		Language.ITALIAN: "Livello",
		Language.PORTUGUESE: "Fase",
		Language.RUSSIAN: "Уровень",
		Language.ARABIC: "المرحلة",
		Language.HINDI: "स्टेज"
	},
	"ui_turns": {
		Language.KOREAN: "턴",
		Language.ENGLISH: "Turns",
		Language.SPANISH: "Turnos",
		Language.GERMAN: "Züge",
		Language.CHINESE: "回合",
		Language.JAPANESE: "ターン",
		Language.FRENCH: "Tours",
		Language.ITALIAN: "Turni",
		Language.PORTUGUESE: "Turnos",
		Language.RUSSIAN: "Ходы",
		Language.ARABIC: "الأدوار",
		Language.HINDI: "टर्न"
	},
	"ui_movement": {
		Language.KOREAN: "이동",
		Language.ENGLISH: "Movement",
		Language.SPANISH: "Movimiento",
		Language.GERMAN: "Bewegung",
		Language.CHINESE: "移动",
		Language.JAPANESE: "移動",
		Language.FRENCH: "Mouvement",
		Language.ITALIAN: "Movimento",
		Language.PORTUGUESE: "Movimento",
		Language.RUSSIAN: "Движение",
		Language.ARABIC: "الحركة",
		Language.HINDI: "गति"
	},
	"ui_locked": {
		Language.KOREAN: "잠김",
		Language.ENGLISH: "LOCKED",
		Language.SPANISH: "BLOQUEADO",
		Language.GERMAN: "GESPERRT",
		Language.CHINESE: "锁定",
		Language.JAPANESE: "ロック",
		Language.FRENCH: "VERROUILLÉ",
		Language.ITALIAN: "BLOCCATO",
		Language.PORTUGUESE: "BLOQUEADO",
		Language.RUSSIAN: "ЗАБЛОКИРОВАНО",
		Language.ARABIC: "مقفل",
		Language.HINDI: "लॉक"
	},
	"score_log": {
		Language.KOREAN: "[점수 기록]",
		Language.ENGLISH: "[Score Log]",
		Language.SPANISH: "[Registro de Puntuación]",
		Language.GERMAN: "[Punkteprotokoll]",
		Language.CHINESE: "[分数记录]",
		Language.JAPANESE: "[スコアログ]",
		Language.FRENCH: "[Journal des Scores]",
		Language.ITALIAN: "[Registro Punteggi]",
		Language.PORTUGUESE: "[Registro de Pontuação]",
		Language.RUSSIAN: "[Журнал Очков]",
		Language.ARABIC: "[سجل النقاط]",
		Language.HINDI: "[स्कोर लॉग]"
	},
	
	# 게임 종료
	"game_over": {
		Language.KOREAN: "게임 오버",
		Language.ENGLISH: "GAME OVER",
		Language.SPANISH: "JUEGO TERMINADO",
		Language.GERMAN: "SPIEL VORBEI",
		Language.CHINESE: "游戏结束",
		Language.JAPANESE: "ゲームオーバー",
		Language.FRENCH: "JEU TERMINÉ",
		Language.ITALIAN: "GAME OVER",
		Language.PORTUGUESE: "FIM DE JOGO",
		Language.RUSSIAN: "ИГРА ОКОНЧЕНА",
		Language.ARABIC: "انتهت اللعبة",
		Language.HINDI: "खेल खत्म"
	},
	"you_win": {
		Language.KOREAN: "승리!",
		Language.ENGLISH: "YOU WIN!",
		Language.SPANISH: "¡GANASTE!",
		Language.GERMAN: "GEWONNEN!",
		Language.CHINESE: "你赢了！",
		Language.JAPANESE: "勝利！",
		Language.FRENCH: "VICTOIRE!",
		Language.ITALIAN: "HAI VINTO!",
		Language.PORTUGUESE: "VOCÊ VENCEU!",
		Language.RUSSIAN: "ПОБЕДА!",
		Language.ARABIC: "لقد فزت!",
		Language.HINDI: "आप जीते!"
	},
	
	# 언어 설정
	"language": {
		Language.KOREAN: "언어",
		Language.ENGLISH: "Language",
		Language.SPANISH: "Idioma",
		Language.GERMAN: "Sprache",
		Language.CHINESE: "语言",
		Language.JAPANESE: "言語"
	},
	"korean": {
		Language.KOREAN: "한국어",
		Language.ENGLISH: "Korean",
		Language.SPANISH: "Coreano",
		Language.GERMAN: "Koreanisch",
		Language.CHINESE: "韩语",
		Language.JAPANESE: "韓国語"
	},
	"english": {
		Language.KOREAN: "영어",
		Language.ENGLISH: "English",
		Language.SPANISH: "Inglés",
		Language.GERMAN: "Englisch",
		Language.CHINESE: "英语",
		Language.JAPANESE: "英語"
	}
}

func get_text(key: String) -> String:
	if translations.has(key):
		return translations[key][current_language]
	return key

func set_language(lang: Language):
	current_language = lang
	# 언어 변경 신호 발생
	language_changed.emit()

signal language_changed
