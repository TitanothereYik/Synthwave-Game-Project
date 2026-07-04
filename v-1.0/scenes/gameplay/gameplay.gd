extends Control
## Gameplay 佔位場景(SSOT §4.3)。6K 下落判定、分數/combo 等實際邏輯屬 P2 範圍。

@onready var _finish_button: Button = $CenterContainer/VBoxContainer/FinishButton


func _ready() -> void:
	_finish_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.RESULTS))
	_finish_button.grab_focus()
