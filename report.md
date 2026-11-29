report.md
# 17-94 Lane R REFS-CHECK

ASOF_HKT=2026-11-29 09:29 Asia/Hong_Kong  
Bounds: read-only; CSV-free; no PR; no merge; no force-push; facts only.  
Pin claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb`.  
Checklist: `internal/brief-17-94-lane-R.md` r1–r4.

## Delivered

- report.md, lane.txt, r-refs.txt
- orphan_sha.txt / orphan_push.log / ls-tree.txt (S9d meta after push)
- Orphan branch `review/overnight-17-94-R`

## r1 Six orphans

| ref | ls-remote tip | orphan_sha.txt | eq tip? | is-ancestor orphan→tip |
|-----|---------------|----------------|---------|------------------------|
| review/overnight-17-92-P | 3fe2f56a86ef6f654dc4d4b089152c19c013eed5 | d65413cf62b71e28aebbc0545554a8582a80c1d6 | NO | YES exit=0 |
| review/overnight-17-92-Q | 0a8a58d7967e795c20b7e9acedb3ea045e796155 | b99ce615c6559545a4f6e5df3defc919dc79e845 | NO | YES exit=0 |
| review/overnight-17-93-L | 85e7608c1d2fdc69f3e05d9bc6b28744c3db7466 | c7ac83db0872ba1b512841fc6b77eb4a218908db | NO | YES exit=0 |
| review/overnight-17-93-T | 49177aaeabaac263db791b60064538275c6d2b7f | d76260ff6b2324b6b7ac02a765eab5ce674eeb0b | NO | YES exit=0 |
| review/overnight-17-93-C | d8351285cd9b20f6751b43c697bccee3235ac32f | d8351285cd9b20f6751b43c697bccee3235ac32f | YES | YES exit=0 |
| review/overnight-17-93-Q | 112b1be0a819d63336db977bf9d633258370e783 | f36873a45f4bf424c4fec02ecce060fa2aafa59f | NO | YES exit=0 |

commits orphan_sha..tip: P=8 Q=7 L=7 T=3 C=0 Q=2. Full logs in r-refs.txt.

### 17-93-C three values (git show --stat)

| short | full SHA | subject | parents | files |
|-------|----------|---------|---------|-------|
| 793a2360… | 793a23603b02d0430d8133fbed58c1e8a93491dc | review: overnight-17-93-C final pack sync | 07ad6c70… | 5 files, +122/−6 |
| 07ad6c70… | 07ad6c704d9275a7b367bcee7416819c122d8842 | review: overnight-17-93-C orphan_sha==tip | 0296983… | 2 files, +2/−2 |
| dc6e33cd… | dc6e33cddf654049c2ab495117999e645f632bae | review: overnight-17-93-C CALLCOUNT-PROBE pack | (root) | 102 files, +7851 |

Chain: tip d835128 ← 793a236 ← 07ad6c7 ← … ← dc6e33c (content root).

## r2 17-92-P FILES_TOTAL

```
claimed FILES_TOTAL=198
actual tip tree file count=197
actual store file count=198
FILES_TOTAL.txt present in tip=YES
ls-tree.txt present in tip=NO
```

Diff tip tree vs store: only `ls-tree.txt` in store not in tip.  
Diff ls-tree.txt listing vs tip: `ls-tree.txt` listed but absent from tip; `FILES_TOTAL.txt` in tip but absent from ls-tree.txt listing.  
FILES_TOTAL counts itself: YES (`FILES_TOTAL.txt` is among counted paths). Claim 198 matches store (includes unpushed `ls-tree.txt`), not tip tree 197.

## r3 Leftover temp branches

`git ls-remote --heads` empty for:

- explore-gap-1792
- long-1793-l
- timing-1793-t
- count-1793-c
- diag-info-1791
- integ-dm-1794 / integ-dmx-1794 / a1-sim-1794-x / observe-1794-o

Prefix scan `explore-gap-|long-|timing-|count-|diag-info-`: no matches. Remote heads total=50.

## r4 origin/main / open PRs / B9

```
origin/main=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
date=2026-11-29 09:21:14 +0800
subject=20261129 - 09:21 - docs
PIN..main=1 commit (e3f84aa docs only)
B9_tip=v6.99.350
B9_pin=v6.99.293
docs/spec tree tip=b79ca4bde66e53b6a63bb9432ab23244e24196ce
```

OPEN_PR_COUNT=8:

| # | draft | head | title |
|---|-------|------|-------|
| 99 | True | cursor/e1-exp2-90d-smoke-9c88 | 17-72 E1-exp2: 90d smoke (experiment; do not merge) |
| 96 | False | cursor/class-cap-frm-sys07-18-97ab | 17-72 B: FRM-SYS07-18 CLASS_CAP bed-share gate (default off) |
| 95 | False | cursor/diag-c-pp217-5280 | 17-72 C/C-v diagnostics (PP-217) — season_ports vacancy + D1/D2 gates |
| 94 | True | cursor/junit-xml-trial-5b41 | ci(trial): gut-unit JUnit XML artifact (17-75 C, draft only) |
| 93 | True | cursor/solo-wp26-hist-24c7 | measure: solo gut wall historical wp26 (17-73 B) |
| 92 | True | cursor/solo-wp26-b-24c7 | measure: solo gut wall wp26_b (17-73 B) |
| 91 | True | cursor/solo-wp26-a-24c7 | measure: solo gut wall wp26_a (17-73 B) |
| 78 | True | cursor/ui-1755-debug-panels-ff98 | ui-1755: traders panel + port zone fields (D-115e / Step U) |

## FILES_TOTAL

FILES_TOTAL=6

Paths: lane.txt, ls-tree.txt, orphan_push.log, orphan_sha.txt, r-refs.txt, report.md.
orphan_sha.txt=3cc8d6cd6bf3b984f097bc68fe256ee2e8f0c392 (content root).
tip=e7f88c3b5234c3dc087a5dab0194bd82913aa2c6 (ls-remote).
