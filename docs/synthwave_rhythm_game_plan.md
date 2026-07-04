# Synthwave 音樂遊戲開發計劃書
## 專案代號:NEON CASCADE(暫定)

> **文件用途**:本計劃書為交付給下游 AI Agent 的總體規劃文件。下游 Agent 應以本文件為單一事實來源(Single Source of Truth),將各模組拆解為獨立的 PRD 需求文檔與工作階段(Work Phases)。文中所有「驗收標準」皆可直接轉寫為 PRD 的 Acceptance Criteria。

---

## 1. 專案概述

### 1.1 產品定位
- **類型**:6 鍵(6K)垂直下落式音樂節奏遊戲(VSRG, Vertical Scrolling Rhythm Game)
- **視覺主題**:Synthwave / Retrowave(霓虹紫粉、網格地平線、日落漸層、CRT 掃描線)
- **目標平台**:PC(Windows 優先,Steam 發行),鍵盤操作
- **核心賣點**:
  1. 內建**一鍵全自動製譜(Auto-Beatmapping)**,大幅降低玩家自製譜面門檻
  2. 全自動生成後**無縫進入可視化譜面編輯器**,玩家可微調或直接採用
  3. **Steam 工作坊(Steam Workshop)** 譜面分享生態

### 1.2 開發工具鏈
| 項目 | 選型 | 說明 |
|---|---|---|
| 遊戲引擎 | **Godot 4.4+**(穩定版) | 開源、輕量、GDScript 迭代快 |
| AI 開發環境 | **Cursor + Godot MCP** | Agent 透過 MCP 直接操作 Godot 專案:建立場景、節點、執行專案、讀取錯誤輸出 |
| 主要語言 | GDScript | 必要時以 GDExtension(C++/Rust)處理音訊分析等效能瓶頸 |
| Steam 整合 | **GodotSteam**(GDExtension 版) | Workshop / 成就 / 雲存檔 |
| 版本控制 | Git(.gitignore 需排除 .godot/ 快取) | |

### 1.3 Godot MCP 工作流程約定(給下游 Agent)
- 所有場景(.tscn)、腳本(.gd)、資源(.tres)透過 MCP 工具或直接檔案寫入建立,建立後**必須**執行專案或場景驗證無報錯。
- 每完成一個模組,使用 MCP 的 run/debug 能力擷取 Godot 輸出日誌,確認無 script error 與 warning 才視為完成。
- 場景命名採 PascalCase(`MainMenu.tscn`),腳本與資料夾採 snake_case(`main_menu.gd`)。
- 禁止在未經確認的情況下修改 `project.godot` 的 InputMap 以外核心設定。

---

## 2. 系統架構總覽

### 2.1 Autoload(全域單例)
| 單例 | 職責 |
|---|---|
| `GameManager` | 全域狀態機(目前場景、選中歌曲、選中難度)、場景切換與轉場 |
| `AudioManager` | 音樂播放、精確播放位置查詢(Conductor)、音效(SFX)、預覽播放 |
| `SettingsManager` | 讀寫 `user://settings.cfg`:鍵位、延遲偏移、音量、下落速度、顯示設定 |
| `SongLibrary` | 掃描本地曲庫與 Workshop 訂閱內容、建立歌曲/譜面索引、快取封面 |
| `InputHandler` | 統一處理 6 鍵輸入,發出帶時間戳的按鍵訊號(供遊玩與校正共用) |
| `SteamManager` | GodotSteam 初始化、Workshop 上傳/下載/訂閱同步(無 Steam 環境時優雅降級) |

### 2.2 場景流程圖(狀態機)
```
BootSplash → MainMenu ─┬→ SongSelect ─┬→ Gameplay → Results → (返回 SongSelect)
                       │              └→ (預覽播放)
                       ├→ Settings(鍵位 / 延遲校正 / 音量 / 顯示)
                       ├→ BeatmapStudio ─→ AutoMapper(一鍵製譜) → ChartEditor ─┬→ 存入本地曲庫
                       │                                                      └→ 上傳 Steam Workshop
                       └→ Quit
```
- `ChartEditor` 亦可從 `SongSelect` 對現有譜面進入(編輯既有譜面)。

### 2.3 核心時間同步(Conductor 模式)—— 全專案最重要的基礎
所有遊玩、製譜、校正皆依賴**同一個**歌曲時間函式,禁止各模組自行計時:

