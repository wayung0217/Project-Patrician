---
cursor:
  subagentId: "bc-dadd52c6-6943-5f37-b482-2e9f85656e80"
---

# 17-94 Lane X A1-IMPL report（L-丙）

ASOF_HKT=2026-11-29 Asia/Hong_Kong  
Bounds: PR open no merge; no force-push; facts only; CSV-free brief.  
Pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. Product PR branch `a1-explore-1794-x`. Temp sim `a1-sim-1794-x` (delete after pack).

## Delivered

- `report.md` `lane.txt` `x-diff.txt` `x-tests.txt` `x-ci.txt` `x-vs-17-92.txt` `x-runs.txt` `x-ports-by-season.txt` `x-baselines-x5.txt` `x-scans-e.txt` `x-branches.txt` `x-spec-b9.txt` `failed-runs.txt` `verify-branch-deleted.txt` `orphan_*` `ls-tree.txt` `FILES_TOTAL.txt`
- `artifacts/x-d360-s{1,2,3}/` `artifacts/x-d3600-s{1,2,3}/`

## Actions

| what | id | status |
|------|-----|--------|
| PR #108 CI (fail) | [46211370265](https://github.com/wayung0217/Project-Patrician/actions/runs/46211370265) | failure (missing .uid) |
| PR #108 CI (pass) | [46211530120](https://github.com/wayung0217/Project-Patrician/actions/runs/46211530120) | success |
| a1-sim 360+3600×s123 | [46211428089](https://github.com/wayung0217/Project-Patrician/actions/runs/46211428089) | success 6/6 |

## Product PR（不合併）

- Branch `a1-explore-1794-x` @ `e84ba7c3ca061f630ccce7eb14ab32a1731d28fb`
- Base pin `25a3984` (origin/main tip `e3f84aa` docs-only listed, not folded)
- URL https://github.com/wayung0217/Project-Patrician/pull/108
- Title 「17-94 X」「D-150」
- No M1B probes; no workflow on PR branch

## X3

```
X3_ALL_BYTE_IDENTICAL=True
season_ports.csv + trader_summary.csv vs overnight-17-92-P A1 d360 s1/s2/s3
(see x-vs-17-92.txt)
```

## X4 / X5

- a1-sim workflow-only matrix 360×s123 + 3600×s123 timeout 345; command = 17-93 L pattern
- X5 baselines recorded only (no re-run): overnight-17-92-P A0 d360 + overnight-17-93-L d3600 → `x-baselines-x5.txt`

---

## S9a A 基線

| item | value |
|------|-------|
| branch | `a1-explore-1794-x` |
| head SHA | `e84ba7c3ca061f630ccce7eb14ab32a1731d28fb` |
| base SHA | `25a398492fa568a223fb4802adbb4f15bc40bcbb` |
| docs/spec B9 | `v6.99.293` (see `x-spec-b9.txt`) |
| AI_README blob | see `x-spec-b9.txt` |
| main tip listed | `e3f84aa` (docs; not merged) |
| CI TOTAL_PASSING | 626 |
| BASELINE_COUNT | 555 |
| REMOVED_NAMES | 無 |

`git branch -r` snapshot: `x-branches.txt`.

## S9a B 變更清單

`git diff --stat 25a3984..e84ba7c`:

```
 autoload/intel_ledger.gd                   |  32 ++++++
 autoload/trader_registry.gd                | 174 ++++++++++++++++++++++++-----
 tests/unit/test_a1_explore_gap_1794.gd     | 141 +++++++++++++++++++++++
 tests/unit/test_a1_explore_gap_1794.gd.uid |   1 +
 4 files changed, 318 insertions(+), 30 deletions(-)
```

- 產品碼：`autoload/intel_ledger.gd` `autoload/trader_registry.gd`
- 測試與 fixture：`tests/unit/test_a1_explore_gap_1794.gd` (+`.uid`)
- 2.1 目錄外：無（臨時 sim workflow 僅在已刪 `a1-sim-1794-x`，不在 PR）

Full diff: `x-diff.txt`.

## S9a C 規格對照表

| 規格／裁決 | 實作 | 測試 |
|------------|------|------|
| FRM-SYS17-04／D-150 A1 gap(D) | `TraderRegistry._cache_explore_gaps` `gap_of` `_select_dest_by_gap` `_precise_candidates_explore_by_gap`；explore 路徑跳過 TOP_N／`_filter_explore_candidates` | `test_D150_*` (7) |
| gap 唯讀板 | `IntelLedger.origin_report_stats` | `test_D150_origin_report_stats_fresh_and_stale` |
| 無資格待機 | empty coarse → idle | `test_D150_explore_empty_coarse_yields_no_candidate` |
| 無隨機／非探索不變 | A1 path no RNG；`_filter_explore_candidates` retained for non-explore | `test_D150_select_dest_deterministic_no_rng` `test_D150_non_explore_still_has_filter_helper` |
| X3 byte-identical | a1-sim d360 outputs | `x-vs-17-92.txt` PASS |

## S9a D 介面清單

| 變更 | 依據 |
|------|------|
| `IntelLedger.origin_report_stats(port_id, origin) -> Dictionary` 公開唯讀 | D-150／FRM-SYS17-04（gap 需要） |
| `TraderRegistry.gap_of(dest) -> int` 公開唯讀 | D-150 |
| 無新 signal／Autoload／project.godot | — |

## S9a E 自查掃描

原文：`x-scans-e.txt`。

1. 非 0／1 字面量：gap 路徑使用 `Params.get_int(WINDOW)`；測試設 `Clock._tick = 100 * tpd`、ages 10／90（測試意圖）。產品 + 行見掃描檔。
2. 跨模組 `_`：測試存取 `IntelLedger._rec` `TraderRegistry._gap_*` `Clock._tick`（重置／斷言；D-32b）。產品碼無跨模組 `_` 新存取。
3. `int(`：既有／新 gap 路徑對 stats 欄位 `int(...)`（見 diff）。
4. await／Timer／randi／randf／Time.／OS.get_ticks：無。
5. Dictionary 遍歷：ports 收集後 `.sort()`；eligible_seen Dictionary；gap_by_dest 鍵排序。
6. FRM／D-150 註解：新區塊有 `FRM-SYS17-04（D-150）` 註解。

## S9a F 測試名單與計數

- 新增 7：見 `x-tests.txt` ADDED_NAMES
- 刪除：無
- 改內容既有測：無
- TOTAL_PASSING=626；BASELINE=555；REMOVED=無
- CI：46211530120 @ e84ba7c success
- 失敗執行：46211370265 missing .uid → fixed（`failed-runs.txt`）

## S9a G 排程與信號

- `daily_step`：在 `_build_board_cache_day()` 之後、`_pick_explore_traders` 之前新增 `_cache_explore_gaps(day)`（日內快取；不改信號發出時機）。
- 無新 signal；explore 仍 BUY 後 sail。

完整相關 diff 見 `x-diff.txt`（trader_registry 段）。

## S9a H 偏離與缺口

- 無資格目的港：Owner lane-X X2 定義＝待機（已實作）；非自行發明。
- gap 全 0：max-gap 後 min port_id 仍有定義（非缺口）。
- 未定義其他項：無追加發明；未實作 A2。
- origin/main 前進（docs `e3f84aa`）只列出、不併入。
- a1-sim 跑在 `6710d1b`（A1 產品＋workflow；缺 .uid 不影響 sim import）；PR tip `e84ba7c` 含 .uid。
- ★ 不解讀不建議是否合併。

## S9a I 格式／失敗執行

- 失敗執行已列 `failed-runs.txt`。
- 本報告不含合併動作；CI 綠後只回報，等 Owner 批准。
- PR #108 **保持 OPEN — DO NOT MERGE**。

---

## Orphan（S9d）

- Branch: `review/overnight-17-94-X`
- orphan_sha.txt: `bd36a2f66b08ccf4be0a57eff87594c0ea5b5f36`
- branch_tip: `4e0a98267ef7459e2cfeecdbfcc5efb586793c4a`
- FILES_TOTAL=99（= store 檔數）
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-94-X

## Temp branch delete

- `a1-sim-1794-x` deleted after pack; `verify-branch-deleted.txt`（ls-remote empty）
- PR branch `a1-explore-1794-x` @ `e84ba7c` **retained**（PR branches not deleted）
