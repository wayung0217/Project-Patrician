report.md
# 17-94 Lane M SHIP-MIX report

ASOF_HKT=2026-11-29 10:09:28 Asia/Hong_Kong  
Bounds: no merge / no force-push / no golden refresh / facts only (L-丙). CSV-free.  
Pin claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — used. origin/main tip `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` (log 25a3984..origin/main = `e3f84aa 20261129 - 09:21 - docs`); not merged forward.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_HEAD=de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99
PRODUCT_TREE=dca035d722cefd34066483956f0c821a7a91e7d6
TRADER_REGISTRY_BLOB=db33ed87d43e9b76ee885d2b2d7e4170e8014f6a
ORIGIN_MAIN=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
MERGED_FORWARD=no
```

## Delivered

- report.md / lane.txt / m-grep.txt / m-diff.txt / m-tests.txt / m-ci.txt / m-fleet-table.txt
- failed-runs.txt / s9a-e-scans.txt / docs_spec_meta.txt / main_ahead.txt
- orphan_sha.txt / orphan_tip.txt / orphan_push.log / ls-tree.txt

## Product

- Branch: `ship-mix-1794-m` @ `de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99`
- PR: https://github.com/wayung0217/Project-Patrician/pull/109 — OPEN; **not merged**
- Title: 「17-94 M D-150④ SHIP-MIX ≥60% SH-01」(tags 「17-94 M」「D-150」)
- Workflow on PR branch: no

## M1–M3 facts

| step | fact |
|------|------|
| M1(a) | PRM-SYS17-SHALLOW_SHARE_PPM schema+fixture+required; range [600000,1000000]; missing/OOB → push_error refuse; no silent default |
| M1(b) | `_ceili_mul_div` / `_ship_type_for_index`; global k trader-id/ship-seq asc; SH-01 iff ceiliΔ=1 else SH-03; hold_cap from spawned type |
| M1(c) | TRADERS scenarios PRM=600000 + SHIP_MIX→191 (115 SH-01 + 76 SH-03); T=121×250+10×600=36250; L* PRM only (mix 83); m-fleet-table.txt |
| M1(d) | **列需刷新**（M1b SHIP_MIX 83→191 + SH-01 mix）；本 PR 未刷 golden；tip2 golden-30d-compare=success（路徑未出 DIFF） |
| M2 | 9 tests in test_ship_mix_1794_m.gd; all in ADDED gate list |
| M3 | PR #109 OPEN no merge; no workflow |

## S9a A 基線

- Lane: M SHIP-MIX（L-丙 PR）
- Product HEAD: `de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99` on `ship-mix-1794-m`
- Base pin: `25a398492fa568a223fb4802adbb4f15bc40bcbb`
- origin/main at report: `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` (docs-only ahead; not merged into product branch)
- docs/spec B9: v6.99.293；tree SHA `a3e99c74e9173c143771773e087663514ee14b65`（scenario JSON 有改；AI_README／B9 未改）
- main 基線測試數 BASELINE_COUNT=555；權威 TOTAL_PASSING=628

## S9a B 變更清單

See `m-diff.txt` (13 files vs pin).

產品碼（autoload／data）:
- M `autoload/trader_registry.gd`
- M `data/params/params_schema.json`

測試與 fixture:
- M `tests/fixtures/params_all_keys.json`
- A `tests/unit/test_ship_mix_1794_m.gd`
- A `tests/unit/test_ship_mix_1794_m.gd.uid`

docs/spec 情境（2.1 內）:
- M scenario_M1b_G0/G0H/G1/G2.json（PRM + SHIP_MIX 191）
- M scenario_L1_baseline / L2_f005/f010/f020.json（PRM only）

落在 2.1 目錄以外: 無（無 workflow／無 project.godot）

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| D-150④ | ≥60% SH-01 via PRM ppm | PRM-SYS17-SHALLOW_SHARE_PPM；S=600000→ceili(191×0.6)=115 |
| M1(a) | 缺鍵／越界 push_error；無預設 | `_validate_params` + tests missing/oob |
| M1(b) | ceili 整數無隨機 | `_ceili_mul_div` / `_ship_type_for_index` |
| M1(c) | TRADERS mix→T=36250／191 | m-fleet-table；test_M2_traders_scenarios_have_prm_and_fleet_191 |
| M1(d) | 不刷 golden；列需刷新 | 本報告＋m-ci GOLDEN_M1d；未改 golden 檔 |
| M2 | S=600k/1e6；16港；拒 | 9× test_M2_* |
| M3 | PR「17-94 M」「D-150」不合併 | PR #109 OPEN |

## S9a D 介面清單

- 新增 const: `PRM_SHALLOW_SHARE`、`SHIP_TYPE_SHALLOW`、`SHALLOW_SHARE_PPM_MIN/MAX`（D-150④）
- 新增／變更行為: `_validate_params` 要求 SHALLOW_SHARE；`_assign_ships_opening` 依 type 配船；hold_cap 依 spawned type
- 新增私有: `_ceili_mul_div`、`_ship_type_for_index`
- 公開 API 簽名未改；無新信號；無 Autoload／project.godot 變更
- Params schema 新鍵 `PRM-SYS17-SHALLOW_SHARE_PPM`（D-150④）

## S9a E 自查掃描

見 `s9a-e-scans.txt`（tip `de2ab9b`）。

| # | 結果 |
|---|------|
| E(1) 非 0/1 數字字面量 | 有：600000／1000000 為具名 const；ERR 字串與註解 |
| E(2) 跨模組 _ 存取 | 無（產品 diff）；測試呼叫 `TraderRegistry._ceili_mul_div`／`_ship_type_for_index`（測試輔助，D-32b） |
| E(3) int(/round(/roundi( | 產品 diff: `int(crew_map.get…)`、`int(cap_map.get…)`（既有模式） |
| E(4) await/Timer/rand/Time/OS.get_ticks/call_deferred/process_priority | 無 |
| E(5) Dictionary 遍歷 | 無新增（沿用既有 all_trader_ids／port_order.sort） |
| E(6) FRM/ERR/PRM ID 註解 | PRM-SYS17-SHALLOW_SHARE_PPM／ERR-SYS17-01／D-150④ 註解在 const 與驗證路徑 |

## S9a F 測試

- 權威 CI: https://github.com/wayung0217/Project-Patrician/actions/runs/46212530758 （tip `de2ab9b`）success
- TOTAL_PASSING=628；BASELINE_COUNT=555；REMOVED_NAMES=無；GUT_UNIT_PROPERTY_BASELINE_NAMES_OK=1
- ADDED=9（全部 test_M2_*）；DELETED=0
- 計數: 先前 main gate≈619（overnight-17-89-M）+9 = 628 = TOTAL_PASSING
- gut-unit 0/1/2/3 success；gut-ui success；gut-unit-gate success
- golden-30d-compare success（未刷檔）；baseline/m1b-h4/m1b-w4 skipped

## S9a G 排程與信號

- 無 SimLoop／信號／排程變更。

## S9a H 偏離與缺口

- M1(d) golden **列需刷新**（預期 DIFF／需刷新）：M1b 艦隊 83→191 與 SH-01 mix；本 PR 依 Owner **未刷新**。
- tip2 CI golden-30d-compare 仍 success（比較路徑未對 M1b 艦隊出 DIFF）；仍按 M1(d) 列需刷新，不當作已對齊。
- Voyage TPW SH-01=SH-03=12 未動（Owner／他線）。
- Lane D draft／Lane X A1 未做。
- origin/main 較 pin 多 1 docs commit（e3f84aa）；產品分支未合併 forward。

## S9a I 格式／失敗執行

- tip1 run 46211442758（`e87a2a3`）: gut-unit(3) FAIL — `test_M2_oob_above_max_refuses`（缺 assert_push_error）、`test_M2_sixteen_ports_have_enterable_trader_type`（PortRegistry 先於 GoodCatalog）、`test_M2_assign_ships_uses_ceili_types`（PopulationModel leftover）。修於 `de2ab9b`；tip1 其後 cancelled。
- tip2 run 46212530758（`de2ab9b`）: SUCCESS（權威）。
- Retries: 1（新 tip push；同 workflow 檔名路徑）。
- Merge: **not performed**.
- 特別證據: m-fleet-table（191／115／76／36250）；m-diff trader_registry 全文；m-ci gate 行。

## Orphan (S9d)

- Branch: `review/overnight-17-94-M`
- - orphan_sha (payload): `e14c7262ccb9273cf5ce9fbf491feafc7d2564f0`
- orphan_tip: `4d1da9401334bc63f208173c872fc19faaf661db`
- orphan_push.log present; FILES_TOTAL=15
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-94-M

## FILES_TOTAL

```
docs_spec_meta.txt
failed-runs.txt
lane.txt
ls-tree.txt
main_ahead.txt
m-ci.txt
m-diff.txt
m-fleet-table.txt
m-grep.txt
m-tests.txt
orphan_push.log
orphan_sha.txt
orphan_tip.txt
report.md
s9a-e-scans.txt
FILES_TOTAL=15
```
