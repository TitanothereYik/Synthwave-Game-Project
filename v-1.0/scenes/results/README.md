# Results

灰盒佔位場景(SSOT §4.3)。分數/準確率/評級/新紀錄等實際邏輯屬 P2 範圍,本階段僅提供
最小可導航介面(返回選曲)。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 結算畫面背景特效 |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除;P2 將替換為評級/分數揭示動畫 |
| `CenterContainer/VBoxContainer/BackButton` | 灰盒按鈕 | 沿用全域按鈕樣式 |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`。
- 評級揭示動畫、分數滾動等視覺效果(P2/P9)須與分數計算邏輯零耦合。
