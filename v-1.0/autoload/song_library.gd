extends Node
## SongLibrary:掃描本地曲庫與 Workshop 訂閱內容、建立歌曲/譜面索引、快取封面
## (SSOT §2.1、§3.1、§3.2)。
##
## P0 僅提供空索引與安全預設值;掃描與 schema 驗證實作屬 P1,Workshop 併入屬 P7。

signal library_scanned(song_count: int)

## 佔位索引:未來每筆為符合 §3.2 song.json schema 的 Dictionary。
var songs: Array[Dictionary] = []


func scan_library() -> void:
	songs = []
	library_scanned.emit(songs.size())


func get_song_list() -> Array[Dictionary]:
	return songs


func get_song_by_id(_song_id: String) -> Dictionary:
	return {}