```gdscript
# AudioManager 內
func get_song_time_sec() -> float:
    return music_player.get_playback_position() \
        + AudioServer.get_time_since_last_mix() \
        - AudioServer.get_output_latency() \
        + SettingsManager.audio_offset_sec   # 使用者校正值
```
- 判定使用「按鍵時間戳 vs note 目標時間」,**不得**使用碰撞或每幀距離判定。
- 按鍵時間戳於 `_input()` 取得當下 `get_song_time_sec()`,並額外套用 `input_offset_sec`(校正頁產出)。
- 下游 Agent 必須為 Conductor 撰寫單元測試場景:播放固定 BPM 節拍音檔,驗證回報時間漂移 < 2ms/分鐘。

---

## 3. 資料格式規格(必須嚴格遵守,供全模組共用)

### 3.1 歌曲資料夾結構(本地曲庫)
```
user://songs/<song_id>/
├── song.json          # 歌曲元資料
├── audio.ogg          # 音源(僅支援 .ogg / .mp3,匯入時轉檔為 ogg)
├── cover.png          # 封面(建議 512x512)
└── charts/
    ├── easy.chart.json
    ├── normal.chart.json
    └── custom_xxxx.chart.json
```

### 3.2 `song.json`
```json
{
  "schema_version": 1,
  "song_id": "uuid-v4",
  "title": "Night Drive",
  "artist": "Unknown Artist",
  "bpm": 128.0,
  "preview_start_sec": 45.2,
  "audio_file": "audio.ogg",
  "cover_file": "cover.png",
  "source": "local | workshop",
  "workshop_id": null
}
```

### 3.3 譜面格式 `*.chart.json`
```json
{
  "schema_version": 1,
  "chart_id": "uuid-v4",
  "song_id": "uuid-v4",
  "difficulty_name": "Auto-Normal",
  "difficulty_level": 7,
  "creator": "AutoMapper v1 | SteamPersonaName",
  "key_count": 6,
  "audio_offset_sec": 0.0,
  "bpm_events": [ { "time_sec": 0.0, "bpm": 128.0 } ],
  "notes": [
    { "time_sec": 1.875, "lane": 0, "type": "tap" },
    { "time_sec": 2.343, "lane": 3, "type": "hold", "duration_sec": 0.9375 }
  ]
}
```
- `lane`:0–5,對應由左至右六條軌道。
- `type`:`tap` | `hold`(第一版僅需這兩種;`hold` 可列為 Phase 2)。
- 所有時間單位一律為**秒(float)**,節拍換算僅在編輯器 UI 層進行。
- 讀取時必須驗證 schema_version 與欄位完整性,損壞譜面需在選曲頁標示且不可進入遊玩。

### 3.4 `user://settings.cfg`(ConfigFile)
```
[input]
lane_keys = ["S","D","F","J","K","L"]      ; 儲存 physical keycode 字串
[calibration]
audio_offset_sec = 0.0                     ; 音訊偏移(判定線與聽感)
input_offset_sec = 0.0                     ; 輸入延遲補償
[gameplay]
scroll_speed = 8.0                         ; note 下落速度倍率
[audio]
music_volume_db = 0.0
sfx_volume_db = 0.0
hitsound_enabled = true
[video]
fullscreen = true
vsync = true
show_fps = false
```

---

## 4. 功能模組詳細規格

### 4.1 Main Menu(主選單)
**目的**:品牌入口與導航樞紐,建立 Synthwave 第一印象。

**功能需求**
1. 選項:`開始遊戲(選曲)`、`譜面工房(Beatmap Studio)`、`設定`、`離開遊戲`。
2. 背景:程式化 Synthwave 場景(透視網格向地平線滾動 + 日落漸層 + 太陽條紋),使用 Shader 實作,禁止使用大型影片檔。
3. 背景音樂:主題曲循環播放,切換場景時音樂交叉淡出(AudioManager 負責)。
4. 鍵盤(方向鍵 + Enter)與滑鼠皆可操作;目前焦點需有霓虹光暈回饋。
5. 版本號顯示於角落;偵測不到 Steam 時顯示「離線模式」徽章。

**驗收標準**
- 1080p/60fps 下背景 Shader GPU 佔用不造成掉幀。
- 全部按鈕可用鍵盤循環聚焦;Enter 觸發與滑鼠點擊行為一致。

---

