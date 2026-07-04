# PRD — Phase 0:專案骨架

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1(所有 § 引用指向 SSOT) |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(Cursor + Godot MCP,遵循 §1.3) |
| 依賴 | 無(首個 Phase);阻擋:P1 及其後全部 |
| 決策引用 | D4(見 `README.md` 決策紀錄) |

## 1. 目標

建立可執行、零報錯的 Godot 4.4+ 專案骨架:六大 Autoload 空殼、狀態機式場景切換框架、全域 Theme 與色彩常數、Git 版控,作為後續所有 Phase 的基座。

## 2. 範圍

### In Scope
- Godot 4.4+(穩定版)專案(§1.2),置於 `v-1.0/`,目錄結構依 §6
- 六大 Autoload 空殼(§2.1):`GameManager`、`AudioManager`、`SettingsManager`、`SongLibrary`、`InputHandler`、`SteamManager`
- 場景狀態機與切換框架(§2.2),含全部佔位(placeholder)場景
- 全域 `theme.tres` + `scripts/core/constants.gd`(§5.1 色彩常數;§10.3 全案魔術數字集中點)
- Git:`.gitignore` 排除 `.godot/`(§1.2)
- 「可替換視覺節點清單」機制:每場景附 README 模板(§7 灰盒約束 4)

### Out of Scope
- 各場景實際功能(P1–P7)
- Steam / GodotSteam 任何依賴(P7;本階段 `SteamManager` 為 null-safe 空殼,恆回報離線)
- 音訊播放、設定讀寫完整實作(P1)
- 精緻視覺、正式 Shader 特效(Phase 9 人工階段)

## 3. 功能需求

| # | 需求 | SSOT 依據 |
|---|---|---|
| FR-0.1 | 建立 §6 之 `res://` 目錄骨架(autoload/、scenes/(boot/main_menu/song_select/gameplay/results/settings/beatmap_studio/chart_editor/common)、scripts/(core/automapper/steam)、shaders/、assets/、addons/);主場景設為 `BootSplash.tscn` | §6 |
| FR-0.2 | 六 Autoload 註冊;每檔含職責註解、§2.1 已載明職責之 API stub(回傳安全預設值)與 signal 定義;超出 §2.1 的新 API 由後續各 Phase PRD 記錄 | §2.1 |
| FR-0.3 | `GameManager` 狀態機:狀態 enum(BOOT、MAIN_MENU、SONG_SELECT、GAMEPLAY、RESULTS、SETTINGS、BEATMAP_STUDIO、CHART_EDITOR)與 `goto_scene()` 統一切換;轉換合法性依 §2.2 流程圖,非法轉換記錄錯誤 | §2.2 |
| FR-0.4 | 佔位場景:各含場景名 Label 與可導航按鈕(鍵盤+滑鼠);轉場淡入淡出以 Tween 實作(0.15–0.3s、`TRANS_CUBIC`/`EASE_OUT`) | §2.2、§5.2 |
| FR-0.5 | `constants.gd` 定義 §5.1 七色常數;`theme.tres` 引用之;全案禁止散落色碼 | §5.1、§7 約束1 |
| FR-0.6 | 命名:場景 PascalCase(`MainMenu.tscn`)、腳本/資料夾 snake_case(`main_menu.gd`) | §1.3 |
| FR-0.7 | InputMap:本階段僅使用內建 `ui_*` 導航 action;6 鍵遊玩 action 由後續 Phase 經 SettingsManager 動態管理,不在此硬編碼 | §1.3、§4.3 |

## 4. 資料契約

本階段不讀寫任何使用者資料檔;§3 全部 schema 由 P1 實作。`constants.gd` 自本階段起為全案魔術數字唯一來源(§10.3)。

## 5. UI 建置約束(Greybox,§7 四條,複述)

1. 所有 UI 一律 Godot Control 節點 + 全域 `theme.tres` 驅動外觀,禁止在腳本或場景寫死顏色、字體、尺寸(集中於 Theme 與 `constants.gd`)。
2. 視覺元素封裝為獨立子場景,與遊戲邏輯零耦合,人工階段可整顆替換而不動 .gd 邏輯。
3. 佈局一律使用 Container 系統(VBox/HBox/Margin/Anchor)。
4. 每個場景需在 README 標註「可替換視覺節點清單」。

本 PRD 不含任何要求 AI 產出精緻美術之條目(§10.1a)。

## 6. 驗收標準(Acceptance Criteria)

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-0.1 | 專案經 Godot MCP 執行:啟動 → BootSplash → MainMenu,console 零 error / warning | MCP run 日誌 |
| AC-0.2 | §2.2 全部合法轉換路徑可走通且零報錯:MainMenu→SongSelect→Gameplay→Results→SongSelect;MainMenu→Settings→返回;MainMenu→BeatmapStudio→ChartEditor→返回;Quit | 逐路徑操作 + 日誌 |
| AC-0.3 | 全域搜尋 `#[0-9a-fA-F]{6}`:除 `constants.gd`、`theme.tres` 外零命中 | grep 稽核 |
| AC-0.4 | `.godot/` 未入 Git;`git status` 乾淨 | git 指令 |
| AC-0.5 | 六 Autoload 於執行期可引用且無 null 錯;無 Steam 環境下 `SteamManager` 不噴錯 | 執行期檢查 |

## 7. 測試計畫

- Godot MCP run/debug 擷取日誌,確認零 script error 與 warning(§1.3)。
- 手動遍歷狀態機全部轉換路徑(AC-0.2 清單)。
- 色碼稽核 grep 腳本(保留供後續每 Phase 與 P8/§8.1 重複使用)。
- 無 Steam 環境啟動測試(SteamManager 降級)。

## 8. 風險與對策(§9)

| 風險 | 對策 |
|---|---|
| 骨架期寫死視覺參數,Phase 9 需返工 | AC-0.3 色碼稽核自動化,之後每 Phase 重跑 |
| Autoload 空殼 API 與後續實作不合 | 空殼僅定義 §2.1 已載明職責;新 API 於各 Phase PRD 記錄 |

## 9. Definition of Done(§10.4)

1. 功能完成;2. Godot MCP 執行零 error/warning;3. AC-0.1–0.5 逐條通過;4. 更新專案 README 模組說明 + 各場景「可替換視覺節點清單」(佔位)。

## 10. 交付物

可執行 Godot 專案(結構依 §6)、`autoload/*.gd` ×6、佔位場景、`theme.tres`、`constants.gd`、`.gitignore`、各場景 README 模板。
