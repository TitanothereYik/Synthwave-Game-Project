# PRD — Phase 10:發佈

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1 |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(打包/QA 自動化)+ 人類(商店後台、素材、定價) |
| 依賴 | P9(美術驗收通過且回歸全綠) |
| 決策引用 | D4(正式名稱於本 Phase 前定案) |
| **前置(需人類提供)** | 正式遊戲名稱、Steam AppID 與後台權限、商店頁素材方向、定價/發行日 |

## 1. 目標

打包匯出、Steam 商店上架準備與最終 QA,達成 60fps 穩定與完整 QA 清單通過(§7-P10)。

## 2. 範圍

### In Scope
- Windows x86_64 匯出 preset:圖示、版本號注入、匯出參數;匯出成品煙霧測試
- GodotSteam 執行期檔案隨附;Steam depot 目錄結構與上傳檢查清單(後台操作由人類執行)
- 最終 QA 清單制定與執行(詳 §3)
- 商店頁素材**支援**:文案草稿、截圖清單建議(素材製作與上架由人類執行)
- `assets/LICENSES.md` 最終審核(全部素材授權齊備)

### Out of Scope
- 新功能、平衡調整
- 多平台(Windows 以外)移植

## 3. 功能需求

| # | 需求 |
|---|---|
| FR-10.1 | 匯出 preset 建立與文件化(`docs/qa/export_guide.md`);版本號自 `constants.gd` 單一來源注入並顯示於主選單(§4.1-5) |
| FR-10.2 | 最終 QA 清單 `docs/qa/release_checklist.md`,至少涵蓋:全功能冒煙(各 Phase 驗收抽測)、效能(1080p 全程 60fps:遊玩 3 首、選曲 200 首、編輯器 3000 note)、多解析度/視窗模式切換、離線(無 Steam)完整流程、首次啟動體驗(乾淨 `user://`:預設值建立、無 crash)、Workshop 端到端抽測、LICENSES 完整 |
| FR-10.3 | 匯出成品(非編輯器環境)執行回歸套件可行子集 + 手動 QA |
| FR-10.4 | 發佈候選(RC)流程:QA 全過 → 標記 git tag → 產出變更紀錄 |

## 4. 資料契約

無變更。需驗證匯出版 `user://` 路徑行為與開發環境一致(settings/songs/scores)。

## 5. UI 建置約束

不適用新建 UI;不得為發佈需求回改 P9 已驗收之視覺(問題回報人類)。

## 6. 驗收標準

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-10.1 | 匯出成品於乾淨 Windows 環境啟動並完成完整遊戲循環(選單→選曲→遊玩→結算),零 crash | 實機/VM 測試 |
| AC-10.2 | 1080p 全程 60fps 穩定(FR-10.2 效能項) | 效能監測(§7-P10) |
| AC-10.3 | `release_checklist.md` 全項通過並留存紀錄 | 核對表 |
| AC-10.4 | 離線模式完整可玩;首次啟動體驗無異常 | 實測 |
| AC-10.5 | LICENSES.md 齊備;版本號正確顯示 | 檢核 |

## 7. 測試計畫

最終 QA 即本 Phase 主體(FR-10.2、FR-10.3);Steam 上傳後之商店端驗證由人類執行,Agent 提供檢查清單。

## 8. 風險與對策

| 風險 | 對策 |
|---|---|
| 匯出版行為與編輯器環境不一致 | FR-10.3 於匯出成品跑回歸子集;乾淨環境測試 |
| 素材授權疑義 | LICENSES.md 最終審核為 AC-10.5 硬性項 |

## 9. Definition of Done(§10.4)

AC-10.1–10.5 全數通過 + 人類確認上架資訊 + git tag 與變更紀錄產出 + 專案 README 更新(發佈流程說明)。

## 10. 交付物

匯出 preset 與成品、`docs/qa/release_checklist.md`(已執行)、`docs/qa/export_guide.md`、depot 檢查清單、商店文案草稿、變更紀錄。
