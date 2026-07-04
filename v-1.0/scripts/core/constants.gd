extends Node
class_name Constants
## 全案魔術數字與色彩常數的唯一來源(SSOT §5.1、§10.3)。
##
## 任何腳本或場景需要顏色、判定窗、密度上限等數值時,一律引用本檔常數,
## 禁止在別處寫死色碼或魔術數字(PRD_P00 AC-0.3 稽核範圍排除本檔與 theme.tres)。

# ---------------------------------------------------------------------------
# §5.1 色彩系統(七色常數)
# ---------------------------------------------------------------------------
const COLOR_BG_DARK: Color = Color("#0d0221")       ## 背景深色(深紫黑)
const COLOR_NEON_PINK: Color = Color("#ff2a6d")     ## 主霓虹粉
const COLOR_NEON_CYAN: Color = Color("#05d9e8")     ## 主霓虹青
const COLOR_ACCENT_PURPLE: Color = Color("#a239ca") ## 輔助紫
const COLOR_HIGHLIGHT_YELLOW: Color = Color("#f9f871") ## 高亮黃(判定 PERFECT)
const COLOR_GRID_LINE: Color = Color("#7b2fbf")     ## 網格線(帶發光)
## 日落漸層:起色與 COLOR_NEON_PINK 相同,終色為橙黃 #ff9e00。
const COLOR_SUNSET_START: Color = COLOR_NEON_PINK
const COLOR_SUNSET_END: Color = Color("#ff9e00")

# ---------------------------------------------------------------------------
# §5.2 轉場動畫規範
# ---------------------------------------------------------------------------
const SCENE_TRANSITION_DURATION_SEC: float = 0.2 ## 0.15–0.3s 區間取中值
const SCENE_TRANSITION_TRANS: Tween.TransitionType = Tween.TRANS_CUBIC
const SCENE_TRANSITION_EASE: Tween.EaseType = Tween.EASE_OUT
