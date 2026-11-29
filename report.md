report.md
# 17-96 Lane K DATA-PARITY report

ASOF_HKT=2026-11-29 13:34:43 Asia/Hong_Kong  
main tip claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — **actual** `25a398492fa568a223fb4802adbb4f15bc40bcbb` (match=yes)  
ONELINE=`25a3984 Merge pull request #106 from wayung0217/perf-afford-1788`  
origin/main=`e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` (ahead of PIN by 1; list-only, not merged)  
docs/spec B9 at PIN=v6.99.293 tree `cb4e2c04da3db42696644474f6c0d27c6b862c22`  
docs/spec B9 at tip=v6.99.350 commit `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` tree `b79ca4bde66e53b6a63bb9432ab23244e24196ce`  
Bounds: no code change / no PR / no merge / no sim / facts only (L-甲). Did not touch 17-94/17-95.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
ORIGIN_MAIN=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
B9_PIN=v6.99.293
B9_TIP=v6.99.350
```

## git log PIN..origin/main (list only)

```
e3f84aa 20261129 - 09:21 - docs
```

## Delivered

- k-files.txt — K0 all docs/spec CSV inventory
- k-import-diff.txt — K1 csv_import reimport vs PIN data/
- k-prm-diff.csv (+ k-prm-diff-1.csv / k-prm-diff-2.csv split) — K2 PRM diffs
- k-unparsed.txt — K2 draft parse dump
- k-ref-check.txt — K3 cross-refs
- k-distance.csv — K4 shortest paths (SeaLanes Dijkstra mirror)
- lane.txt / report.md / orphan_* / ls-tree.txt / FILES_TOTAL.txt

## Counts (facts)

| Item | Value |
|------|------:|
| docs/spec CSV_COUNT | 28 |
| IMPORTABLE_COUNT | 17
11 |
| TRES_CONTENT_DIFF_COUNT | 0 |
| K2 DIFF_ROW_COUNT | 310 |
| K3 FAIL_COUNT | 0 |
| K4 port pairs | 256 (16×16); unreachable directed=0 |

### Known old values (must appear — present in k-prm-diff-*)

| Key | scenario_old | draft |
|-----|--------------|-------|
| ZONE_POP_MIN | [2500,4500,6500,8500] | L91 [0,1500,2000,3000,4000] |
| ZONE_OPEN_COST_LI | [2000000,4000000,6000000,8000000] | L71 old + L92 [0,5000000,10000000,20000000,40000000] |
| PUBLIC_DELAY_TICKS | 0 | L90 24 |

params.json: all three keys 缺 (not in formal 26-key params).

## S9a A 基線

- Lane: K DATA-PARITY（orphan only）
- Product HEAD read: `25a398492fa568a223fb4802adbb4f15bc40bcbb`（read-only；no product branch）
- Base: pinned 25a3984
- docs/spec importable tables: identical at tip vs PIN (only narrative CSVs differ)
- 本線未跑模擬／未改產品碼；K1 於 PIN worktree 暫存執行 godot step0 後對照 baseline，worktree 不推送

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| 項 | 產出 |
|----|------|
| K0 | k-files.txt |
| K1 | k-import-diff.txt |
| K2 | k-prm-diff*.csv + k-unparsed.txt |
| K3 | k-ref-check.txt |
| K4 | k-distance.csv |

## S9a D–G

無產品碼／無測試／無信號變更。

## S9a H 偏離與缺口

- k-prm-diff 單檔 >40KB → 拆 k-prm-diff-1.csv／k-prm-diff-2.csv；索引見 k-prm-diff.csv
- K1：Godot 首次 `--quit-after 1` 曾掛起；改 `--import` 後 step0_csv_import_all 成功（CSV_IMPORT_ALL ok=true）
- tax_rates.csv 尾空白列於 xref 時略過（非資料列）

## S9a I 失敗執行

無（K1 初次 godot 掛起已中止；重跑成功）。

---

## Orphan (S9d)

- Branch: `review/overnight-17-96-K`
- Full SHA (orphan_sha.txt): `4b64e053d9e5c3f7443d8865a3dc0875d441db7f`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-96-K

## 執行者觀察

（無數字結論）K2 顯示情境檔仍帶舊 ZONE_*／PUBLIC_DELAY，與 draft 新試驗值並列；正式 params.json 不含這三鍵。
