# common/ 共用 UI 元件

存放跨場景共用的視覺/轉場元件(SSOT §6)。P0 目前僅有 `SceneTransition`;霓虹按鈕、
對話框等共用元件將於後續 Phase 依需求加入。

## 可替換視覺節點清單(Phase 9 交接)

| 場景 | 節點路徑 | 目前內容 | Phase 9 替換方向 |
|---|---|---|---|
| `SceneTransition.tscn` | `ColorRect` | 純色淡入淡出遮罩(`Constants.COLOR_BG_DARK`) | 可替換為霓虹掃描線轉場等特效,只要維持 `fade_out()` / `fade_in()` 介面不變 |

## 約束

- `scene_transition.gd` 僅提供 `fade_out()` / `fade_in()` 兩個非同步方法給 `GameManager`
  呼叫,轉場視覺可整顆替換而不影響 `GameManager` 邏輯。
- Tween 標準時長 0.15–0.3s、`TRANS_CUBIC` / `EASE_OUT`(§5.2),數值集中於 `constants.gd`。
