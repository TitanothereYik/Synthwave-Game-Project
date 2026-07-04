extends Node
## AudioManager:音樂播放、Conductor 精確時間查詢、音效與預覽播放(SSOT §2.1、§2.3)。
##
## P0 僅提供 null-safe API 空殼與安全預設值;完整播放邏輯與 Conductor
## 精度(漂移 < 2ms/分鐘)驗證屬 P1 範圍(§2.3)。

signal music_finished

var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer


func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.finished.connect(func() -> void: music_finished.emit())
	add_child(_music_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SfxPlayer"
	add_child(_sfx_player)


## Conductor 核心 API(§2.3)。P0 尚未播放音樂時恆回傳 0.0(安全預設值)。
## 正式公式(P1 實作):
##   music_player.get_playback_position() + AudioServer.get_time_since_last_mix()
##   - AudioServer.get_output_latency() + SettingsManager.audio_offset_sec
func get_song_time_sec() -> float:
	if _music_player == null or not _music_player.playing:
		return 0.0
	return _music_player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()


func play_music(_stream: AudioStream = null) -> void:
	pass # P1 實作:串流指定音樂並於場景切換時交叉淡出


func stop_music() -> void:
	if _music_player != null:
		_music_player.stop()


func play_sfx(_stream: AudioStream = null) -> void:
	pass # P1 實作:hitsound / UI 音效


func play_preview(_stream: AudioStream = null, _start_sec: float = 0.0) -> void:
	pass # P3 實作:SongSelect 停留 0.4 秒後預覽播放
