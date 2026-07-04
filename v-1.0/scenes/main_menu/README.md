# MainMenu

灰盒佔位場景(SSOT §4.1)。品牌入口與導航樞紐:開始遊戲(選曲)、譜面工房、設定、離開遊戲。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 程式化 Synthwave 網格 + 日落漸層 Shader(§5.2) |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除 |
| `CenterContainer/VBoxContainer/*Button` | 灰盒按鈕(全域 theme.tres) | 霓虹光暈焦點樣式、進出場動畫 |
| `VersionLabel` | 純文字版本號 | 移至角落並套用正式字體 |
| `OfflineBadge` | 純文字「離線模式」徽章 | 正式徽章圖示 + 樣式 |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`,禁止腳本內寫死顏色/字體/尺寸。
- `main_menu.gd` 僅處理導航邏輯與離線徽章顯示,與視覺零耦合。
