extends Control
## MainMenu 佔位場景:品牌入口與導航樞紐(SSOT §4.1)。
## 選項:開始遊戲(選曲)、譜面工房、設定、離開遊戲。

@onready var _play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var _beatmap_studio_button: Button = $CenterContainer/VBoxContainer/BeatmapStudioButton
@onready var _settings_button: Button = $CenterContainer/VBoxContainer/SettingsButton
@onready var _quit_button: Button = $CenterContainer/VBoxContainer/QuitButton
@onready var _offline_badge: Label = $OfflineBadge


func _ready() -> void:
	_play_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.SONG_SELECT))
	_beatmap_studio_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.BEATMAP_STUDIO))
	_settings_button.pressed.connect(func() -> void: GameManager.goto_scene(GameManager.State.SETTINGS))
	_quit_button.pressed.connect(func() -> void: GameManager.quit_game())
	_play_button.grab_focus()

	_offline_badge.visible = not SteamManager.is_steam_available
