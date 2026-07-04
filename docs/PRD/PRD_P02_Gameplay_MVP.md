# PRD — Phase 2:Gameplay MVP(6K 下落式,tap-only)

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1 |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(Cursor + Godot MCP,遵循 §1.3) |
| 依賴 | P1;阻擋:P3、P4、P6 |
| 決策引用 | D2(僅 tap)、D4 |

## 1. 目標

完成可遊玩核心:載入譜面 → 6K 下落 → tap 判定/計分 → Results,含 autoplay 除錯模式與暫停;判定準確度與幀率解耦。

## 2. 範圍

### In Scope(§4.3 全文,hold 除外)
- 畫面佈局(灰盒):中央 6 軌 + 判定線 + 6 receptor;左分數/combo、右即時準確率、頂部進度條、判定文字於軌道中央偏上;低干擾背景佔位
- `InputHandler`(§2.1):`_input()` 以 physical keycode 比對,發出帶 `get_song_time_sec() + input_offset_sec` 時間戳之按鍵訊號(遊玩與校正共用);鍵位自 SettingsManager 讀取,**禁止硬編碼**(預設 S D F J K L)
- 判定、分數、評級(§4.3 表,詳 §5 本文件)
- Note 生成與移動:依 `scroll_speed` 與「抵達判定線時間 = note.time_sec」反推每幀 Y;Conductor 時間驅動,**不使用物理引擎**
- 每軌同一時間僅判定「最接近判定線且未被消耗」的 note
- 打擊回饋(灰盒):receptor 閃光、簡易粒子、hitsound 開關(佔位音),封裝為獨立子場景(`HitEffect.tscn`)
- 暫停(Esc):繼續(3 秒倒數)/ 重試 / 返回選曲;音樂暫停、時間軸凍結
- Results 場景:分數、準確率、最大 combo、各判定數量、評級、是否刷新紀錄(P3 前以佔位資料)、重試 / 返回選曲
- `autoplay` 除錯開關(§4.3 驗收)
- 判定與渲染解耦:40fps 下判定準確度不劣化

### Out of Scope
- hold note(D2:本專案不含;loader 已於 P1 降級,gameplay 僅處理 tap)
- 選曲整合(P3;先以除錯選單載入 P1 測試譜)
- 成績持久化(P3)
- 正式音效、精緻特效(P8 / P9)

## 3. 功能需求

判定窗(|Δt| = |按鍵時間 − note 時間|,§4.3):

| 判定 | 窗口 | 分數權重 | 準確率權重 |
|---|---|---|---|
| PERFECT | ≤ 30 ms | 1.0 | 100% |
| GREAT | ≤ 60 ms | 0.7 | 80% |
| GOOD | ≤ 100 ms | 0.4 | 50% |
| MISS | > 100 ms 或未按 | 0 | 0% |

- 早按 −100ms ~ −150ms:判 MISS 並消耗該 note;早於 −150ms:不消耗。
- 分數:總分上限 1,000,000,平均分配至所有 note 後乘以判定權重;與 combo 無關(combo 僅展示與評級參考)。
- 評級:SS ≥ 99%、S ≥ 95%、A ≥ 90%、B ≥ 80%、C ≥ 70%、D < 70%。
- 以上全部常數集中 `constants.gd`(§10.3);判定邏輯抽為純函式(`judgement.gd`)以利單元測試。
- 按鍵時間戳於 `_input()` 取得,判定用「按鍵時間戳 vs note 目標時間」,**不得**使用碰撞或每幀距離判定(§2.3)。

## 4. 資料契約

讀取:`*.chart.json`(§3.3,經 P1 驗證與 D2 降級)、`settings.cfg`(§3.4:lane_keys、雙 offset、scroll_speed、音量、hitsound)。寫出:無(成績持久化於 P3)。

## 5. UI 建置約束(Greybox,§7 四條,複述)

(1) Control + `theme.tres`,禁寫死顏色/字體/尺寸;(2) 視覺元素(背景、`HitEffect.tscn` 等)獨立子場景、與邏輯零耦合;(3) Container 佈局;(4) 場景 README 標註可替換視覺節點清單。不含精緻美術條目(§10.1a)。

## 6. 驗收標準

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-2.1 | autoplay 於 P1 手工測試譜 → 100% PERFECT、1,000,000 分 | 自動化(§4.3 驗收) |
| AC-2.2 | 限幀 40fps 下 autoplay 仍 100% PERFECT(判定與渲染解耦,§4.3-7) | 自動化 |
| AC-2.3 | 判定邊界單元測試:Δt = ±29/31、±59/61、±99/101、−149/−151 ms → 判定與消耗行為正確 | 單元測試 |
| AC-2.4 | 暫停期間時間凍結;恢復經 3 秒倒數後時間連續(跳變 < 5ms) | 自動化/日誌 |
| AC-2.5 | Results 統計與遊玩過程一致(autoplay + 腳本注入 MISS 驗證) | 自動化 |

## 7. 測試計畫

- `judgement.gd`、`score.gd` 純函式單元測試(邊界值 AC-2.3)。
- autoplay 回歸測試(納入回歸套件,P8 沿用)。
- 低幀率模擬(`Engine.max_fps = 40`)回歸。
- 手動體感試玩(慢歌/快歌測試資產)。

## 8. 風險與對策(§9)

| 風險 | 對策 |
|---|---|
| 音訊延遲判定不準(高) | 全部時間經 Conductor;雙 offset 套用;漂移測試常紅線 |
| 低幀率判定劣化 | 判定以輸入時間戳計算、與渲染解耦;AC-2.2 常態回歸 |

## 9. Definition of Done(§10.4)

功能完成 + MCP 執行零 error/warning + AC-2.1–2.5 逐條通過 + 專案 README 更新(gameplay 模組說明 + 可替換視覺節點清單)。

## 10. 交付物

Gameplay 場景組、`InputHandler` 實作、`judgement.gd` / `score.gd`、Results 場景、autoplay 開關、`HitEffect.tscn` 等視覺子場景、單元/回歸測試。
