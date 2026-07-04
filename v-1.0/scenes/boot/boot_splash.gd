extends Control
## BootSplash 佔位場景:顯示品牌畫面後自動轉往 MainMenu,亦可按鍵/點擊跳過(FR-0.4)。

@export var auto_advance_delay_sec: float = 1.5

@onready var _timer: Timer = $Timer
@onready var _continue_button: Button = $CenterContainer/VBoxContainer/ContinueButton

var _advanced: bool = false


func _ready() -> void:
	_continue_button.pressed.connect(_on_continue_pressed)
	_continue_button.grab_focus()
	_timer.wait_time = auto_advance_delay_sec
	_timer.one_shot = true
	_timer.timeout.connect(_on_continue_pressed)
	_timer.start()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_on_continue_pressed()


func _on_continue_pressed() -> void:
	if _advanced:
		return
	_advanced = true
	GameManager.goto_scene(GameManager.State.MAIN_MENU)
