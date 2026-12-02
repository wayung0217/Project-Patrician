# Copilot instructions — Project Patrician

## 1. Project
- Godot 4 project in GDScript: an East-Asian maritime trade simulation (16 ports, 28 goods, 90-day seasons).
- The Owner (Rex) does not read code. The authoritative spec lives in the Owner's workbook; the Owner pastes each task to you. The task message is your whole scope: do exactly what it says. If something needed is not written, stop that item and list it under "Open questions" — never invent defaults or values.

## 2. Hard rules (any violation = task fails)
1. No business magic numbers in.gd. Values come from params.json / data resources, or (for experiments) one named parameter table. Only literals 0 and 1 are allowed, plus exceptions already marked D-40a / D-77.
2. Determinism: no randi/randf/randomize/unseeded RandomNumberGenerator, no Time.* or OS.get_ticks_* in logic. Randomness only through the project's seeded hash RNG (FRM-SYS23-10). Sort by id (good_id, port_id, ship_id, ascending) before any iteration that affects results; never rely on Dictionary order.
3. Money (li) and cargo (dan) are int. Use ceili/floori where the spec says; never int() truncation or round().
4. Execution order only through SimLoop steps. No process_priority, call_deferred, timers, signal-connection order, or if-branches on specific ids.
5. Validation: collect all errors, report all, refuse to start. No silent clamp, default or skip.
6. Comment every formula with its FRM id, every error branch with its ERR id, every parameter read with its PRM id, and every experiment change with the decision id given in the task (e.g. D-153).
7. Do not edit docs/spec/*.csv or data generated from it. Do not rename existing public methods, signals or fields. If the spec looks wrong, stop and report the conflict (quote both sides).
8. Never merge to main unless the task explicitly allows it. Work on the branch named in the task.

## 3. Scattered traders (散商, SYS-17) — non-negotiable
- Not omniscient: every trader decision may read only (a) the market of the port the ship is currently in, (b) that port's broker listings and ship reports (with their delay), (c) the ship's own cargo. Never read another port's real stock, another port's claims, or any global registry/query.
- Not profit-driven: no buy/sell spread, wallet, wage, repair cost or profit in any decision condition. Traders exist to balance city supply until the player grows strong.

## 4. Experiments and simulation runs
- Local Godot (Windows): C:\Godot\Godot_v4.7.2-stable_win64.exe. Use it for all headless runs.
- When a task starts from an older commit that lacks this file, first copy this file from main into the new branch (first commit), then follow it.
- - Flags are for experiments only. Only when the task explicitly says it is an experiment or trial, put the new behaviour behind an environment-variable flag; with all flags off, outputs must be byte-identical to the baseline commit named in the task (prove with sha256 of the named output files). When the task specifies a formal behaviour change (not an experiment), implement it as the default: no flag and no old code path. Byte-identity is then required only for the outputs the task names. Probes/logging must never change outputs.
- Never tune values to make results match. If results differ from expected, explain the cause with evidence.
- Keep large raw outputs (per-trip, per-day files) out of git; commit only small summary tables.

## 5. Report (every task)
Write reports/<task-id>/report.md in Traditional Chinese, max ~150 lines, in this order:
1. Plain-language summary (≤ 5 lines, game words only: ships, goods, ports, citizens, prices — no function or file names).
2. Requested numbers as a table: expected | actual | difference.
3. Gates: pass/fail for each, with the hash or one output line.
4. Changes: each file + one sentence. Full diff as reports/<task-id>/diff.txt.
5. Omniscience self-check: each trader decision point → data it reads → (a)/(b)/(c).
6. Mark every claim as "measured/run" or "not verified".
7. Failed runs and open questions (write "none" if none).
Anything meant to be forwarded must be.md or.txt.

## 6. STATUS.md
After each task, update root STATUS.md to reflect the repository's verified state. Separate: implemented and tested / implemented but untested / spec or plan only. Never claim validation that was not performed.
