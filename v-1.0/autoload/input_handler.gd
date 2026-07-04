extends Node
## InputHandler:統一處理 6 鍵輸入,發出帶時間戳的按鍵訊號(SSOT §2.1、§2.3、§4.3)。
##
## P0(FR-0.7)僅使用內建 ui_* 導航 action,不硬編碼 6 鍵遊玩 action;
## 該 action 由 P4 之 SettingsManager 於執行期動態註冊至 InputMap,
## 屆時本檔將監聽並發出 lane_pressed / lane_released。

## P4 起於實際輸入邏輯中 emit;P0 僅先定義訊號介面供其他模組串接。
@warning_ignore("unused_signal")
signal lane_pressed(lane: int, timestamp_sec: float)
@warning_ignore("unused_signal")
signal lane_released(lane: int, timestamp_sec: float)

const LANE_COUNT: int = 6


func _ready() -> void:
	pass # P4 實作:依 SettingsManager.lane_keys 動態註冊 InputMap action


func is_lane_action_pressed(_lane: int) -> bool:
	return false
