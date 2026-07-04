# PRD — Phase 8:系統打磨與測試收斂(Phase 9 硬性閘門)

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1 |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(Cursor + Godot MCP,遵循 §1.3) |
| 依賴 | P0–P7 全部;阻擋:P9(硬性閘門) |
| 決策引用 | **D2(原 Phase 8「Hold note」項目移除)**、D4 |

## 1. 目標

收斂全案品質:音效系統完備、效能達標、自動化測試補齊、全功能回歸;**全部綠燈 + 各 Phase 驗收逐條重驗通過**後,方可開啟 Phase 9 人工美術階段(§7-P8、§8.1)。

## 2. 範圍

### In Scope
- **【D2 變更】**SSOT §7-P8 原列「Hold note」自本 Phase 移除,不實作(README 決策紀錄 D2)
- 音效系統完備:hitsound 觸發即時性、UI 音效掛點(佔位音,正式音效 P9 §8.2)、music/sfx audio bus 與音量對應
- 效能優化與基準:選曲 200 首、編輯器 3000 note、gameplay 1080p/60fps;記錄各畫面 draw call 與 GPU 時間基準(供 §8.3-4「+30% 預算」比對)
- 自動化測試補齊為**單一回歸套件**(一鍵執行):Conductor 漂移(P1)、autoplay 判定 + 40fps(P2)、chart 驗證與 hold 降級(P1/D2)、scores 持久化(P3)、校正重現性(P4)、AutoMapper 可重現/合法性/D3 公式(P5)、編輯器 Undo fuzz 與端到端(P6)、無 Steam 降級(P7)
- 全功能回歸:P0–P7 各 PRD 驗收標準逐條重驗
- Phase 9 前置檢核(§8.1):各場景「可替換視覺節點清單」齊備;全案無寫死視覺參數(色碼/字體字串全域搜尋)

### Out of Scope
- 任何新功能、視覺美化(P9)、發佈打包(P10)

## 3. 功能需求

| # | 需求 |
|---|---|
| FR-8.1 | 回歸套件統一入口(headless 可執行,MCP 可自動跑並回收結果) |
| FR-8.2 | 效能基準量測工具與報告:`docs/qa/perf_baseline.md`(§8.3-4 依據) |
| FR-8.3 | P0–P7 驗收重驗核對表:`docs/qa/phase8_reverify.md`(逐條、附證據/日誌連結) |
| FR-8.4 | 色碼/字體字串稽核腳本正式化(P0 之 grep 稽核納入回歸) |
| FR-8.5 | 修復回歸中發現之全部 bug;效能未達標處優化(虛擬化、快取、粒子上限) |

## 4. 資料契約

無新契約;不得變更 §3 schema(如必要變更,依 §10.2 升版並回報人類)。

## 5. UI 建置約束(Greybox,§7 四條,複述)

(1) Control + `theme.tres`,禁寫死顏色/字體/尺寸;(2) 視覺子場景零耦合;(3) Container 佈局;(4) 各場景 README「可替換視覺節點清單」——本 Phase 需確認**全部場景**已齊備(§8.1)。不含精緻美術條目(§10.1a)。

## 6. 驗收標準(= Phase 9 開啟閘門,§8.1)

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-8.1 | 回歸套件一鍵執行**全綠** | FR-8.1 |
| AC-8.2 | P0–P7 各 PRD 驗收標準逐條重驗通過,核對表產出 | FR-8.3 |
| AC-8.3 | 效能:選曲 200 首 60fps、編輯器 3000 note 60fps、gameplay 1080p/60fps;基準文件產出 | FR-8.2 |
| AC-8.4 | 全部場景「可替換視覺節點清單」齊備 | 檢核 |
| AC-8.5 | 全域搜尋零寫死視覺參數(constants.gd / theme.tres 除外) | FR-8.4 |

## 7. 測試計畫

本 Phase 本身即測試收斂:回歸套件建置 + 全量重驗 + 效能量測。產出物即測試證據(FR-8.2、FR-8.3)。

## 8. 風險與對策(§9)

| 風險 | 對策 |
|---|---|
| 回歸發現跨模組深層 bug | 依 §7 依賴序修復並重跑受影響 Phase 之驗收 |
| 效能不達標 | §9 對策:虛擬化、降採樣快取、粒子上限、貼圖圖集 |

## 9. Definition of Done(§10.4)

AC-8.1–8.5 全數通過(= P9 閘門開啟)+ MCP 執行零 error/warning + 專案 README 更新(回歸套件使用說明)。

## 10. 交付物

一鍵回歸套件、`docs/qa/perf_baseline.md`、`docs/qa/phase8_reverify.md`、稽核腳本、bug 修復。