### 4.2 Song Select(選曲頁面)
**功能需求**
1. 左側:可捲動歌曲清單(封面縮圖 + 曲名 + 藝術家 + BPM);支援方向鍵導航與滑鼠滾輪。
2. 右側:選中歌曲詳情 — 大封面、難度清單(含難度等級)、個人最佳成績(分數 / 準確率 / 最大連擊 / 評級)。
3. 停留於歌曲 0.4 秒後自動播放預覽段(`preview_start_sec` 起,淡入淡出)。
4. 資料來源:`SongLibrary` 合併「本地曲庫」與「Workshop 訂閱曲目」,Workshop 曲目附徽章。
5. 排序:曲名 / 藝術家 / BPM / 難度;搜尋框即時過濾。
6. 對任一譜面提供右鍵/按鍵選單:`遊玩`、`在編輯器中開啟`、`刪除(僅本地)`。
7. 成績儲存於 `user://scores.json`,以 `chart_id` 為鍵。

**驗收標準**
- 200 首歌曲時清單捲動維持 60fps(需虛擬化清單或分頁載入封面)。
- 損壞的 song.json / 譜面顯示錯誤標示且不可進入。

---

### 4.3 Gameplay(主遊戲 — 6K 下落式)
**畫面佈局**
- 中央 6 條垂直軌道,note 由上往下落至底部**判定線**;判定線上方有 6 個接收器(receptor)。
- 左側:分數、連擊數(combo);右側:即時準確率;頂部:歌曲進度條;判定文字(PERFECT 等)顯示於軌道中央偏上。
- 背景:低干擾版 Synthwave 網格,note 與判定特效為視覺主角。

**預設鍵位(由左至右)**:`S, D, F, J, K, L`,自 `SettingsManager` 讀取,禁止硬編碼。

**判定窗(以 |Δt| = |按鍵時間 − note 時間| 計)**
| 判定 | 窗口 | 分數權重 | 準確率權重 |
|---|---|---|---|
| PERFECT | ≤ 30 ms | 1.0 | 100% |
| GREAT | ≤ 60 ms | 0.7 | 80% |
| GOOD | ≤ 100 ms | 0.4 | 50% |
| MISS | > 100 ms 或未按 | 0 | 0% |
- 早按超出 GOOD 窗(−100ms ~ −150ms)判 MISS 並消耗該 note;超出 −150ms 不消耗。
- 分數:總分上限 1,000,000,平均分配至所有 note 後乘以判定權重(與 combo 無關,combo 僅作展示與評級參考)。
- 評級:SS ≥ 99%、S ≥ 95%、A ≥ 90%、B ≥ 80%、C ≥ 70%、D < 70%。

**核心機制需求**
1. Note 生成:依 `scroll_speed` 與「抵達判定線時間 = note.time_sec」反推每幀 Y 座標(以 Conductor 時間驅動位置,**不使用物理引擎**)。
2. 每軌道同一時間僅判定「最接近判定線且未被消耗」的 note。
3. Hold note(Phase 2):頭部按下判定 + 持續按住檢查 + 尾部釋放判定。
4. 打擊回饋:receptor 閃光、粒子爆裂(霓虹色)、可開關的打擊音(hitsound)。
5. 暫停選單(Esc):繼續(含 3 秒倒數恢復)/ 重試 / 返回選曲;暫停時音樂暫停且時間軸凍結。
6. 歌曲結束 → Results 場景:分數、準確率、最大 combo、各判定數量、評級、是否刷新紀錄;`重試` / `返回選曲`。
7. 全程以 `time_sec` 驅動,遊戲在 40fps 低幀率下判定準確度不得劣化(判定與渲染解耦)。

**驗收標準**
- 以固定 BPM 測試譜 + 模擬完美輸入(自動打歌模式,開發用)可得 100% PERFECT。
- 需內建 `autoplay` 除錯開關供回歸測試。

---

### 4.4 Settings(設定頁)
分頁:`鍵位設定`、`延遲校正`、`遊戲`、`音訊`、`顯示`。

#### 4.4.1 鍵位設定(Key Mapping)
1. 顯示 6 條軌道示意圖與目前綁定鍵;點選任一軌道進入「等待輸入」狀態,按下任意鍵完成重綁。
2. 使用 **physical keycode**(`InputEventKey.physical_keycode`)以支援不同鍵盤佈局。
3. 衝突處理:綁定已被其他軌道使用的鍵 → 提示並自動交換或拒絕(擇一,PRD 需定案;建議自動交換)。
4. `恢復預設` 按鈕(S D F J K L);Esc / 保留系統鍵不可綁定。
5. 變更即時寫入 settings.cfg 並更新 InputMap(runtime `InputMap.action_event_erase/add`)。

