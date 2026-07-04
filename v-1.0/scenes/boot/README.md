# BootSplash

灰盒(Greybox)佔位場景。目前僅顯示品牌文字與略過按鈕,`Timer` 逾時或按鍵/點擊後呼叫
`GameManager.goto_scene(GameManager.State.MAIN_MENU)`。

## 可替換視覺節點清單(Phase 9 交接)

| 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|
| `Background`(ColorRect) | 純色深紫黑背景 | 正式 Logo / 品牌動畫背景 |
| `CenterContainer/VBoxContainer/TitleLabel` | 純文字標題 | 正式 Logo 圖像或標題字體特效 |
| `CenterContainer/VBoxContainer/SceneNameLabel` | 場景名稱除錯標籤 | 完成美術後可移除 |
| `CenterContainer/VBoxContainer/ContinueButton` | 灰盒按鈕(全域 theme.tres) | 沿用全域按鈕樣式或客製化品牌按鈕 |

## 約束

- 僅使用 Godot Control 節點與全域 `theme.tres`,禁止腳本內寫死顏色/字體/尺寸。
- `boot_splash.gd` 僅處理導航邏輯,不含任何視覺細節,可整顆替換子場景而不動邏輯。
