# 17-94 Lane D FIX-DRAFT report

ASOF_HKT=2026-11-29 09:46:00 Asia/Hong_Kong  
Bounds: no merge / no force-push / facts only (L-丙). CSV-free.  
Pin claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — used. origin/main tip `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` (log 25a3984..origin/main = `e3f84aa 20261129 - 09:21 - docs`); not merged forward.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_HEAD=abcce0e0ad0e6bbe08236012226d5f8a7f8d4510
PRODUCT_TREE=5478c367f45e4e1280fd157e0cefb8bc5a437da3
ORIGIN_MAIN=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
MERGED_FORWARD=no
```

## Delivered

- report.md / lane.txt / d-grep.txt / d-diff.txt / d-changes-table.txt / d-ci.txt
- pin.txt
- orphan_sha.txt / orphan_tip.txt / orphan_push.log / ls-tree.txt

## Product

- Branch: `fix-draft-1794-d` @ `abcce0e0ad0e6bbe08236012226d5f8a7f8d4510`
- PR: https://github.com/wayung0217/Project-Patrician/pull/107 — OPEN; **not merged**
- Title contains 「17-94 D」「D-149」
- PR body notes: SH-03 temporarily cannot enter PT-05/PT-10
- Workflow on PR branch: no

## D1–D5 facts

| step | fact |
|------|------|
| D1 | d-grep.txt; unauthorized listed not changed |
| D2(a) | DRAFT_* 0/1/2→1/2/3; L71 comment「1 淺／2 中／3 深，D-149」; SHIP_DRAFT names + port_draft mini(DRAFT_DEEP) unchanged |
| D2(b) | sim_loop_opening 16×0→3; wp24_pop_ok PT-10 0→3; unrelated tests 0→3; table in d-changes-table.txt |
| D2(c) | wp30 literals→named; L287–293 named asserts unchanged (verified) |
| D3 | left gaps: SHIP_DRAFT.get default; range validate; CB-06; docs/spec; PRM; scenario; sim/ |
| D4 | CI success run 46211253444; GUT unit+property 620 (before≈619; +test_D149_draft_unify_proofs); UI 6 |
| D5 | PR open no merge; no workflow on branch |

## S9a A 基線

- Lane: D FIX-DRAFT（L-丙 PR）
- Product HEAD: `abcce0e0ad0e6bbe08236012226d5f8a7f8d4510` on `fix-draft-1794-d`
- Base pin: `25a398492fa568a223fb4802adbb4f15bc40bcbb`
- origin/main at report: `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` (not merged into product branch)
- docs/spec: untouched (D3)

## S9a B 變更清單

See `d-changes-table.txt` and `d-diff.txt` (28 files; +101/−52 vs pin).

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| D-149 | DRAFT 1/2/3 unify | ship_registry constants 1/2/3 |
| Owner ship drafts | SH-01=1 SH-02=2 SH-03=2 SH-04=3 | SHIP_DRAFT table via named constants |
| D2 fixtures | 0→3 unrelated; intent for draft tests | d-changes-table.txt |
| D4 proofs | SH-03淺拒 SH-04中拒 SH-01可 碼頭升級 | test_D149_draft_unify_proofs in CI |
| D5 | PR 17-94 D / D-149 不合併 | PR #107 OPEN |

## S9a D 介面清單

- Unchanged public APIs: `port_draft`, `SHIP_DRAFT` keys, sail/reroute draft compare `>`.
- Constant values changed: DRAFT_SHALLOW/MEDIUM/DEEP ints.

## S9a E 自查掃描

- d-grep unauthorized section: PortDef default 0; SHIP_DRAFT.get silent default; docs/spec; CB-06 — not changed.
- No workflow diff on product branch.

## S9a F 測試

- CI gut-unit shards Passing 17+16+15+572 = 620; gut-ui 6; golden-30d-compare success.
- REMOVED_NAMES=無; ADDED_THIS_PR=test_D149_draft_unify_proofs.
- Baseline file names count 555; gate `>=555 actual=620`.

## S9a G 排程與信號

- No signal / SimLoop / schedule changes.

## S9a H 偏離與缺口

- D3 gaps remain (silent SHIP_DRAFT.get default; draft range validate; CB-06; docs/spec; PRM; scenario; sim/).
- PortDef `draft_limit_class` export default still 0 (unauthorized; listed).
- After merge effect: SH-03 cannot enter PT-05/PT-10 until dock upgrade (documented in PR).

## S9a I 格式／失敗執行

- CI failures: none (run 46211253444 success).
- Retries: 0.
- Merge: not performed.

## Orphan (S9d)

- Branch: `review/overnight-17-94-D`
- orphan_sha (payload): `0188003e5ecc6bc7054a2a1153fb91d7e7599f50`
- orphan_tip: `b302458af491f8b3ccc9d423e6a1e337f80ccae2`
- orphan_push.log present; FILES_TOTAL=11
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-94-D