#### 4.4.2 輸入延遲校正(Input Latency Calibration)
**流程(精靈式 Wizard)**
1. **音訊校正**:播放 120 BPM 節拍器(每拍有視覺脈衝 + 節拍音),使用者跟隨節拍按任意軌道鍵 ≥ 16 次;系統計算「按鍵時間 − 最近節拍時間」的**中位數**作為 `input_offset_sec`(中位數抗離群值)。
2. 即時顯示每次偏差的散點條(早/晚視覺化)與目前平均值。
3. 完成後顯示建議值,使用者可 `套用` / `重測` / `手動微調`(±1ms 步進滑桿,範圍 ±150ms)。
4. 額外提供 `audio_offset_sec` 手動滑桿(全域聽感偏移),並提供「測試遊玩」小節驗證手感。
5. 校正值寫入 settings.cfg,Gameplay 與 ChartEditor 預覽必須套用。

**驗收標準**:同一裝置重複校正三次,結果標準差 ≤ 8ms。

#### 4.4.3 其他
- 遊戲:下落速度(1.0–20.0)、判定文字顯示開關、背景亮度。
- 音訊:音樂/音效音量、hitsound 開關。
- 顯示:全螢幕、VSync、FPS 顯示。

---

### 4.5 Auto-Beatmapping(全自動製譜工具)★ 核心賣點

#### 4.5.1 使用者流程
```
BeatmapStudio 首頁
 → [選擇音訊檔](系統檔案對話框,支援 .ogg/.mp3/.wav)
 → 填寫曲名/藝術家(可自動從檔名/標籤帶入)+ 選擇目標難度(Easy/Normal/Hard/Expert)
 → 按下「一鍵製譜」
 → 顯示分析進度(解碼 → BPM 偵測 → Onset 偵測 → 生成 note)
 → 自動載入 ChartEditor,譜面基底已就緒,音訊已就位
```
- 音訊檔複製並轉檔至 `user://songs/<song_id>/audio.ogg`(轉檔失敗需明確報錯)。
- 分析必須於**背景執行緒(Thread/WorkerThreadPool)**執行,UI 顯示進度且可取消。

#### 4.5.2 分析管線(Pipeline)技術規格
1. **解碼**:將音訊解為 mono PCM(取樣率 44.1kHz)。
2. **STFT / 頻譜通量(Spectral Flux)Onset 偵測**:
   - 視窗 1024 samples、hop 512、Hann window。
   - 對每幀計算正向頻譜通量,經自適應閾值(移動中位數 × 係數)取峰值 → onset 時間列表。
   - 分低頻(<200Hz,鼓/貝斯)與中高頻兩個頻帶各自偵測,供軌道分配參考。
3. **BPM 偵測**:對 onset 強度包絡做自相關(60–200 BPM 範圍),取最強週期;輸出 BPM + 第一拍偏移(downbeat offset)。允許使用者在編輯器中修正 BPM/offset 並提供 tap-tempo 工具。
4. **Note 量化與生成**:
   - 將 onset 對齊至最近的節拍細分(依難度:Easy=1/1 與 1/2、Normal=1/2 與 1/4、Hard=1/4 與 1/8、Expert=1/8 與 1/16),偏差 > 40ms 的 onset 依難度決定捨棄或保留原始時間。
   - **密度控制**:依難度限制每秒 note 上限(Easy≈1.5、Normal≈3、Hard≈5、Expert≈8)與最小間隔;強度較弱的 onset 優先剔除。
   - **軌道分配演算法**:低頻 onset 偏向外側軌(0,5 / 1,4),中高頻偏向內側;避免同一軌連續間隔 < 該難度最小值;強 onset(能量前 15%)可生成 2-note 和弦(Hard 以上可 3-note);左右手(0-2 / 3-5)交替權重確保雙手負擔平衡;加入以 song_id 為 seed 的偽隨機擾動使結果可重現。
   - **Hold 生成(Phase 2)**:偵測持續能量段(如長音合成器)生成 hold。
5. **輸出**:標準 `*.chart.json` + `bpm_events`,`creator = "AutoMapper v1"`。

