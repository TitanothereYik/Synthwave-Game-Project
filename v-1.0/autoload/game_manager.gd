extends Node
## GameManager:全域狀態機、目前選中歌曲/難度、場景切換與轉場(SSOT §2.1、§2.2)。
##
## 統一以 goto_scene() 作為場景切換唯一入口;轉換合法性依 §2.2 流程圖之
## LEGAL_TRANSITIONS 表格檢查,非法轉換僅記錄錯誤、不執行任何切換(FR-0.3)。

signal state_changed(previous_state: State, new_state: State)
signal illegal_transition_attempted(from_state: State, to_state: State)

enum State {
	BOOT,
	MAIN_MENU,
	SONG_SELECT,
	GAMEPLAY,
	RESULTS,
	SETTINGS,
	BEATMAP_STUDIO,
	CHART_EDITOR,
}

const SCENE_PATHS: Dictionary = {
	State.BOOT: "res://scenes/boot/BootSplash.tscn",
	State.MAIN_MENU: "res://scenes/main_menu/MainMenu.tscn",
	State.SONG_SELECT: "res://scenes/song_select/SongSelect.tscn",
	State.GAMEPLAY: "res://scenes/gameplay/Gameplay.tscn",
	State.RESULTS: "res://scenes/results/Results.tscn",
	State.SETTINGS: "res://scenes/settings/Settings.tscn",
	State.BEATMAP_STUDIO: "res://scenes/beatmap_studio/BeatmapStudio.tscn",
	State.CHART_EDITOR: "res://scenes/chart_editor/ChartEditor.tscn",
}

## 依 SSOT §2.2 場景流程圖定義之合法轉換(鍵:目前狀態,值:可轉往的狀態陣列)。
const LEGAL_TRANSITIONS: Dictionary = {
	State.BOOT: [State.MAIN_MENU],
	State.MAIN_MENU: [State.SONG_SELECT, State.SETTINGS, State.BEATMAP_STUDIO],
	State.SONG_SELECT: [State.GAMEPLAY, State.MAIN_MENU],
	State.GAMEPLAY: [State.RESULTS],
	State.RESULTS: [State.SONG_SELECT],
	State.SETTINGS: [State.MAIN_MENU],
	State.BEATMAP_STUDIO: [State.CHART_EDITOR, State.MAIN_MENU],
	State.CHART_EDITOR: [State.BEATMAP_STUDIO],
}

var current_state: State = State.BOOT

## 佔位:選中歌曲/難度資料。正式 schema 與讀寫由 P1 資料層與 SongLibrary 定義。
var current_song_id: String = ""
var current_difficulty_name: String = ""

const _TRANSITION_SCENE: PackedScene = preload("res://scenes/common/SceneTransition.tscn")

var _transition: SceneTransition
var _is_transitioning: bool = false


func _ready() -> void:
	_transition = _TRANSITION_SCENE.instantiate()
	add_child(_transition)


## 統一場景切換入口。非法轉換僅記錄錯誤並回傳 false,不執行任何切換。
func goto_scene(target_state: State) -> bool:
	if _is_transitioning:
		push_warning("GameManager: 轉場進行中,忽略 goto_scene(%s)" % State.keys()[target_state])
		return false

	var allowed: Array = LEGAL_TRANSITIONS.get(current_state, [])
	if not allowed.has(target_state):
		push_error("GameManager: 非法場景轉換 %s -> %s" % [State.keys()[current_state], State.keys()[target_state]])
		illegal_transition_attempted.emit(current_state, target_state)
		return false

	var scene_path: String = SCENE_PATHS.get(target_state, "")
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		push_error("GameManager: 找不到場景資源 %s" % scene_path)
		return false

	_is_transitioning = true
	await _transition.fade_out(Constants.SCENE_TRANSITION_DURATION_SEC)

	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("GameManager: 切換場景失敗 (%s), error=%d" % [scene_path, err])
		_is_transitioning = false
		await _transition.fade_in(Constants.SCENE_TRANSITION_DURATION_SEC)
		return false

	await get_tree().process_frame
	var previous_state: State = current_state
	current_state = target_state
	state_changed.emit(previous_state, current_state)

	await _transition.fade_in(Constants.SCENE_TRANSITION_DURATION_SEC)
	_is_transitioning = false
	return true


func quit_game() -> void:
	get_tree().quit()
