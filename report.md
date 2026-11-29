# 17-96 Lane F FIX-TD04 report

ASOF_HKT=2026-11-29 13:43:21 Asia/Hong_Kong  
Bounds: open PR **no merge** (C-15 Owner). Facts only. B-10: did not touch 17-94/17-95.  
PIN claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — used as product base; origin/main tip `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` (log 25a3984..origin/main = `e3f84aa 20261129 - 09:21 - docs`); not merged forward into product beyond pin equality of csv_import.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_HEAD=df93b8c58aa23821a2d8e626287ce487f0f958a1
ORIGIN_MAIN=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
CSV_IMPORT_PIN_EQ_MAIN=yes
MERGED_FORWARD=no
```

## Delivered

- report.md / lane.txt / f-grep.txt / f-diff.txt / f-tests.txt / f-ci.txt / f-equal.txt
- orphan_sha.txt / orphan_tip.txt / orphan_push.log / ls-tree.txt / FILES_TOTAL.txt

## Product

- Branch: `fix-td04-1796-f` @ `df93b8c58aa23821a2d8e626287ce487f0f958a1` — **KEEP**
- PR: https://github.com/wayung0217/Project-Patrician/pull/110 — OPEN; **not merged**
- Title contains 「17-96 F」「TD-04」
- Workflow on PR branch: no (`git diff --name-only origin/main...HEAD` has no `.github/workflows`)

## F1–F4 facts

| step | fact |
|------|------|
| F1 | f-grep.txt; AUTHORIZED_TO_FIX_COUNT=37 bare int(row[…])/int(row.get(…)); ALREADY_EXPECT_INT=9; NOT=other modules + D-40a helpers |
| F3 | tests/unit/test_csv_import_td04.gd — 23 funcs named test_17_96_F_TD04_* (C-13／D-60e); f-tests.txt |
| F4 | f-equal.txt: DIFF_CSV_IMPORT_PIN_VS_MAIN_BYTES=0 EQUAL=yes |
| CI | f-ci.txt: run 46228980277 success; jobs 7 success + 3 skipped + 0 failed |

## Change scope

- `tools/csv_import.gd`: bare int(row) → `_row_int`/`_row_int_write` → `_expect_int`; helpers added after `_expect_int`.
- `tests/unit/test_csv_import_td04.gd` (+ .uid)
- D-40a `parse_scaled_decimal` / `_decimal_places_from_scale` / `_is_decimal_text`: untouched
- No new ERR- codes
- No docs/spec edit

## S9a A 基線

- Lane: F FIX-TD04（L-乙 PR）
- Product HEAD: `df93b8c58aa23821a2d8e626287ce487f0f958a1` on `fix-td04-1796-f`
- Base pin: `25a398492fa568a223fb4802adbb4f15bc40bcbb`
- origin/main at report: `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320`

## S9a B 變更清單

See f-diff.txt (csv_import.gd + test_csv_import_td04.gd).

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| TD-04／D-43b | 舊路徑 int(row)→_expect_int | 37 sites fixed |
| D-40a | parse_scaled_decimal untouched | yes |
| C-13／D-60e | 新測名含 WP／編號＋依據註解 | 17_96_F＋TD04 |
| C-15 | CI 綠後只回報等 Owner | PR #110 OPEN no merge |

## S9a D–G

- Public csv_import batch APIs unchanged; private helpers `_row_int`/`_row_int_write` added.
- No ERR- added.
- CI green (see f-ci.txt).
- REMOVED_NAMES=無; ADDED_THIS_PR=23× test_17_96_F_TD04_*.

## S9a H 偏離與缺口

- opening_population collect: removed `get(..., -1)` default on poor/citizen/rich (aligned D-40b no get-default); missing field now errors via `_row_int`.
- CI notification said 10 checks success; job breakdown 7 success + 3 skipped (N-21 style: distinguish skipped).

## Opinion (unnumbered)

Owner can merge when ready; branch kept per brief.
