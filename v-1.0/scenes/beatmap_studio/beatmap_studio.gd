extends Control
## BeatmapStudio 佔位場景(SSOT §4.5)。一鍵製譜分析管線實際邏輯屬 P5 範圍。

@onready var _auto_map_button: Button = $CenterContainer/VBoxContainer/AutoMapButton
@onready var _back_button: Button = $CenterContainer/VBoxContainer/BackButton


func _ready() -> void:
	_auto_map_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.CHART_EDITOR))
	_back_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.MAIN_MENU))
	_auto_map_button.grab_focus()
