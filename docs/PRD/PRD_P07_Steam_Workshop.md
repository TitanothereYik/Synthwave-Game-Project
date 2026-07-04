# PRD — Phase 7:Steam Workshop 整合

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1 |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(Cursor + Godot MCP,遵循 §1.3) |
| 依賴 | P6;阻擋:P8 |
| 決策引用 | D4 |
| **前置(需人類提供)** | Steam AppID(或人類同意暫以 AppID 480 測試);Steamworks 後台 Workshop 已啟用 |

## 1. 目標

以 GodotSteam(ISteamUGC)完成譜面上傳/更新、訂閱同步與離線優雅降級,建立 Workshop 分享生態(§4.7)。

## 2. 範圍

### In Scope
- GodotSteam(GDExtension 版)引入與 `SteamManager` 正式實作(§2.1:初始化、null-safe 降級)
- 上傳/更新流程(由 ChartEditor「分享」觸發,啟用 P6 之 disabled 選項)
- 訂閱同步(SongLibrary 啟動時)
- SongSelect Workshop 徽章接入真實資料(P3 已備邏輯)

### Out of Scope
- 成就、雲存檔(SSOT 提及 GodotSteam 能力,但非 §4.7 範圍;如需納入須另立需求並回報人類)
- 商店頁與發佈(P10)

## 3. 功能需求

### 3.1 上傳流程(§4.7)

| # | 需求 |
|---|---|
| FR-7.1 | 檢查 Steam 初始化成功,否則提示「需在 Steam 環境下執行」 |
| FR-7.2 | 打包內容資料夾:`song.json` + `audio.ogg` + `cover.png` + 該譜面 `chart.json` |
| FR-7.3 | `createItem` → `submitItemUpdate`:標題 = `曲名 [難度]`、描述、預覽圖 = cover、tags = 難度分級 + `"6K"` |
| FR-7.4 | 顯示上傳進度;成功後回寫 `workshop_id` 至 song.json,提供「在 Steam 中檢視」(overlay) |
| FR-7.5 | 更新既有作品:偵測到 `workshop_id` 時走 update 流程(`workshop_id` 不變) |
| FR-7.6 | **法律聲明**:上傳前顯示版權確認勾選框(使用者聲明擁有音訊分享權利),未勾選不得上傳 |

### 3.2 訂閱同步(§4.7)

| # | 需求 |
|---|---|
| FR-7.7 | SongLibrary 啟動時列舉已訂閱項目 → 新項目下載/定位安裝資料夾 → P1 驗證器驗 schema → 併入曲庫(`source=workshop`,**唯讀**:不可刪除/編輯覆寫,「在編輯器開啟」以另存副本方式) |
| FR-7.8 | 已取消訂閱項目自動自曲庫移除 |
| FR-7.9 | 驗證失敗之 Workshop 內容:標示損壞、不可進入(比照 §3.3 容錯) |

### 3.3 離線降級(§4.7)

| # | 需求 |
|---|---|
| FR-7.10 | 無 Steam 環境:所有 Workshop 入口灰化 + 提示,其餘功能不受影響;主選單顯示「離線模式」徽章(P3 已備) |

## 4. 資料契約

`song.json` 之 `source`、`workshop_id` 欄位(§3.2)自本 Phase 起實際使用。Workshop 打包內容 = §3.1 資料夾結構之單譜面子集(FR-7.2)。無 schema 變更。

## 5. UI 建置約束(Greybox,§7 四條,複述)

(1) Control + `theme.tres`,禁寫死顏色/字體/尺寸;(2) 視覺元素獨立子場景、零耦合;(3) Container 佈局;(4) 場景 README 標註可替換視覺節點清單。不含精緻美術條目(§10.1a)。

## 6. 驗收標準

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-7.1 | 端到端:帳號 A 上傳 → 帳號 B 訂閱 → B 選曲頁出現(含徽章)→ 正常遊玩,全程無手動搬檔 | **需人類協助雙帳號實測**;Agent 準備步驟清單與自動檢查點(§4.7 驗收) |
| AC-7.2 | 無 Steam 環境:Workshop 入口全部灰化 + 提示;其餘功能回歸測試全綠 | 自動化(§4.7 驗收) |
| AC-7.3 | 未勾版權聲明無法上傳(UI 阻擋) | 手動 |
| AC-7.4 | 更新既有作品走 update,`workshop_id` 不變 | 實測 |
| AC-7.5 | 退訂後項目自曲庫移除;Workshop 項目不可刪除/覆寫 | 實測 |

## 7. 測試計畫

- 無 Steam 環境全功能回歸(AC-7.2)納入回歸套件(P8 沿用)。
- SteamManager 以介面抽象 + mock,單元測試上傳/同步狀態機(不依賴實際 Steam)。
- 雙帳號端到端手測清單:`docs/qa/workshop_e2e.md`。

## 8. 風險與對策(§9)

| 風險 | 對策 |
|---|---|
| GodotSteam 版本相容(中) | 鎖定 Godot 與 GodotSteam 版本組合並記錄於專案 README;SteamManager 全面 null-safe 降級(§9-5) |
| 版權音訊上傳(中) | FR-7.6 強制勾選(§9-4) |

## 9. Definition of Done(§10.4)

功能完成 + MCP 執行零 error/warning + AC-7.1–7.5 逐條通過(AC-7.1 經人類實測確認)+ 專案 README 更新(steam 模組說明、版本鎖定紀錄)。

## 10. 交付物

`SteamManager` 正式實作、`scripts/steam/workshop_uploader.gd`、`workshop_sync.gd`、上傳 UI(含版權勾選)、mock 測試、`docs/qa/workshop_e2e.md`。
