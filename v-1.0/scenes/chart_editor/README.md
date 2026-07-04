# ChartEditor

灰盒佔位場景(SSOT §4.6)。時間軸編輯器全功能屬 P6 範圍,本階段僅提供最小可導航介面
(返回譜面工房)。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 編輯器主題背景 |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除;P6 將替換為時間軸/軌道格線/工具列 |
| `CenterContainer/VBoxContainer/BackButton` | 灰盒按鈕 | 沿用全域按鈕樣式 |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`。
- P6 起之波形縮覽圖、格線層次等視覺元件須封裝為獨立子場景,與編輯邏輯(Undo/Redo 等)零耦合。
