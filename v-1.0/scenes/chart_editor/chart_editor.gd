extends Control
## ChartEditor 佔位場景(SSOT §4.6)。時間軸編輯器實際邏輯屬 P6 範圍。

@onready var _back_button: Button = $CenterContainer/VBoxContainer/BackButton


func _ready() -> void:
	_back_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.BEATMAP_STUDIO))
	_back_button.grab_focus()
