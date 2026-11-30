report.md
# 17-98 Lane MG report (PR merge pack)

ASOF_HKT=2026-11-30 12:39 Asia/Hong_Kong  
Bounds: measure only / merge #107→#109→#108→#110 per D-151 ⑪; never #111; no golden refresh; no param/scenario/spec edits.  
Pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. INT tree `ad2b684e9ab705f19c1670b68259dcfbd1196397` (branch int-1797 kept).

## MG0 / MG1

| step | result |
|------|--------|
| MG0 (1) e3f84aa scope | docs/spec CSVs+xlsx only; no *.json; no product code — PASS |
| MG0 (2) golden scope | ci.yml golden-30d-compare: out/golden/30d.csv vs main artifact; all CSV cols via golden_compare.py; fleet/trader not guaranteed caught — see mg-precheck.txt |
| MG0 (3) PR head SHAs | #107 abcce0e / #109 de2ab9b / #108 e84ba7c / #110 df93b8c — MATCH |
| MG1 F4 | EQUAL=yes; 897 .tres sha256 identical pin vs #110 — see mg-f4.txt |

## Merges

| PR | head | merge SHA | CI run | CI jobs |
|----|------|-----------|--------|---------|
| #107 | abcce0e0ad0e6bbe08236012226d5f8a7f8d4510 | f951f67cdb235e97c066e7b2756b885dec9c44d5 | [46346343796](https://github.com/wayung0217/Project-Patrician/actions/runs/46346343796) | 7 success + 3 skipped + 0 failed |
| #109 | de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99 | 211cee0438f1ee45fba4f7d959361a0091489639 | [46348636284](https://github.com/wayung0217/Project-Patrician/actions/runs/46348636284) | 7 success + 3 skipped + 0 failed |
| #108 | e84ba7c3ca061f630ccce7eb14ab32a1731d28fb | a9e4bba047d3f570f0d775b7ef66e9e591b8ffce | [46350041591](https://github.com/wayung0217/Project-Patrician/actions/runs/46350041591) | 7 success + 3 skipped + 0 failed |
| #110 | df93b8c58aa23821a2d8e626287ce487f0f958a1 | 090ae5e7c210f9d27de64772bcdc54a330a6410c | [46352389157](https://github.com/wayung0217/Project-Patrician/actions/runs/46352389157) | 7 success + 3 skipped + 0 failed |

Order: #107 → #109 (same batch; no golden refresh between) → #108 → #110 (after MG1). Method=merge-commit. Head branches deleted after each merge.

## MG3 #111

- MERGE=no; PR left OPEN
- Comment body required: `依 D-151 ⑪ 不合併，待散商重做後再議`
- COMMENT_RESULT=403 Resource not accessible by integration (gh CLI + Github MCP + REST after mcp_auth) — **blocked**

## MG4 post-merge

```
MAIN_SHA=090ae5e7c210f9d27de64772bcdc54a330a6410c
MAIN_TREE=8fd2fd89860a483ad6fdcb878d68c1567abdff35
INT_SHA=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
DIFF_STAT=docs/spec (e3f84aa) + tools/csv_import.gd + tests/unit/test_csv_import_td04.gd(.uid)
90d_Za_G0_A0_seed1 ALL_STRIP_EQUAL=True (strip elapsed_ms col by header index)
```

See mg-equal.txt / mg-golden.txt / mg-merges.txt.

## S9a

- Lane: MG (L-丙)
- Orphan: review/overnight-17-98-MG
- orphan_sha=`dd5a74c051cd023a027692a71fc2125653e8028b`
- orphan tip: see orphan_tip.txt
- int-1797: kept
- 17-97 / 17-99 branches: not touched

## 執行者觀察（標為意見）

MG3 PR 留言因 integration token 無 issues:write 而無法完成；需 Owner 或具備權限的帳號代貼原文。
