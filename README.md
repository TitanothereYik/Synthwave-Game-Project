# NEON CASCADE(暫定)

6 鍵(6K)垂直下落式音樂節奏遊戲(VSRG)。Synthwave / Retrowave 視覺主題,內建一鍵全自動
製譜(AutoMapper)、可視化譜面編輯器、Steam Workshop 譜面分享生態。

- **SSOT(單一事實來源)**:[`docs/synthwave_rhythm_game_plan.md`](docs/synthwave_rhythm_game_plan.md) v1.1
- **PRD 套件與決策紀錄**:[`docs/PRD/README.md`](docs/PRD/README.md)
- **Godot 專案根目錄**:[`v-1.0/`](v-1.0/)(`res://` 對應此目錄)
- **引擎版本**:Godot 4.6+(穩定版)

## 開發進度

依 [`docs/PRD/README.md`](docs/PRD/README.md) 之 Phase 順序執行,目前狀態:

| Phase | 內容 | 狀態 |
|---|---|---|
| P0 | 專案骨架:六大 Autoload 空殼、場景狀態機、全域 Theme/色彩常數 | ✅ 完成 |
| P1–P10 | 詳見 `docs/PRD/README.md` | 待執行 |

## 專案結構

```
docs/                  # SSOT 計劃書 + 各 Phase PRD + 決策紀錄
v-1.0/                 # Godot 專案(res:// 根目錄)
├── project.godot
├── autoload/          # 六大全域單例(見下表)
├── scenes/            # boot/main_menu/song_select/gameplay/results/
│                       # settings/beatmap_studio/chart_editor/common
├── scripts/
│   ├── core/          # constants.gd 等跨模組共用邏輯
│   ├── automapper/    # AutoMapper 分析管線(P5)
│   └── steam/         # Steam Workshop 整合(P7)
├── shaders/           # Synthwave 視覺特效(Phase 9 人工階段為主)
├── assets/            # theme.tres、字體、音效、貼圖
└── addons/            # GodotSteam 等第三方外掛(P7)
tools/                 # 開發輔助腳本(如色碼稽核 color_audit.ps1)
```

## Autoload(全域單例)模組說明

| 單例 | 檔案 | 職責 | 現況(P0) |
|---|---|---|---|
| `GameManager` | `autoload/game_manager.gd` | 全域狀態機、場景切換與轉場 | 已完整實作狀態機與 `goto_scene()` |
| `AudioManager` | `autoload/audio_manager.gd` | 音樂播放、Conductor 時間查詢、SFX、預覽 | 空殼,`get_song_time_sec()` 安全預設值 0.0,完整實作於 P1 |
| `SettingsManager` | `autoload/settings_manager.gd` | 讀寫 `user://settings.cfg` | 空殼,屬性含安全預設值,讀寫實作於 P1 |
| `SongLibrary` | `autoload/song_library.gd` | 掃描本地曲庫與 Workshop 訂閱 | 空殼,回傳空索引,實作於 P1(本地)/ P7(Workshop) |
| `InputHandler` | `autoload/input_handler.gd` | 統一 6 鍵輸入與時間戳 | 空殼,本階段僅使用內建 `ui_*` 導航,6 鍵邏輯屬 P4 |
| `SteamManager` | `autoload/steam_manager.gd` | GodotSteam 初始化與 Workshop | 空殼,恆回報離線,完整整合於 P7 |

## 場景狀態機(SSOT §2.2)

`GameManager` 以 `State` enum 與 `goto_scene()` 統一管理場景切換,非法轉換僅記錄錯誤、不執行。

```
BootSplash → MainMenu ─┬→ SongSelect ─→ Gameplay → Results → (返回 SongSelect)
                       ├→ Settings ──(返回)
                       └→ BeatmapStudio → ChartEditor ──(返回 BeatmapStudio)
```

各場景之「可替換視覺節點清單」(Phase 9 美術交接用)請見對應場景資料夾內的 `README.md`。

## 全案共用約定

1. **灰盒原則**:P0–P8 所有 UI 均為 Greybox,Control 節點 + 全域 `theme.tres` 驅動外觀,
   禁止在腳本/場景寫死顏色、字體、尺寸。
2. **色碼集中**:所有色彩常數集中於 `v-1.0/scripts/core/constants.gd` 與
   `v-1.0/assets/theme.tres`,可用 `tools/color_audit.ps1` 稽核(AC-0.3)。
3. **命名規範**:場景 PascalCase(`MainMenu.tscn`)、腳本/資料夾 snake_case(`main_menu.gd`)。
4. **Godot MCP 工作流程**:場景/腳本建立後必須執行驗證,確認零 script error / warning。

## 開發工具

- `tools/color_audit.ps1`:AC-0.3 色碼稽核,執行方式 `pwsh ./tools/color_audit.ps1`。
