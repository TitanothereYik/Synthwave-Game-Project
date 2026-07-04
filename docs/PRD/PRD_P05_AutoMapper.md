# PRD — Phase 5:Auto-Beatmapping(AutoMapper)★ 核心賣點

| 欄位 | 內容 |
|---|---|
| 專案 | NEON CASCADE(暫定)— 6K Synthwave VSRG(D4) |
| SSOT | `docs/synthwave_rhythm_game_plan.md` v1.1 |
| PRD 版本 | v1.0(2026-07-04) |
| 執行者 | AI Agent(Cursor + Godot MCP,遵循 §1.3) |
| 依賴 | P1(可與 P3/P4 平行);與 P2 共同阻擋 P6 |
| 決策引用 | **D2(不產出 hold)**、**D3(密度公式,本文件 §5 定義)**、D4 |

## 1. 目標

一鍵全自動製譜:任意 2–5 分鐘音訊無人工介入產出**可玩、合法、可重現**的譜面,並完成 BeatmapStudio 匯入流程。

## 2. 前置:技術驗證 Spike(§4.5.3,本 Phase 開頭執行)

- 比較 **方案 A**(GDExtension,Rust 或 C++:FFT + onset + BPM;目標 3 分鐘曲 < 5 秒)與 **方案 B**(純 GDScript + Godot 內建 FFT;可接受 < 30 秒則採用)。
- Spike 驗收:3 首不同風格測試曲,BPM 誤差 ≤ ±1(或整數倍/半拍關係);onset 召回主觀達「大部分重音有 note」。
- **Spike 結果與選型建議需回報人類核可後才進入正式實作**(README「尚待人類決策」;§10.5 精神)。選型報告存 `docs/spike_automapper.md`。

## 3. 範圍

### In Scope
- 分析管線(§4.5.2,詳 §4 本文件)
- BeatmapStudio 匯入流程(§4.5.1)
- D3 難度公式實作與單元測試
- 與編輯器之 handoff 介面(API 佔位)

### Out of Scope
- **hold 生成(D2:SSOT §4.5.2-4 刪除,輸出僅 tap)**
- ChartEditor 本體與「無縫進入編輯器」端到端(P6;§7 依賴 6←2+5)
- Workshop 上傳(P7)

## 4. 功能需求

### 4.1 分析管線(§4.5.2)

| # | 需求 |
|---|---|
| FR-5.1 | 解碼:音訊 → mono PCM 44.1kHz |
| FR-5.2 | Onset:STFT(視窗 1024、hop 512、Hann);正向頻譜通量 + 自適應閾值(移動中位數 × 係數)取峰值;低頻(<200Hz)與中高頻分帶各自偵測(供軌道分配) |
| FR-5.3 | BPM:onset 強度包絡自相關(60–200 BPM)取最強週期;輸出 BPM + downbeat offset;編輯器端可修正並提供 tap-tempo(P6) |
| FR-5.4 | 量化:onset 對齊最近節拍細分(Easy=1/1+1/2、Normal=1/2+1/4、Hard=1/4+1/8、Expert=1/8+1/16);偏差 > 40ms 依難度捨棄或保留原始時間 |
| FR-5.5 | 密度控制:每秒 note 上限 Easy≈1.5 / Normal≈3 / Hard≈5 / Expert≈8 + 最小間隔;弱 onset 優先剔除 |
| FR-5.6 | 軌道分配:低頻偏外側軌(0,5 / 1,4)、中高頻偏內側;同軌間隔 ≥ 難度最小值;強 onset(能量前 15%)可 2-note 和弦(Hard 以上可 3-note);左右手(0–2 / 3–5)交替權重平衡;以 `song_id` 為 seed 之偽隨機擾動(**可重現**) |
| FR-5.7 | 輸出:合法 `*.chart.json`(§3.3)+ `bpm_events`;`creator = "AutoMapper v1"`;**僅 tap(D2)** |
| FR-5.8 | 全部管線參數(閾值係數、密度上限、和弦比例、D3 權重)集中 `constants.gd`(§10.3),可調參迭代 |

### 4.2 BeatmapStudio 流程(§4.5.1)

