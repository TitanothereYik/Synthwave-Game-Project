extends Node
## SteamManager:GodotSteam 初始化、Workshop 上傳/下載/訂閱同步(SSOT §2.1、§4.7)。
##
## P0 完全不依賴 GodotSteam,恆為 null-safe 空殼並回報離線;
## 完整整合屬 P7,無 Steam 環境時必須優雅降級而非報錯。

signal steam_initialized(success: bool)

var is_steam_available: bool = false


func _ready() -> void:
	is_steam_available = false
	steam_initialized.emit(false)


func initialize() -> bool:
	is_steam_available = false
	return false


func upload_workshop_item(_folder_path: String, _metadata: Dictionary = {}) -> void:
	push_warning("SteamManager: 無 Steam 環境,無法上傳 Workshop 項目(P0 離線空殼)")


func get_subscribed_items() -> Array:
	return []
