extends Control
## Settings 佔位場景(SSOT §4.4)。鍵位/校正/其餘分頁實際邏輯屬 P4 範圍。

@onready var _back_button: Button = $CenterContainer/VBoxContainer/BackButton


func _ready() -> void:
	_back_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.MAIN_MENU))
	_back_button.grab_focus()
