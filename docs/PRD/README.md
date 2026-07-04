# NEON CASCADE(暫定)— PRD 總索引

> 本目錄為計劃書(SSOT)依其第 10 章「PRD 轉換指引」拆解產出的各 Phase PRD。
> **SSOT**:`docs/synthwave_rhythm_game_plan.md` v1.1。各 PRD 中所有「§」引用均指向 SSOT 章節。
> 衝突處理:PRD 為 SSOT 之細化,不得牴觸 SSOT;SSOT 與本頁「決策紀錄」衝突時,**以決策紀錄為準**(SSOT 原文不回改)。
> Godot 專案根目錄:`v-1.0/`(`res://` 對應此目錄)。

## 文件清單與依賴

| Phase | 文件 | 依賴 | 性質 |
|---|---|---|---|
| 0 | [PRD_P00_專案骨架.md](PRD_P00_專案骨架.md) | 無 | AI 執行 PRD |
| 1 | [PRD_P01_時間核心與資料層.md](PRD_P01_時間核心與資料層.md) | P0 | AI 執行 PRD |
| 2 | [PRD_P02_Gameplay_MVP.md](PRD_P02_Gameplay_MVP.md) | P1 | AI 執行 PRD |
| 3 | [PRD_P03_選曲與主選單.md](PRD_P03_選曲與主選單.md) | P2 | AI 執行 PRD |
| 4 | [PRD_P04_設定系統.md](PRD_P04_設定系統.md) | P2 | AI 執行 PRD |
| 5 | [PRD_P05_AutoMapper.md](PRD_P05_AutoMapper.md) | P1(可與 P3/P4 平行) | AI 執行 PRD |
| 6 | [PRD_P06_Chart_Editor.md](PRD_P06_Chart_Editor.md) | P2 + P5 | AI 執行 PRD |
| 7 | [PRD_P07_Steam_Workshop.md](PRD_P07_Steam_Workshop.md) | P6 | AI 執行 PRD |
| 8 | [PRD_P08_打磨與測試收斂.md](PRD_P08_打磨與測試收斂.md) | P0–P7 全部 | AI 執行 PRD(P9 硬性閘門) |
| 9 | [P09_美術交接文件.md](P09_美術交接文件.md) | P8 閘門通過 | **人工執行**(非 PRD,§10.1) |
| 10 | [PRD_P10_發佈.md](PRD_P10_發佈.md) | P9 | AI 執行 PRD(部分項目需人類) |

執行順序依 §7:每 Phase 通過其驗收標準後方可進入下一 Phase。

## 決策紀錄(Decision Log)

以下為 SSOT §10.5 所列待決事項之人類決策,由 Yik 於 2026-07-04 定案。**所有 PRD 以此為準。**

| # | 事項 | 決策 | 影響範圍 |
|---|---|---|---|
| D1 | 鍵位衝突處理(§4.4.1-3) | **自動交換**:綁定已被其他軌道使用的鍵時,兩軌道鍵位互換並提示 | P4 |
| D2 | Hold note 是否納入 v1(§10.5) | **本專案完全不含 hold note**:遊玩判定僅 tap;AutoMapper 不產出 hold;Chart Editor 無 hold 放置工具;讀取外部(未來版本/Workshop)含 hold 之譜面時**自動降級為 tap**(取 `time_sec` 作頭部判定、忽略 `duration_sec`),不報錯、不阻擋遊玩。chart schema 保留 `type`/`duration_sec` 欄位定義以維持讀取相容,`schema_version` 不變 | P1、P2、P5、P6、P8(SSOT §3.3、§4.3-機制3、§4.5.2-4、§4.6-編輯2、§7-P8「Hold note」等條目均以本決策取代) |
| D3 | difficulty_level 數值公式(§10.5) | **密度公式**(NPS 基礎),公式定義於 P5 PRD §5;權重等常數集中 `constants.gd` | P5、P6 |
| D4 | 遊戲正式名稱(§10.5) | **維持「NEON CASCADE(暫定)」**,正式名稱於發佈前(P10)定案 | 全部文件 |

## 尚待人類決策 / 提供(各 Phase 執行時需回報,不得自行假設)

| 時點 | 事項 |
|---|---|
| P5 開頭 | Spike 完成後之實作選型(方案 A GDExtension / 方案 B GDScript)核可 |
| P7 開頭 | Steam AppID(或同意暫以 480 測試) |
| P10 | 正式遊戲名稱(D4)、商店頁素材、定價與發行資訊 |

## 全案共用約定(每份 PRD 均適用)

1. **灰盒原則(§7,四條 UI 建置約束)**:AI 階段(P0–P8)所有 UI 均為 Greybox;各 PRD 內複述四條約束,PRD 中不得出現要求 AI 產出精緻美術的條目(§10.1a)。
2. **資料契約優先(§10.2)**:§3 JSON schema 為跨模組契約;任何變更需同步更新所有 PRD 並提升 `schema_version`。
3. **命名與程式規範(§10.3、§1.3)**:場景 PascalCase、腳本/資料夾 snake_case;所有魔術數字(判定窗、密度上限、色碼、D3 公式權重)集中於 `scripts/core/constants.gd` 與 `theme.tres`。
4. **Definition of Done(§10.4)**:功能完成 + 透過 Godot MCP 執行無錯誤 + 對應驗收標準逐條通過 + 更新專案 README 模組說明。
5. **Godot MCP 工作流程(§1.3)**:場景/腳本建立後必須執行驗證;每模組完成需擷取日誌確認零 script error 與 warning;未經確認不得修改 `project.godot` 之 InputMap 以外核心設定。

---
*PRD 套件版本 v1.0 — 2026-07-04,由計劃書 v1.1 轉換產出。*