#### 4.5.3 實作選型(下游 Agent 需在 Phase 5 開頭做技術驗證 Spike)
- **方案 A(建議)**:GDExtension(Rust 或 C++)實作 FFT + onset + BPM,效能佳(3 分鐘歌曲分析 < 5 秒)。
- **方案 B**:純 GDScript + Godot 內建 FFT 輔助,零外部依賴但速度慢(可接受 < 30 秒則採用)。
- Spike 驗收:對 3 首不同風格測試曲,BPM 偵測誤差 ≤ ±1 BPM(或整數倍/半拍關係),onset 召回率主觀聽感達「大部分重音有 note」。

**驗收標準**
- 任意 2–5 分鐘音訊可在無人工介入下產出可遊玩譜面並直接進入編輯器。
- 相同輸入 + 相同難度 → 產出譜面完全一致(可重現性)。
- 生成譜面直接遊玩不得出現「不可能按法」(同軌 < 80ms 連打於 Easy/Normal、> 3 鍵同時等)。

---

### 4.6 Chart Editor(可視化譜面編輯器)
**定位**:AutoMapper 的後續編輯站,也可獨立編輯任何本地譜面。

**畫面佈局**
- 中央:垂直時間軸 + 6 軌道格線(節拍線粗、細分線細),note 以霓虹方塊呈現;目前播放位置線固定於畫面下方 1/3。
- 左側面板:BPM / offset 設定、細分選擇(1/1、1/2、1/3、1/4、1/6、1/8、1/16)、工具(放置/選取/刪除/Hold)。
- 底部:波形縮覽圖(整曲)+ 播放控制(播放/暫停、播放速度 0.5x/0.75x/1.0x)。
- 頂部:儲存、測試遊玩、note 總數、預估難度、`完成並發佈` 按鈕。

**功能需求**
1. 導航:滾輪/方向鍵依細分步進捲動;Home/End 跳至頭尾;點擊波形跳轉;Space 播放/暫停。
2. 編輯:左鍵於格點放置 tap、拖曳產生 hold、右鍵刪除;框選多顆 note 後可整體移動/刪除/左右鏡像;Ctrl+C/V 複製貼上(以游標時間為錨)。
3. Undo/Redo(Ctrl+Z / Ctrl+Shift+Z),至少 100 步,涵蓋所有編輯操作。
4. 播放時 note 經過播放線發出對應 hitsound(輔助對拍);可開關。
5. `測試遊玩`:從目前位置以完整判定邏輯試玩,Esc 返回編輯器原位置。
6. 自動儲存草稿(每 60 秒 + 重大操作後)至 `charts/_draft_*.json`;異常關閉可還原。
7. BPM 修正工具:tap-tempo、offset 微調(±1ms),調整後格線與既有 note 對齊方式需明確(note 保持絕對時間,僅格線移動)。

**「完成」流程(對話框)**
- 選項一:`加入本地曲庫` → 命名難度 → 寫入正式 chart.json → SongLibrary 重新索引 → 選曲頁立即可見。
- 選項二:`分享至 Steam 工作坊` → 進入 4.7 上傳流程(上傳前必先存入本地)。
- 檢核:譜面為空、BPM 未確認、未通過基本合法性檢查(重疊 note、越界 lane)時阻止發佈並列出問題。

**驗收標準**
- 3000 顆 note 的譜面下編輯與捲動維持 60fps。
- Undo/Redo 對任意操作序列可完整還原。

---

### 4.7 Steam Workshop 整合
**技術**:GodotSteam → ISteamUGC。

**上傳流程(由 ChartEditor「分享」觸發)**
1. 檢查 Steam 初始化成功,否則提示「需在 Steam 環境下執行」。
2. 打包內容資料夾:song.json + audio.ogg + cover.png + 該譜面 chart.json。
3. `createItem` → `submitItemUpdate`(設定標題 = 曲名 [難度]、描述、預覽圖 = cover、tags:難度分級 + "6K")。
4. 顯示上傳進度;成功後回寫 `workshop_id` 至 song.json,並提供「在 Steam 中檢視」按鈕(開啟 overlay)。
5. 更新既有作品:偵測到 workshop_id 時改走 update 流程。
6. **法律聲明**:上傳前必須顯示版權確認勾選框(使用者聲明擁有音訊分享權利),未勾選不得上傳。

