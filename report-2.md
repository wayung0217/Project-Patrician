report-2.md
# 17-101 Lane I report（-2 / 1800d）

ASOF_HKT=2026-11-30 17:55 Asia/Hong_Kong  
Bounds: measure only / no PR / no merge / no sim / facts only. Append-only; 360d files not rewritten.

## Tip / inputs

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA=08b3d84941f40208c71a08aedb6e44b1e48dba9d
P_RUN_1800=46378879558
ARM_C=artifacts/p-TF-C-d1800-s1/probe_p/{p-trips,p-listings}.csv
ARM_A=缺（P 1800d 只跑 TF-C + INT；見 p-runs-2.txt）
ROOT_ALIAS=p-trips-2.csv / p-listings-2.csv ← TF-C d1800（probe_csv_source-2.txt）
SHA256_C_trips=8f453f8adb0f63954a7be80338816329950a18d5402127e65cc4f53f3b1c3b76
SHA256_C_listings=155df07604194404b5b8ffb8be3c1831febff9aaeb71969b93726fee3cb5c893
COLD5=PT-04,PT-05,PT-08,PT-09,PT-11
METHOD=同 i-method.txt（360d）；本批僅 arm C
```

## Delivered（-2）

| file | note |
|------|------|
| i-confusion-2.csv | I1；arm C 數字；arm A 與 C−A ＝缺 |
| i-supply-2.csv | I2；C 每週＋ALL；A/C−A＝缺 |
| i-cold-2.csv | I3；C 傳播；A/C−A ALL＝缺 |
| report-2.md | 本檔 |
| recompute-2.sh | B-10 |

## I1 facts（C, age_bin=ALL）

| arm | T4 used | agree | disagree | T5 blank-board | board_age min–max |
|-----|--------:|------:|---------:|---------------:|-------------------|
| C | 7414 | 1391 | 6023 | 2979 | 1–27 |
| A | 缺 | 缺 | 缺 | 缺 | 缺 |
| C−A | 缺 | 缺 | 缺 | 缺 | 缺 |

Age-bin（C T4）:

| age_bin | n | agree |
|---------|--:|------:|
| 0-7 | 4627 | 902 |
| 8-14 | 1736 | 315 |
| 15-28 | 1051 | 174 |
| 29-56 | 0 | 0 |
| gt56 | 0 | 0 |

## I2 facts

| arm | weeks | Σ deliverable_cands | cold5_dest_cands |
|-----|------:|--------------------:|------------------|
| C | 258 | 21294 | 缺 |
| A | 缺 | 缺 | 缺 |
| C−A | 缺 | 缺 | 缺 |

## I3 facts

| arm | trips from COLD5 | dests ≥1 | dests 0 |
|-----|-----------------:|---------:|---------|
| C | 2099 | 16 | （無） |
| A | 缺 | 缺 | 缺 |

Top dests（C, ALL_COLD5）: PT-03 456; PT-08 291; PT-02 270; PT-09 263; PT-05 150.

## I4

1800d 無 arm A → I1/I2 的 C−A ＝缺（CSV 標 缺；原因：P 只跑 TF-C + INT）。

## Spec gaps（C-05）

- 同 360d：`p-listings` 無目的港分解 → cold5_dest_cands 缺
- 本批新增：無 TF arm A 1800d → I4 缺

## B-10 recompute（原文）

```bash
STORE=/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0
bash "$STORE/overnight-17-101-I/recompute-2.sh"
```

## B-11 self-check

Recomputed from P TF-C d1800 probe: I1 C ALL n=7414 diag=1391; I2 Σ=21294; I3 from_cold=2099. Matches `-2` CSVs (`SELF_CHECK_OK_2`).

## S9a

- Lane I append; orphan `review/overnight-17-101-I`; no product PR.
- 360d batch untouched.

## 執行者觀察（標為意見）

意見：1800 批無 A，I4 只能標缺；本節不含數字結論。
