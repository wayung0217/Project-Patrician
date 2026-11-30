report.md
# 17-101 Lane I report（情報準確度與傳播）

ASOF_HKT=2026-11-30 16:20 Asia/Hong_Kong  
Bounds: measure only / no PR / no merge / no sim / facts only. Read-only on `overnight-17-101-P`.

## Tip / inputs

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA=417212d9d839bf85eed4263d3fe2b1ceace3e388
ARM_A=artifacts/p-TF-A-d360-s1/probe_p/{p-trips,p-listings}.csv
ARM_C=artifacts/p-TF-C-d360-s1/probe_p/{p-trips,p-listings}.csv
SHA256_A_trips=aaf41b00fdff92ec9eca0f5e224278ed460fc8da58f55b28bd13e6354ca8258d
SHA256_C_trips=59602c638c312c41888dd6eb49e1c3dbf7b63a32967a6bbe3b6ec92aed0d40c8
SHA256_A_listings=9bb0309e0c2cb142e64275cb2ddd14334845025a9aaf2e83a60a3e5fc03bbb4e
SHA256_C_listings=d43a218d581b65f78c085f436118c51ddaa9f328e4b33bb4d112a302bb0e970e
COLD5=PT-04,PT-05,PT-08,PT-09,PT-11
COLD5_SOURCE=17-99 SC12; overnight-17-101-R/r-literals.txt (p-method 缺 ID)
```

## Method

See `i-method.txt`. Age bins = Owner W2 (0–7 / 8–14 / 15–28 / 29–56 / >56). I1 uses T4 only (`board_*` filled). I2 cold-dest candidate split = 缺. I3 = trips with `from_port∈COLD5` → news to `to_port`.

## Delivered

| file | note |
|------|------|
| i-confusion.csv | I1 5×5 + age bins; arm A/C + C−A |
| i-supply.csv | I2 weekly deliverable_cands_sum; cold5_dest 缺; C−A |
| i-cold.csv | I3 cold→dest trip counts + gaps; C−A n_trips |
| i-method.txt | methods + C-05 gaps |
| recompute.sh | B-10 |
| report.md lane.txt orphan trio FILES_TOTAL ls-tree | |

## I1 facts（age_bin=ALL）

| arm | T4 used | agree (diag) | disagree | T5 blank-board (excluded) | board_age min–max |
|-----|--------:|-------------:|---------:|--------------------------:|-------------------|
| A | 2174 | 464 | 1710 | 817 | 1–27 |
| C | 2084 | 411 | 1673 | 917 | 1–27 |
| C−A | −90 | −53 | −37 | +100 | — |

Age-bin trip counts (T4):

| age_bin | A n | A agree | C n | C agree |
|---------|----:|--------:|----:|--------:|
| 0-7 | 1384 | 300 | 1301 | 271 |
| 8-14 | 541 | 115 | 493 | 96 |
| 15-28 | 249 | 49 | 290 | 44 |
| 29-56 | 0 | 0 | 0 | 0 |
| gt56 | 0 | 0 | 0 | 0 |

## I2 facts

| arm | weeks | Σ deliverable_cands | cold5_dest_cands |
|-----|------:|--------------------:|------------------|
| A | 52 | 6491 | 缺 |
| C | 52 | 5248 | 缺 |
| C−A | 52 | −1243 | 缺 |

## I3 facts

| arm | trips from COLD5 (news-carrying) | dests with ≥1 | dests with 0 |
|-----|---------------------------------:|--------------:|--------------|
| A | 588 | 15 | PT-14 |
| C | 725 | 16 | （無） |
| C−A | +137 | — | — |

Top dests by n_trips (ALL_COLD5):

| rank | A dest | A n | C dest | C n |
|-----:|--------|----:|--------|----:|
| 1 | PT-03 | 124 | PT-03 | 142 |
| 2 | PT-09 | 87 | PT-02 | 104 |
| 3 | PT-08 | 77 | PT-08 | 89 |
| 4 | PT-05 | 66 | PT-09 | 83 |
| 5 | PT-02 | 65 | PT-05 | 68 |

## I4

Embedded as `arm=C-A` rows in `i-confusion.csv` and `i-supply.csv` (and `n_trips` in `i-cold.csv`).

## Spec gaps（C-05）

- `p-listings` 無目的港分解 → I2 `cold5_dest_cands`＝缺
- `p-method.txt` 未列冷門五港 ID → 取 17-99 SC12 / R literals

## B-10 recompute（原文）

```bash
STORE=/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0
bash "$STORE/overnight-17-101-I/recompute.sh"
```

## B-11 self-check

Recomputed from P probe CSVs: I1 A ALL n=2174 diag=464; I2 A Σ=6491 C Σ=5248 C−A=−1243; I3 A from_cold=588. Matches CSV outputs (`SELF_CHECK_OK`).

## S9a

- Lane I; orphan `review/overnight-17-101-I`; no product PR.
- 360d batch (this file). 1800d append: see `report-2.md` / `*-2` files.

## 執行者觀察（標為意見）

意見：I2 冷門目的港候選需掛單目的港欄才能量到；本節不含數字結論。