**訂閱同步(SongLibrary 啟動時)**
- 列舉已訂閱項目 → 對新項目下載/定位安裝資料夾 → 驗證 schema → 併入曲庫(標記 source=workshop,唯讀)。
- 已取消訂閱項目自動自曲庫移除。

**驗收標準**
- 上傳 → 另一帳號訂閱 → 出現於選曲頁並可正常遊玩,全流程無需手動搬檔。
- 無 Steam 環境下,所有 Workshop 入口灰化並提示,其餘功能不受影響。

---

## 5. Synthwave 視覺風格指南(全模組共用)

> **重要**:本章為 Phase 9「UI/美術(人工執行)」的設計基準。AI 開發階段(Phase 0–8)**僅以灰盒(Greybox)UI + 本章色彩常數的簡易版**實作,重點在功能、佈局與可用性正確;精緻視覺一律留待人工階段完成(詳見第 8 章)。

### 5.1 色彩系統(定義為全域 Theme 常數)
| 用途 | 色碼 |
|---|---|
| 背景深色 | `#0d0221`(深紫黑) |
| 主霓虹粉 | `#ff2a6d` |
| 主霓虹青 | `#05d9e8` |
| 輔助紫 | `#a239ca` |
| 高亮黃(判定 PERFECT) | `#f9f871` |
| 網格線 | `#7b2fbf`(帶發光) |
| 日落漸層 | `#ff2a6d → #ff9e00` |

### 5.2 視覺元素規範
- **字體**:標題用 80s 風格斜體無襯線(需確認授權,建議 Google Fonts 之 Orbitron / Monoton 類),內文用高可讀性無襯線。
- **發光**:統一使用 WorldEnvironment Glow 或 2D 後製 shader,禁止每個節點各自實作發光貼圖。
- **CRT 效果**(可於顯示設定關閉):掃描線 + 輕微色差 + 邊角暗角,全螢幕 post-process shader。
- **Note 外觀**:6 軌配色建議 `青-粉-紫-紫-粉-青` 對稱;PERFECT 打擊時爆出同色粒子。
- 所有 UI 動畫使用 Tween,標準時長 0.15–0.3s,easing 統一 `TRANS_CUBIC / EASE_OUT`。

---

## 6. 專案檔案結構(Godot 專案)
```
res://
├── project.godot
├── autoload/            # 六大單例 .gd
├── scenes/
│   ├── boot/  main_menu/  song_select/  gameplay/
│   ├── results/  settings/  beatmap_studio/  chart_editor/
│   └── common/          # 共用 UI 元件(霓虹按鈕、對話框、轉場)
├── scripts/
│   ├── core/            # conductor.gd, judgement.gd, score.gd, chart_loader.gd
│   ├── automapper/      # audio_decoder, onset_detector, bpm_detector, note_generator
│   └── steam/           # workshop_uploader.gd, workshop_sync.gd
├── shaders/             # synthwave_grid, crt, glow, sun
├── assets/              # fonts / sfx / textures / theme.tres
└── addons/              # godotsteam, (可選) 音訊分析 GDExtension
```

---

## 7. 開發階段規劃(Milestones)

> 下游 Agent 應為每個 Phase 產出一份獨立 PRD,並依序執行;每個 Phase 結束必須通過該階段驗收標準後才可進入下一階段。

