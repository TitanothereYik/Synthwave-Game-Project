# SongSelect

灰盒佔位場景(SSOT §4.2)。實際清單/詳情/預覽/排序/搜尋功能屬 P3 範圍,本階段僅提供
最小可導航介面(前往 Gameplay / 返回主選單)。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 低干擾版 Synthwave 背景 |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除;P3 將替換為完整清單/詳情版面 |
| `CenterContainer/VBoxContainer/PlayButton` / `BackButton` | 灰盒按鈕 | 封面卡片、清單項目樣式(P3 起) |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`。
- 佈局需於 P3 改為 Container 系統之左右分割(清單 + 詳情),與遊戲邏輯零耦合。
