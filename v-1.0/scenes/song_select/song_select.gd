extends Control
## SongSelect 佔位場景(SSOT §4.2)。實際清單/詳情/預覽功能屬 P3 範圍。

@onready var _play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var _back_button: Button = $CenterContainer/VBoxContainer/BackButton


func _ready() -> void:
	_play_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.GAMEPLAY))
	_back_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.MAIN_MENU))
	_play_button.grab_focus()
