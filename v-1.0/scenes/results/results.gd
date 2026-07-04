extends Control
## Results 佔位場景(SSOT §4.3)。分數/評級/新紀錄等實際邏輯屬 P2 範圍。

@onready var _back_button: Button = $CenterContainer/VBoxContainer/BackButton


func _ready() -> void:
	_back_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.SONG_SELECT))
	_back_button.grab_focus()
