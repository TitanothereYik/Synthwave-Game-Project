# Settings

灰盒佔位場景(SSOT §4.4)。鍵位重綁、延遲校正 Wizard、其餘分頁等實際邏輯屬 P4 範圍,
本階段僅提供最小可導航介面(返回主選單)。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 設定頁背景樣式 |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除;P4 將替換為分頁式設定介面 |
| `CenterContainer/VBoxContainer/BackButton` | 灰盒按鈕 | 沿用全域按鈕樣式 |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`。
- P4 起之校正散點視覺化、鍵位示意圖須封裝為獨立子場景,與讀寫邏輯零耦合。
