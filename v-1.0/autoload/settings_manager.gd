extends Node
## SettingsManager:讀寫 user://settings.cfg — 鍵位、延遲偏移、音量、下落速度、
## 顯示設定(SSOT §2.1、§3.4)。
##
## P0 僅提供安全預設值與 no-op 讀寫 API;完整持久化實作屬 P1。

const SETTINGS_FILE_PATH: String = "user://settings.cfg"

# [input]
var lane_keys: Array[String] = ["S", "D", "F", "J", "K", "L"]
# [calibration]
var audio_offset_sec: float = 0.0
var input_offset_sec: float = 0.0
# [gameplay]
var scroll_speed: float = 8.0
# [audio]
var music_volume_db: float = 0.0
var sfx_volume_db: float = 0.0
var hitsound_enabled: bool = true
# [video]
var fullscreen: bool = true
var vsync: bool = true
var show_fps: bool = false


func load_settings() -> void:
	pass # P1 實作:自 SETTINGS_FILE_PATH 讀取並覆寫上列屬性


func save_settings() -> void:
	pass # P1 實作:將上列屬性寫回 SETTINGS_FILE_PATH


func reset_to_defaults() -> void:
	lane_keys = ["S", "D", "F", "J", "K", "L"]
	audio_offset_sec = 0.0
	input_offset_sec = 0.0
	scroll_speed = 8.0
	music_volume_db = 0.0
	sfx_volume_db = 0.0
	hitsound_enabled = true
	fullscreen = true
	vsync = true
	show_fps = false