| Phase | 名稱 | 內容 | 關鍵交付物 / 驗收 |
|---|---|---|---|
| **0** | 專案骨架 | 建立 Godot 專案、6 大 Autoload 空殼、場景切換框架、Git 初始化、全域 Theme 與色彩常數 | 專案可執行,場景可依狀態機切換,無報錯 |
| **1** | 時間核心 + 資料層 | Conductor、chart/song JSON 讀寫與驗證、SettingsManager 完整讀寫、測試譜面手工製作 1 份 | Conductor 漂移測試通過;損壞檔案容錯 |
| **2** | Gameplay MVP | 6K 下落、tap 判定、分數/combo/準確率、Results、autoplay 除錯模式、暫停 | 測試譜 autoplay 100% PERFECT;手動遊玩體感正確 |
| **3** | 選曲 + 主選單 | SongSelect(清單/詳情/預覽/成績)、MainMenu、Synthwave 背景 shader、成績持久化 | 完整遊戲循環:選單→選曲→遊玩→結算→選曲 |
| **4** | 設定系統 | 鍵位重綁、延遲校正 Wizard、其餘設定分頁 | 校正重現性 ≤ 8ms;改鍵即時生效於遊玩 |
| **5** | AutoMapper | 技術 Spike(選型 A/B)→ 解碼/onset/BPM/note 生成管線 → BeatmapStudio 匯入流程 | 一鍵產出可玩譜面並自動進入編輯器;可重現性 |
| **6** | Chart Editor | 時間軸編輯器全功能、測試遊玩、草稿自動儲存、加入本地曲庫流程 | 4.6 全部驗收標準 |
| **7** | Steam Workshop | GodotSteam 整合、上傳/更新、訂閱同步、離線降級 | 跨帳號端到端流程通過 |
| **8** | 系統打磨與測試收斂 | Hold note、音效、效能優化、補齊自動化測試,全功能回歸 | **全部自動化測試綠燈 + 各 Phase 驗收標準逐條重驗通過**(此為進入人工美術階段的硬性閘門) |
| **9** | UI/美術製作 ★人工執行 | 由人類美術/開發者於 Godot 編輯器內進行:正式 Theme、Shader 特效、字體、粒子、動畫、音效替換(詳見第 8 章) | 視覺符合第 5 章風格指南;替換後回歸測試仍全綠 |
| **10** | 發佈 | 打包匯出、Steam 商店頁素材、最終 QA | 60fps 穩定;完整 QA 清單通過 |

**依賴關係**:2 依賴 1;3 依賴 2;4 依賴 2;5 依賴 1(可與 3/4 平行);6 依賴 2+5;7 依賴 6;8 收斂全部;**9 必須在 8 的所有測試通過後才開始**;10 收尾。

**Phase 0–8 的 UI 建置約束(灰盒原則,下游 Agent 必須遵守)**
1. 所有 UI 一律使用 Godot Control 節點 + 全域 `theme.tres` 驅動外觀,**禁止**在腳本或場景中寫死顏色、字體、尺寸(集中於 Theme 與 `constants.gd`)。
2. 視覺元素(背景、特效、粒子)必須封裝為獨立子場景(如 `BackgroundLayer.tscn`、`HitEffect.tscn`),與遊戲邏輯零耦合,人工階段可整顆替換而不動任何 .gd 邏輯。
3. 佈局使用 Container 系統(VBox/HBox/Margin/Anchor),確保人工調整風格時不需重排結構。
4. 每個場景需在 README 標註「可替換視覺節點清單」,作為 Phase 9 的交接文件。

---

## 8. UI/美術工作階段(Phase 9,人工執行)

> 本階段**由人類**在 Godot 編輯器中操作完成,不由 AI Agent 執行。AI Agent 在此階段的角色僅限於:應人類要求提供 Shader 範例程式碼、回答技術問題、以及在美術替換後重跑回歸測試。

### 8.1 啟動前置條件(硬性閘門)
- Phase 8 全部自動化測試綠燈,且 Phase 0–7 各驗收標準逐條重驗通過。
- 每個場景的「可替換視覺節點清單」交接文件已齊備。
- 全案無寫死視覺參數(可以全域搜尋色碼/字體字串驗證)。

### 8.2 工作範圍(依畫面拆分,可獨立進行)
| 工作包 | 內容 |
|---|---|
| 全域 Theme | 正式字體(確認授權)、按鈕/面板/滑桿/清單 StyleBox、焦點光暈 |
| 主選單 | Synthwave 網格 + 日落 Shader 正式版、Logo、選單進出場動畫 |
| 選曲頁 | 封面框、清單項目樣式、詳情面板、預覽播放視覺回饋 |
| 遊玩畫面 | Note 貼圖/發光、receptor、判定文字動畫、打擊粒子、combo 動效、低干擾背景 |
| 結算畫面 | 評級揭示動畫、分數滾動、新紀錄特效 |
| 設定/校正 | 校正散點視覺化美化、鍵位示意圖 |
| 譜面工房/編輯器 | 工具列圖示、波形配色、格線層次 |
| 全域後製 | CRT 掃描線/色差 Shader(可關閉)、轉場動畫 |
| 音訊 | 正式 hitsound、UI 音效、主選單主題曲 |

