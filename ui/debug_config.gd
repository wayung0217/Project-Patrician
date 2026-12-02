class_name DebugConfig
extends RefCounted
## WP-61／D-90(g)(h): UI-only debug layout／timing constants (not game economy values).
## Named constants in ui/ are allowed for pixels, font sizes, and debug clock speed.


## D-155 ⑧: debug speed settings; formal PRM pending the formal UI.
const UI_17_107_FLAG: String = "EX_17_107_UI"
const NORMAL_DAY_MSEC: int = 12000
const FAST_DAY_MSEC: int = 4000
const FASTEST_DAY_MSEC: int = 2000
const MSEC_PER_SECOND: float = 1000.0
const SECONDS_PER_GAME_DAY: float = 1.0

## Sea chart layout (pixels).
const MAP_WIDTH: int = 520
const MAP_HEIGHT: int = 640
const MAP_PAD: int = 24
const NODE_RADIUS_PORT: float = 7.0
const NODE_RADIUS_JUNCTION: float = 4.0
const LANE_WIDTH: float = 1.0
const SELECTED_RING: float = 3.0

## Panel／font layout.
const FONT_SIZE_BODY: int = 14
const FONT_SIZE_TITLE: int = 16
const PANEL_MIN_WIDTH: int = 360
const TRADE_HISTORY_MIN_HEIGHT: int = 96
const MESSAGE_MAX_LINES: int = 200

## Market table column widths (approx chars; Tree uses expand).
const MARKET_ROW_MIN_HEIGHT: int = 22
