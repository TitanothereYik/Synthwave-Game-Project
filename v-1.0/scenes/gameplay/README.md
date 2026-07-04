# Gameplay

灰盒佔位場景(SSOT §4.3)。6K 下落判定、分數/combo/準確率、暫停選單等實際邏輯屬 P2 範圍,
本階段僅提供最小可導航介面(前往 Results)。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 低干擾版 Synthwave 網格背景(P2 起需與軌道/note 分層) |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除;P2 將替換為 6 軌道 + HUD |
| `CenterContainer/VBoxContainer/FinishButton` | 灰盒除錯按鈕 | P2 起移除,改由實際判定邏輯觸發 Results |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`。
- Note / receptor / judgement 特效等視覺元件(P2 起)必須封裝為獨立子場景,與判定邏輯零耦合。
