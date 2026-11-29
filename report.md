report.md
# 17-96 Lane L RULES-SCAN report

ASOF_HKT=2026-11-29 13:24:24 Asia/Hong_Kong  
PIN `25a398492fa568a223fb4802adbb4f15bc40bcbb` readonly · main tip `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` · ahead=1 docs-only  
docs/spec 03_Systems @e3f84aa B9=v6.99.350 (pin docs B9=v6.99.293)  
Bounds: mechanical grep only; no judgment/fixes/PR/merge/sim. L6=SKIP. B-10 respected.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
MAIN_TIP=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
MAIN_AHEAD_OF_PIN=1
git log --oneline 25a3984..origin/main:
e3f84aa 20261129 - 09:21 - docs
```

## Delivered

- l-c04.txt / l-c07.txt / l-c08-banned.txt / l-c08-dict-loops.csv
- l-c09.txt / l-c09-listed.txt / l-c10.txt
- l-errcodes.csv / l-errcodes-runtime.csv
- l-summary.txt / l-method.txt / lane.txt / report.md
- orphan_sha.txt / orphan_push.log / ls-tree.txt

## Counts (facts)

| Scan | counted (autoload/core/sim) | listed (tools/ui) |
|------|----------------------------:|------------------:|
| L1 C-04 | 3 | 5 |
| L2 C-07 | 5 | 78 |
| L3 C-08 banned | 8 | 0 |
| L3 C-08 dict-loops rows | 40 | 2 |
| L4 C-09 | 334 | 127 |
| L5 C-10 | 60 | 2 |

L7 vs 03_Systems: spec_ids=183 code_ids=119 both=90 only_spec=93 only_code=29

### L7 runtime ERR/WRN token counts (sim_runner.log)

| pack | run | log_exists | code | count | log_bytes |
|------|-----|------------|------|------:|----------:|
| 17-93-L | d3600-s1 | 1 | (none) | 0 | 122219 |
| 17-93-L | d3600-s2 | 1 | (none) | 0 | 122219 |
| 17-93-L | d3600-s3 | 1 | (none) | 0 | 122219 |
| 17-92-P | A0_d360_s1 | 1 | (none) | 0 | 32326 |
| 17-92-P | A0_d360_s2 | 1 | (none) | 0 | 32326 |
| 17-92-P | A0_d360_s3 | 1 | (none) | 0 | 32326 |

A0 logs sourced from `overnight-17-92-P/artifacts/A0_d360_s*_full.zip!sim_runner.log` (unpacked artifact dirs had no sim_runner.log).

## S9a A 基線

- Lane: L RULES-SCAN（orphan only）
- Product HEAD read: PIN 25a3984（read-only）
- docs/spec: B9 v6.99.350 @e3f84aa for 03_Systems
- 本線未跑 CI／未改碼／未跑模擬

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| 項 | 題 | 本線產出 |
|----|----|----------|
| L1 | C-04 priority/deferred/await/Timer | l-c04.txt |
| L2 | C-07 get_node／/root／._private | l-c07.txt |
| L3 | C-08 banned + dict loops | l-c08-banned.txt / l-c08-dict-loops.csv |
| L4 | C-09 int/round/roundi | l-c09.txt / l-c09-listed.txt |
| L5 | C-10 overflow tokens | l-c10.txt |
| L6 | skip | — |
| L7 | ERR/WRN vs 03_Systems + runtime | l-errcodes.csv / l-errcodes-runtime.csv |

## S9a D–G

無產品碼／無測試／無信號變更。

## S9a H 偏離與缺口

- docs/spec B9 at product pin = v6.99.293；L7 inventory used e3f84aa (v6.99.350).
- L6 intentionally skipped.
- A0 sim_runner.log only inside *_full.zip (not loose artifact dir).
- l-c09 listed hits split to l-c09-listed.txt (40KB cap).

## S9a I 失敗執行

無。

## 執行者觀察

（無數字結論。）只讀機械掃描；命中含註解行；未判定違規／例外是否成立。

## Orphan (S9d)

- Branch: `review/overnight-17-96-L`
- Full SHA (orphan_sha.txt / payload): `ba02ba242682f78334209784ae1e22d160e85793`
- Branch tip (ls-remote): `9ae83bf903a75abe746188b52a109710dd25bdf5`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-96-L
- FILES_TOTAL=16
