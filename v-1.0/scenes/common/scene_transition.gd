extends CanvasLayer
class_name SceneTransition
## 全域場景轉場遮罩(SSOT §5.2):Tween 淡入淡出,0.15–0.3s、TRANS_CUBIC/EASE_OUT。
## 由 GameManager 於 _ready() 實例化為子節點,常駐於場景樹頂層,不隨場景切換而釋放。

@onready var _rect: ColorRect = $ColorRect


func _ready() -> void:
	_rect.color = Constants.COLOR_BG_DARK
	_rect.modulate.a = 0.0
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


## 淡出至全黑(遮蔽舊場景),完成後才可切換場景資源。
## duration 預設值由呼叫端(GameManager)代入 Constants.SCENE_TRANSITION_DURATION_SEC,
## 本檔不直接以其他類別常數作為預設參數,避免全域類別掃描順序造成解析問題。
func fade_out(duration: float = 0.2) -> void:
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween: Tween = create_tween()
	tween.tween_property(_rect, "modulate:a", 1.0, duration) \
		.set_trans(Constants.SCENE_TRANSITION_TRANS) \
		.set_ease(Constants.SCENE_TRANSITION_EASE)
	await tween.finished


## 淡入顯示新場景。
func fade_in(duration: float = 0.2) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_rect, "modulate:a", 0.0, duration) \
		.set_trans(Constants.SCENE_TRANSITION_TRANS) \
		.set_ease(Constants.SCENE_TRANSITION_EASE)
	await tween.finished
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
