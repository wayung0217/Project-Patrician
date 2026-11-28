report.md
# 17-93 Lane Q QA-READONLY-7 report

ASOF_HKT=2026-11-28 22:45:48 Asia/Hong_Kong  
main tip claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — **actual** `25a398492fa568a223fb4802adbb4f15bc40bcbb` (match=yes)  
ONELINE=`25a3984 Merge pull request #106 from wayung0217/perf-afford-1788`  
docs/spec B9=v6.99.293 tree `cb4e2c04da3db42696644474f6c0d27c6b862c22`  
Bounds: no code change / no PR / no merge / no sim run / facts only (L-甲). Readonly ASAP lane.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
```

## Delivered

- q1-speed.txt — Q1(a)–(d) speed tiers (verbatim excerpts, line ranges, B9 for 03_Systems)
- q2-draft.txt — Q2(a)–(d) draft encoding + table location｜value set｜operator
- lane.txt / report.md / orphan_* / ls-tree.txt

## S9a A 基線

- Lane: Q QA-READONLY-7（orphan only）
- Product HEAD read: `25a398492fa568a223fb4802adbb4f15bc40bcbb`（read-only；no product branch）
- Base: pinned 25a3984（不得用最新 main）
- docs/spec: B9 v6.99.293；tree SHA `cb4e2c04da3db42696644474f6c0d27c6b862c22`
- 本線未跑 CI／未改碼／未跑模擬

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| 項 | 題 | 本線產出 |
|----|----|----------|
| Q1(a) | ui/autoload/sim/tools/tests 推進日／tick 位置全文＋速度來源 | q1-speed.txt |
| Q1(b) | params.json 時間／速度／tick 鍵值 | q1-speed.txt |
| Q1(c) | 03_Systems 「速度」或 PRM-SYS00 列＋B9 | q1-speed.txt |
| Q1(d) | 除錯連續模式：每現實秒幾個遊戲日（算式＋行號） | q1-speed.txt |
| Q2(a) | 吃水資料（港／船型／fixture） | q2-draft.txt |
| Q2(b) | 吃水比較程式（含 _draft_ok）全文＋運算子 | q2-draft.txt |
| Q2(c) | CB-06 升級對吃水：docs/spec 建築相關 CSV＋行號 | q2-draft.txt |
| Q2(d) | 測試吃水值＋表 | q2-draft.txt |
| Q3 | 答案＋原文；不下判斷 | 上列 |

## S9a D–G

無產品碼／無測試／無信號變更。

## S9a H 偏離與缺口

- params.json 無 key 名含 speed；PRM-SYS00-WARMUP_DAYS 見 03_Systems L1992，不在 params.json。
- docs/spec 無獨立 04A_Buildings.csv（CB-06 建築列僅 buildings.csv／opening_public.csv／03_Systems 引用）。
- Q1(d) 算式可由原文得出（1.0／SECONDS_PER_GAME_DAY）；標「非需執行」。

## S9a I 失敗執行

無。

---

## Q1／Q2 事實索引（細節見分檔；不下判斷）

- Continuous debug: SECONDS_PER_GAME_DAY=1.0 → 1 game day／real second（ui/debug_config.gd L8；ui/debug_main.gd L70–78）。
- Clock／SimLoop day advance: PRM-SYS00-TICKS_PER_DAY（params=24）；DAYS_PER_SEASON=90；SEASONS_PER_YEAR=4。
- Port draft_limit_class in ports.csv／*.tres: {1,2,3}; ShipRegistry UNIT-DRAFT constants: {0,1,2}.
- Compare ops: sail/reroute `>`; _draft_ok `<=`; port_draft uses mini/maxi with CB-06 via BuildingEconomy.public_level.

## Orphan (S9d)

- Branch: `review/overnight-17-93-Q`
- Full SHA (orphan_sha.txt): `f36873a45f4bf424c4fec02ecce060fa2aafa59f`
- Branch tip: see `orphan_push.log` / `git ls-remote`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-93-Q

## FILES_TOTAL

```
lane.txt
ls-tree.txt
orphan_push.log
orphan_sha.txt
q1-speed.txt
q2-draft.txt
report.md
FILES_TOTAL=7
```