### 8.3 工作規則
1. 只替換視覺子場景、Theme、Shader、貼圖與音效資源;**不得**修改 core/、automapper/、steam/ 目錄下任何邏輯腳本。若視覺需求必須動到邏輯,回到 AI 工作流以正規 Phase 變更處理。
2. 每完成一個工作包即重跑回歸測試(autoplay 測試譜、Conductor 漂移測試、編輯器 3000-note 效能測試),確保美術不破壞功能與效能(1080p/60fps)。
3. 所有新增素材需記錄來源與授權於 `assets/LICENSES.md`。
4. 效能預算:單一畫面 draw call 與 GPU 時間需在 Phase 8 基準的 +30% 以內,超出需優化(貼圖圖集、粒子上限)。

### 8.4 驗收標準
- 全部畫面符合第 5 章風格指南,並經人類主觀驗收。
- 回歸測試全綠;1080p 全程 60fps。
- 灰盒佔位資源已全數移除或標記棄用。

---

## 9. 風險與技術難點(PRD 需附對策)

| 風險 | 等級 | 對策 |
|---|---|---|
| 音訊延遲導致判定不準 | 高 | Conductor 統一時間源 + 雙偏移校正;Phase 1 即建立自動化漂移測試 |
| GDScript 音訊分析太慢 | 高 | Phase 5 先做 Spike 決定 GDExtension;分析一律背景執行緒 |
| AutoMapper 譜面品質不佳 | 中 | 密度/軌道分配規則可調參;以 5 首多風格曲目建立主觀評測清單迭代 |
| MP3 解碼與版權音訊上傳 | 中 | 匯入即轉 ogg;Workshop 上傳強制版權聲明勾選 |
| GodotSteam 版本相容 | 中 | 鎖定 Godot 與 GodotSteam 版本組合;SteamManager 全面 null-safe 降級 |
| 編輯器大譜面效能 | 中 | 只渲染可視範圍 note(虛擬化);波形預先降採樣快取 |
| 人工美術替換破壞既有功能 | 中 | 灰盒原則(視覺與邏輯零耦合)+ 每個美術工作包完成後重跑回歸測試(第 8.3 節) |

---

## 10. 給下游 AI Agent 的 PRD 轉換指引

1. **拆分原則**:以第 7 章的 Phase 為單位各產出一份 PRD(**Phase 9 為人工執行,不產出 AI 執行用 PRD**,改為依第 8 章產出一份「美術交接文件 + 可替換視覺節點清單」);每份 PRD 必含:目標、範圍(In/Out of Scope)、依賴、詳細功能需求(引用本文件章節編號)、資料契約(引用第 3 章)、驗收標準(可測試化)、測試計畫。
1a. **灰盒原則**:所有 AI 階段 PRD 的 UI 需求一律標記為 Greybox,並複述第 7 章的四條 UI 建置約束;PRD 中不得出現要求 AI 產出精緻美術的條目。
2. **資料契約優先**:第 3 章 JSON schema 為跨模組契約,任何變更需同步更新所有 PRD 並提升 `schema_version`。
3. **命名與程式規範**:遵循 1.3 節;所有魔術數字(判定窗、密度上限、色碼)集中於 `scripts/core/constants.gd` 與 `theme.tres`。
4. **每個 Phase 的 Definition of Done**:功能完成 + 透過 Godot MCP 執行無錯誤 + 本文件對應驗收標準逐條通過 + 更新 README 的模組說明。
5. **不確定事項需回報決策**(而非自行假設):鍵位衝突處理方式(4.4.1 第 3 點)、Hold note 是否納入 v1、難度等級數值公式、遊戲正式名稱。
6. **測試資產**:Phase 1 需準備 3 個測試音檔(固定 120 BPM 節拍器、一首慢歌、一首快歌)與對應手工譜面,置於 `res://tests/assets/`,後續所有 Phase 回歸測試共用。

---

## 11. 名詞表
| 術語 | 定義 |
|---|---|
| Note | 需要玩家按擊的音符物件 |
| Lane / 軌道 | 6 條垂直下落通道(0–5,左至右) |
| 判定線 | note 應被按擊的水平基準線 |
| Conductor | 提供全專案唯一歌曲時間的模組 |
| Onset | 音訊中能量突增點(通常為鼓點/重音) |
| Chart / 譜面 | 一首歌在特定難度下的 note 序列 |
| VSRG | Vertical Scrolling Rhythm Game |

---
*文件版本 v1.1 — 2026-07-04(新增人工 UI/美術階段與灰盒原則)。本文件為規劃基準,實作細節以各 Phase PRD 為準,衝突時回報人類決策。*
