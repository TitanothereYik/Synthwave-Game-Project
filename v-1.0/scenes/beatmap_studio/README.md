# BeatmapStudio

灰盒佔位場景(SSOT §4.5)。一鍵製譜(AutoMapper)分析管線與匯入流程屬 P5 範圍,本階段僅
提供最小可導航介面(前往 ChartEditor / 返回主選單)。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 譜面工房主題背景 |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除;P5 將替換為檔案選擇/進度條介面 |
| `CenterContainer/VBoxContainer/AutoMapButton` / `BackButton` | 灰盒按鈕 | 沿用全域按鈕樣式 |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`。
- P5 起之分析進度顯示須與背景執行緒分析邏輯零耦合。
