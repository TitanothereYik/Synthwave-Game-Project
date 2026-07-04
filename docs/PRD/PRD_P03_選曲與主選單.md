# PRD — Phase 3:選曲頁 + 主選單

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1 |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(Cursor + Godot MCP,遵循 §1.3) |
| 依賴 | P2 |
| 決策引用 | D4 |

## 1. 目標

完成完整遊戲循環:選單 → 選曲 → 遊玩 → 結算 → 選曲(§7-P3 驗收),含曲庫索引、預覽播放、成績持久化與 Synthwave 灰盒背景。

## 2. 範圍

### In Scope
- **MainMenu(§4.1)**:四選項(開始遊戲/譜面工房/設定/離開);程式化背景 **灰盒簡化版** shader(透視網格 + 漸層,禁止影片檔;精緻版留 P9);BGM 循環 + 場景切換交叉淡出(AudioManager);鍵盤(方向鍵+Enter)與滑鼠等效操作;焦點光暈(theme 焦點樣式);版本號;偵測不到 Steam 顯示「離線模式」徽章(SteamManager 空殼恆離線)
- **SongSelect(§4.2)**:左側可捲動清單(封面縮圖/曲名/藝術家/BPM,方向鍵+滾輪);右側詳情(大封面、難度清單含等級、個人最佳:分數/準確率/最大連擊/評級);停留 0.4s 自動預覽(`preview_start_sec` 起,淡入淡出);排序(曲名/藝術家/BPM/難度);搜尋框即時過濾;右鍵/按鍵選單:`遊玩`、`在編輯器中開啟`(**P6 前 disabled**)、`刪除(僅本地)`;損壞項標示錯誤且不可進入;Workshop 徽章邏輯先備(P7 前無資料)
- **SongLibrary(§2.1)**:啟動掃描 `user://songs/`、建立索引、封面快取;Workshop 併入留 P7 掛點
- **成績持久化(§4.2-7)**:`user://scores.json` 以 `chart_id` 為鍵;Results 接入真實成績與刷新紀錄判斷
- Gameplay / Results 流程接入選曲(重試/返回選曲)

### Out of Scope
- Workshop 訂閱同步(P7)
- 編輯器開啟(P6 啟用)
- 精緻視覺(P9)

## 3. 功能需求

依 §4.1 功能需求 1–5、§4.2 功能需求 1–7 逐條實作(上節已列),補充實作規範:

| # | 規範 |
|---|---|
| FR-3.1 | 清單需虛擬化或分頁載入封面,以支撐 200 首 60fps(§4.2 驗收) |
| FR-3.2 | 預覽播放經 AudioManager,切歌/離開頁面時正確淡出停止 |
| FR-3.3 | 刪除僅允許 `source=local`;需確認對話框;刪除後重建索引 |
| FR-3.4 | 主選單背景 shader 為獨立子場景(`BackgroundLayer.tscn`),灰盒約束 2 |

## 4. 資料契約

讀取:`song.json`(§3.2)、`*.chart.json`(§3.3)。**新契約(本 PRD 定義,變更依 §10.2)**:`user://scores.json`:

```json
{
  "schema_version": 1,
  "scores": {
    "<chart_id>": {
      "score": 987654,
      "accuracy": 98.76,
      "max_combo": 512,
      "grade": "S",
      "play_count": 3,
      "updated_at": "2026-07-04T12:00:00Z"
    }
  }
}
```

損壞之 scores.json:備份 `.bak` 後重建空檔,不得 crash(比照 §3.4 容錯)。

## 5. UI 建置約束(Greybox,§7 四條,複述)

(1) Control + `theme.tres`,禁寫死顏色/字體/尺寸;(2) 視覺元素(背景 shader、封面框等)獨立子場景、零耦合;(3) Container 佈局;(4) 場景 README 標註可替換視覺節點清單。不含精緻美術條目(§10.1a)。

## 6. 驗收標準

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-3.1 | 200 首(腳本生成假資料)清單捲動 60fps | 效能監測(§4.2 驗收) |
| AC-3.2 | 損壞 song.json/譜面顯示錯誤標示且不可進入 | 置入 P1 損壞樣本驗證 |
| AC-3.3 | 完整循環零報錯:選單→選曲→遊玩→結算→選曲 | MCP 日誌(§7-P3) |
| AC-3.4 | 成績寫入/讀回/刷新紀錄正確;損壞 scores.json 回退 | 單元測試 |
| AC-3.5 | 主選單背景於 1080p/60fps 不掉幀 | 效能監測(§4.1 驗收) |
| AC-3.6 | 全部按鈕鍵盤可循環聚焦,Enter 與滑鼠點擊行為一致 | 手動走查(§4.1 驗收) |
| AC-3.7 | 停留 0.4s 觸發預覽,自 `preview_start_sec` 淡入 | 手動 + 日誌 |

## 7. 測試計畫

- 假資料生成腳本(200 首)供效能測試,保留供 P8 回歸。
- scores.json 單元測試(寫入/讀回/升級紀錄/容錯)。
- 完整循環冒煙測試納入回歸套件。

## 8. 風險與對策(§9)

| 風險 | 對策 |
|---|---|
| 大曲庫掉幀 | FR-3.1 虛擬化清單 + 封面分頁載入(§9-6 同法) |
| 背景 shader 佔用過高 | 灰盒簡化版;AC-3.5 效能驗收;精緻化留 P9 且受 §8.3 預算約束 |

## 9. Definition of Done(§10.4)

功能完成 + MCP 執行零 error/warning + AC-3.1–3.7 逐條通過 + 專案 README 更新(main_menu / song_select 模組說明 + 可替換視覺節點清單)。

## 10. 交付物

MainMenu、SongSelect 場景組、`SongLibrary` 實作、`scores.json` 讀寫模組、`BackgroundLayer.tscn`(灰盒)、假資料生成腳本、測試。