| # | 需求 |
|---|---|
| FR-5.9 | 系統檔案對話框選擇 .ogg / .mp3 / .wav;曲名/藝術家自檔名/標籤自動帶入(可改);目標難度選擇(Easy/Normal/Hard/Expert) |
| FR-5.10 | 音訊複製並轉檔至 `user://songs/<song_id>/audio.ogg`;轉檔失敗**明確報錯** |
| FR-5.11 | 分析於背景執行緒(Thread/WorkerThreadPool),UI 顯示階段進度(解碼→BPM→Onset→生成)且**可取消**;取消後清除殘留檔案 |
| FR-5.12 | 完成後:寫入本地曲庫(song.json + chart.json)即選曲頁可玩;呼叫編輯器 handoff API(P6 前為佔位:顯示「編輯器於 P6 提供」並返回 Studio) |

## 5. 資料契約

讀:原始音訊檔。寫:`song.json`(§3.2)、`*.chart.json`(§3.3,僅 tap)。

**D3 難度公式(定案,本 PRD 為權威定義)**:

```
avg_nps  = note 總數 ÷ max(最後 note 時間 − 首 note 時間, 1.0)   # 秒
peak_nps = max(任一 4 秒滑動視窗內 note 數, 步進 0.5s) ÷ 4
difficulty_level = clamp(round(2 × avg_nps + 1 × peak_nps), 1, 20)
```

權重(2, 1)、窗長 4s、步進 0.5s、clamp [1,20] 皆為 `constants.gd` 常數;調參不影響 schema(僅輸出值)。`difficulty_name` 仍由使用者選擇之目標難度命名(如 `Auto-Normal`)。此公式同時供 P6 編輯器「預估難度」使用。

## 6. UI 建置約束(Greybox,§7 四條,複述)

(1) Control + `theme.tres`,禁寫死顏色/字體/尺寸;(2) 視覺元素獨立子場景、零耦合;(3) Container 佈局;(4) 場景 README 標註可替換視覺節點清單。不含精緻美術條目(§10.1a)。

## 7. 驗收標準

| # | 標準 | 驗證方式 |
|---|---|---|
| AC-5.1 | 任意 2–5 分鐘音訊(3 首測試曲 + ≥2 首未見曲)無人工介入產出通過 P1 驗證器之譜面且可遊玩 | 端到端自動化(§4.5 驗收) |
| AC-5.2 | 可重現性:同輸入 + 同難度 ×3 → 產出 JSON 完全一致 | 自動化(§4.5 驗收) |
| AC-5.3 | 合法性檢查器:Easy/Normal 同軌間隔 < 80ms 之連打 = 0;>3 鍵同時 = 0;各難度 nps 不超上限 | 自動化(§4.5 驗收) |
| AC-5.4 | BPM:3 首測試曲誤差 ≤ ±1 BPM(或整數倍/半拍關係) | 自動化(§4.5.3) |
| AC-5.5 | 分析中 UI 可操作、可取消,取消後無殘留檔案 | 手動 + 檔案檢查 |
| AC-5.6 | 效能:3 分鐘曲 — 方案 A < 5s / 方案 B < 30s(依核可選型) | 計時自動化 |
| AC-5.7 | D3 公式:構造已知密度譜面,輸出符合手算值 | 單元測試 |
| AC-5.8 | 產出 notes 中 `type=="hold"` 數量 = 0(D2) | 單元測試 |

## 8. 測試計畫

- 合法性檢查器(AC-5.3)獨立成工具腳本,供 P6/P8 重用。
- 主觀評測清單:5 首多風格曲目之生成結果評分表(§9 對策),存 `docs/qa/automapper_eval.md`,供調參迭代。
- 可重現性、效能、D3 公式測試納入回歸套件。

## 9. 風險與對策(§9)

| 風險 | 對策 |
|---|---|
| GDScript 音訊分析太慢(高) | Spike 先行決定 GDExtension;分析一律背景執行緒(§9-2) |
| 譜面品質不佳(中) | 參數集中可調(FR-5.8)+ 5 首主觀評測清單迭代(§9-3) |
| MP3 解碼問題(中) | 匯入即轉 ogg(§9-4);轉檔失敗明確報錯(FR-5.10) |

## 10. Definition of Done(§10.4)

Spike 報告經人類核可 + 功能完成 + MCP 執行零 error/warning + AC-5.1–5.8 逐條通過 + 專案 README 更新(automapper 模組說明)。

## 11. 交付物

`scripts/automapper/`(audio_decoder、onset_detector、bpm_detector、note_generator)或對應 GDExtension、BeatmapStudio 場景、合法性檢查器、`docs/spike_automapper.md`、`docs/qa/automapper_eval.md`、測試。
