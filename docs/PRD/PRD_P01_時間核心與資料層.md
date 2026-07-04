# PRD — Phase 1:時間核心 + 資料層

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1 |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(Cursor + Godot MCP,遵循 §1.3) |
| 依賴 | P0;阻擋:P2、P5 |
| 決策引用 | D2(hold 降級)、D4 |

## 1. 目標

建立**全專案唯一**歌曲時間源(Conductor)與資料層:song/chart JSON 讀寫與驗證、SettingsManager 完整讀寫、測試資產,並通過漂移與容錯驗收。此為全專案最重要基礎(§2.3)。

## 2. 範圍

### In Scope
- Conductor(§2.3):`AudioManager.get_song_time_sec()` 及播放控制(play/pause/seek/stop)之時間一致性
- `scripts/core/chart_loader.gd`:§3.1–3.3 讀寫與 schema 驗證、損壞標記
- **D2 降級規則**:載入時 `type=="hold"` → 轉為 tap(保留 `time_sec`,忽略 `duration_sec`),記錄一則 info log,不報錯
- `SettingsManager`:§3.4 全欄位 typed API、預設值、損壞回退
- 測試資產(§10.6):`res://tests/assets/` 三音檔 + 手工譜面
- Conductor 漂移自動化測試場景
- 單元測試框架引入(GUT 或等效)

### Out of Scope
- 遊玩判定與 InputHandler 按鍵時間戳(P2)
- `scores.json`(P3,契約屆時定義)
- Workshop 內容掃描(P7;`source`/`workshop_id` 欄位僅解析)

## 3. 功能需求

| # | 需求 | SSOT 依據 |
|---|---|---|
| FR-1.1 | Conductor 公式照 §2.3 程式碼:`playback_position + time_since_last_mix − output_latency + audio_offset_sec`;`audio_offset_sec` 取自 SettingsManager;暫停時時間凍結;禁止其他模組自行計時 | §2.3 |
| FR-1.2 | 曲庫掃描:`user://songs/<song_id>/` 結構(§3.1);`song.json` 欄位驗證(§3.2);audio/cover 檔案存在性檢查 | §3.1、§3.2 |
| FR-1.3 | chart 驗證(§3.3):`schema_version==1`、uuid 欄位、`key_count==6`、`lane∈[0,5]`、`time_sec≥0` 且非遞減(同刻限不同 lane)、`bpm_events` 非空且遞增、`type∈{tap,hold}`;時間單位一律秒(float) | §3.3 |
| FR-1.4 | D2 降級:hold→tap 於載入層一次性轉換;本專案所有寫出端(P5 AutoMapper、P6 編輯器)僅產生 tap | D2 |
| FR-1.5 | 損壞處理:任何驗證失敗 → 標記 corrupt + 原因字串,供選曲頁顯示且不可進入遊玩(§3.3);不得 crash | §3.3、§4.2 |
| FR-1.6 | SettingsManager:§3.4 全欄位(input/calibration/gameplay/audio/video)get/set、變更即寫檔;檔案損壞 → 備份 `.bak` 後重建預設 | §3.4 |
| FR-1.7 | 測試資產:120 BPM 節拍器音檔、一首慢歌、一首快歌(自行生成或無版權素材,授權記錄)+ 對應手工譜面,置 `res://tests/assets/`,供全案回歸共用 | §10.6 |
| FR-1.8 | 漂移測試場景:播放節拍器 ≥60s,比對節拍理論時間與 `get_song_time_sec()`,輸出最大/平均漂移 | §2.3 |

## 4. 資料契約

§3.1–3.4 全文為本 Phase 實作契約。變更需提升 `schema_version` 並同步全部 PRD(§10.2)。D2:schema **保留** `type`/`duration_sec` 欄位定義(讀取相容),`schema_version` 不變。

## 5. UI 建置約束(Greybox,§7 四條)

本 Phase UI 僅測試場景,仍適用:(1) Control + theme.tres,禁寫死視覺參數;(2) 視覺子場景與邏輯零耦合;(3) Container 佈局;(4) 場景 README 標註可替換視覺節點清單。不含精緻美術條目(§10.1a)。

## 6. 驗收標準

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-1.1 | 漂移測試:≥60s 播放,漂移 < 2ms/分鐘 | FR-1.8 場景自動化(§2.3) |
| AC-1.2 | 五類損壞檔(缺欄位、錯 schema_version、lane 越界、時間非遞減違規、JSON 語法錯)全部標記 corrupt、零 crash | 單元測試 |
| AC-1.3 | settings.cfg 刪除/損壞/缺欄 → 回退預設並重寫,零 crash | 單元測試 |
| AC-1.4 | 含 hold 測試譜載入 → notes 全為 tap(斷言 type 與數量) | 單元測試(D2) |
| AC-1.5 | Round-trip:手工譜載入→寫出→再載入,深度相等 | 單元測試 |

## 7. 測試計畫

- 單元測試:FR-1.3 驗證規則逐條、FR-1.4 降級、FR-1.6 回退、AC-1.5 round-trip。
- 漂移測試場景納入回歸套件(P8 收斂沿用)。
- MCP 執行日誌零 error/warning(§1.3)。

## 8. 風險與對策(§9)

| 風險 | 對策 |
|---|---|
| 音訊延遲導致判定不準(高) | Conductor 統一時間源 + 雙偏移校正;本 Phase 即建立自動化漂移測試(§9-1) |
| 資料格式後續變更牽連全模組 | §10.2:schema 變更需升版並同步全部 PRD |

## 9. Definition of Done(§10.4)

功能完成 + MCP 執行零 error/warning + AC-1.1–1.5 逐條通過 + 專案 README 更新(Conductor 使用規範:禁止自行計時)。

## 10. 交付物

`AudioManager` 時間 API、`SettingsManager` 完整實作、`chart_loader.gd`(含驗證器與 D2 降級)、`tests/assets/*`(3 音檔 + 手工譜面 + 含 hold 之降級測試譜)、漂移測試場景、單元測試套件。
