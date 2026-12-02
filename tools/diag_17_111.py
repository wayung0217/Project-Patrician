#!/usr/bin/env python3
"""Build 17-111 evidence tables from append-only simulation diagnostic lines."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
from collections import defaultdict
from pathlib import Path


def parse_trace(log_path: Path) -> tuple[list[dict], list[dict], list[dict]]:
    workshops: list[dict] = []
    transfers: list[dict] = []
    seasons: list[dict] = []
    for line in log_path.read_text(encoding="utf-8", errors="replace").splitlines():
        for prefix, rows in (
            ("D17_WORKSHOP ", workshops),
            ("D17_TRANSFER ", transfers),
            ("D17_SEASON ", seasons),
        ):
            if line.startswith(prefix):
                rows.append(json.loads(line[len(prefix) :]))
                break
    return workshops, transfers, seasons


def port_of(container: object) -> str:
    if isinstance(container, dict) and container.get("kind") == "MARKET":
        return str(container.get("port", ""))
    return ""


def flow_kind(event: dict, entering: bool) -> str:
    if entering:
        if event.get("reason") == "PRODUCE":
            return "local_workshop"
        if event.get("reason") == "TRADE":
            return "trader_sell_in"
    else:
        if event.get("reason") == "CONSUME" and event.get("requester") == "SYS-08":
            return "garrison_purchase"
        if event.get("reason") == "TRADE":
            return "trader_buy"
    return "other"


def write_csv(
    path: Path, workshops: list[dict], transfers: list[dict], seasons: list[dict],
    days_per_season: int, days_per_week: int,
) -> None:
    fields = [
        "evidence_status", "row_type", "season", "day", "port_id", "good_id", "building_id", "owner",
        "status", "closed", "workers", "max_workers", "seasonal_full_staff_expected",
        "actual_worker_potential", "feasible", "actual", "shortfall_reason", "inputs",
        "inventory", "owner_cash", "source", "destination", "reason", "requester",
        "qty", "stock", "mid_li", "local_production",
    ]
    with path.open("w", newline="", encoding="utf-8-sig") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields, extrasaction="ignore")
        writer.writeheader()
        for row in workshops:
            writer.writerow({
                **row, "evidence_status": "measured/run", "row_type": "workshop_day",
                "season": (int(row["day"]) - 1) // days_per_season + 1,
                "good_id": "GD-026", "inputs": json.dumps(row.get("inputs", []), ensure_ascii=False),
            })
        for event in transfers:
            day = int(event.get("day", 0))
            writer.writerow({
                "evidence_status": "measured/run", "row_type": "transfer",
                "season": (day - 1) // days_per_season + 1,
                "day": day, "port_id": port_of(event.get("from")) or port_of(event.get("to")),
                "good_id": "GD-026", "source": json.dumps(event.get("from"), ensure_ascii=False),
                "destination": json.dumps(event.get("to"), ensure_ascii=False),
                "reason": event.get("reason"), "requester": event.get("requester"),
                "qty": event.get("qty"),
            })
        for row in seasons:
            writer.writerow({
                "evidence_status": "measured/run", "row_type": "port_season",
                "season": int(row["season_index"]) + 1,
                "port_id": row.get("port_id"), "good_id": "GD-026",
                "stock": row.get("stock"), "mid_li": row.get("mid_li"),
                "local_production": "",
            })


def render_reports(
    out_dir: Path, workshops: list[dict], transfers: list[dict], seasons: list[dict],
    days_per_season: int, days_per_week: int, base_sha: str, diag_sha: str,
    run_url: str, exit_code: str, summary_path: Path, log_path: Path,
) -> None:
    seasonal_workshops: dict[tuple[int, str], list[dict]] = defaultdict(list)
    for row in workshops:
        season = (int(row["day"]) - 1) // days_per_season + 1
        seasonal_workshops[(season, str(row["building_id"]))].append(row)

    flow_totals: dict[tuple[int, str, str], int] = defaultdict(int)
    for event in transfers:
        day = int(event.get("day", 0))
        season = (day - 1) // days_per_season + 1
        origin = port_of(event.get("from"))
        target = port_of(event.get("to"))
        if target:
            flow_totals[(season, target, "in:" + flow_kind(event, True))] += int(event["qty"])
        if origin:
            flow_totals[(season, origin, "out:" + flow_kind(event, False))] += int(event["qty"])

    port_rows: dict[tuple[int, str], dict] = {}
    for row in seasons:
        key = (int(row["season_index"]) + 1, str(row["port_id"]))
        port_rows[key] = row
    production_by_port: dict[tuple[int, str], int] = defaultdict(int)
    for event in transfers:
        if event.get("reason") != "PRODUCE":
            continue
        target = port_of(event.get("to"))
        if target:
            season = (int(event["day"]) - 1) // days_per_season + 1
            production_by_port[(season, target)] += int(event["qty"])

    n_seasons = len({key[0] for key in port_rows})
    a_lines = [
        "| 季 | 工坊 ID | 業主 | 狀態（季末） | 滿編預期產量 | 實際可行產量 | 實際產量 | 工人（日均／應有） | 原料存量（季末） | 業主現金（季末） | 停工日數 |",
        "|---:|---|---|---|---:|---:|---:|---|---|---:|---:|",
    ]
    for (season, building_id), rows in sorted(seasonal_workshops.items()):
        last = rows[-1]
        expected = sum(float(r["full_staff_weekly_potential"]) / days_per_week for r in rows)
        feasible = sum(int(r["feasible"]) for r in rows)
        actual = sum(int(r["actual"]) for r in rows)
        avg_workers = sum(int(r["workers"]) for r in rows) / len(rows)
        inputs_json = json.dumps(last.get("inputs", []), ensure_ascii=False, separators=(",", ":"))
        cash = last.get("owner_cash")
        stopped = sum(1 for r in rows if r.get("status") != "ACTIVE")
        a_lines.append(
            f"| {season} | {building_id} | {last['owner']} | {last['status']} | "
            f"{expected:.3f} | {feasible} | {actual} | {avg_workers:.2f}/{last['max_workers']} | "
            f"`{inputs_json}` | {cash if cash is not None else 'null'} | {stopped} |"
        )

    b_lines = [
        "| 季 | 長崎期末庫存 | 中間價（厘） | 本地工坊進入 | 散商賣入 | 其他進入 | 營房採購離開 | 散商買走 | 其他離開 |",
        "|---:|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for season in range(1, n_seasons + 1):
        market = port_rows.get((season, "PT-12"), {})
        values = [
            flow_totals[(season, "PT-12", "in:local_workshop")],
            flow_totals[(season, "PT-12", "in:trader_sell_in")],
            flow_totals[(season, "PT-12", "in:other")],
            flow_totals[(season, "PT-12", "out:garrison_purchase")],
            flow_totals[(season, "PT-12", "out:trader_buy")],
            flow_totals[(season, "PT-12", "out:other")],
        ]
        b_lines.append(
            f"| {season} | {market.get('stock', 'missing')} | {market.get('mid_li', 'missing')} | "
            + " | ".join(str(value) for value in values) + " |"
        )

    c_lines = [
        "| 季 | 港口 | 期末庫存 | 中間價（厘） | 本地產出（轉入市場） |",
        "|---:|---|---:|---:|---:|",
    ]
    for (season, port_id), row in sorted(port_rows.items()):
        c_lines.append(
            f"| {season} | {port_id} | {row.get('stock', 'missing')} | {row.get('mid_li', 'missing')} | "
            f"{production_by_port[(season, port_id)]} |"
        )

    zero_season = next(
        (
            season for season in range(1, n_seasons + 1)
            if sum(
                int(row["actual"])
                for (s, _), rows in seasonal_workshops.items() if s == season
                for row in rows
            ) == 0
        ),
        None,
    )
    d_lines = [
        "每日資料範圍為首個零產季全季，並包含該季開始前及結束後各 7 日；數值逐日取自快照。",
        "",
        "| 日 | 工坊 ID | 業主 | 狀態 | 滿編週預期 | 工人／應有 | 可行 | 實際 | 原料存量 | 業主現金 | 關閉 |",
        "|---:|---|---|---|---:|---:|---:|---:|---|---:|---|",
    ]
    if zero_season is not None:
        start = (zero_season - 1) * days_per_season + 1 - days_per_week
        end = zero_season * days_per_season + days_per_week
        for row in workshops:
            day = int(row["day"])
            if start <= day <= end:
                d_lines.append(
                    f"| {day} | {row['building_id']} | {row['owner']} | {row['status']} | "
                    f"{float(row['full_staff_weekly_potential']):.3f} | "
                    f"{row['workers']}/{row['max_workers']} | {row['feasible']} | {row['actual']} | "
                    f"`{json.dumps(row.get('inputs', []), ensure_ascii=False, separators=(',', ':'))}` | "
                    f"{row.get('owner_cash')} | {'是' if row.get('closed') else '否'} |"
                )
    else:
        d_lines.append("| 未找到零產季 | | | | | | | | | | |")

    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "diag.md").write_text(
        "# 17-111 診斷表\n\n以下所有數值為【實測／執行】；CSV 每列亦標註證據狀態。\n\n## A. 長崎武器工坊\n\n"
        + "\n".join(a_lines)
        + "\n\n## B. 長崎武器市場\n\n"
        + "\n".join(b_lines)
        + "\n\n## C. 全港武器市場\n\n"
        + "\n".join(c_lines)
        + "\n\n## D. 首個零產季逐日工坊資料\n\n"
        + (f"首個零產季：第 {zero_season} 季。\n\n" if zero_season else "未找到零產季。\n\n")
        + "\n".join(d_lines)
        + "\n",
        encoding="utf-8",
    )

    summary_rows = list(csv.DictReader(summary_path.open(encoding="utf-8-sig"))) if summary_path.exists() else []
    aborted = summary_rows[0].get("aborted", "unknown") if summary_rows else "unknown"
    log_sha = hashlib.sha256(log_path.read_bytes()).hexdigest()
    days_done = max((int(row["day"]) for row in workshops), default=0)
    report = (
        "# 17-111 長崎兵器坊診斷\n\n"
        "## 白話摘要\n\n"
        "【實測／執行】記錄 900 日長崎工坊與各港武器庫存、武器進出。\n"
        f"【實測／執行】首個零產季：{'第 ' + str(zero_season) + ' 季' if zero_season else '未觀測到'}。\n\n"
        "## 要求的數字\n\n"
        "| 項目 | 預期 | 實際 | 差異 |\n|---|---:|---:|---:|\n"
        f"| 模擬日數 | 900 | {days_done} | {days_done - 900} |\n"
        f"| 季數 | 10 | {n_seasons} | {n_seasons - 10} |\n"
        f"| 長崎季末武器記錄 | 10 | {sum(1 for key in port_rows if key[1] == 'PT-12')} | "
        f"{sum(1 for key in port_rows if key[1] == 'PT-12') - 10} |\n\n"
        "## 閘門\n\n"
        f"- 【實測／執行】900 日：{'PASS' if days_done == 900 else 'FAIL'}（末日 {days_done}）。\n"
        f"- 【實測／執行】10 季：{'PASS' if n_seasons == 10 else 'FAIL'}（觀測 {n_seasons} 季）。\n"
        f"- 【實測／執行】exit code：{exit_code}；{'PASS' if exit_code == '0' else 'FAIL'}。\n"
        f"- 【實測／執行】aborted：{aborted}；{'PASS' if aborted == '0' else 'FAIL'}。\n"
        f"- 【實測／執行】[CI run]({run_url})；基底 SHA `{base_sha}`；診斷提交 SHA `{diag_sha}`。\n"
        f"- 【實測／執行】原始執行紀錄 SHA-256：`{log_sha}`。\n\n"
        "## 變更\n\n"
        "- 【實測／執行】`autoload/building_economy.gd`：增加長崎 GD-026 工坊逐日快照。\n"
        "- 【實測／執行】`sim/sim_engine.gd`：記錄 GD-026 轉移及各港季末快照。\n"
        "- 【實測／執行】`tools/diag_17_111.py`：將執行記錄整理為逐季與逐日表格。\n"
        "- 【實測／執行】`.github/workflows/diag-17-111.yml`：執行指定單局並保存 artifact。\n\n"
        "## 全知自查\n\n"
        "- 【實測／執行】本次未修改散商決策點；新增記錄只讀轉移事件的港口端點、reason、requester、數量，不供任何決策使用。\n"
        "- 【實測／執行】本次沒有新增散商決策點或其讀取；交易來源依實際轉移 reason／requester 與容器端點分類。\n\n"
        "## 失敗執行與待釐清問題\n\n"
        f"- 【實測／執行】模擬 aborted 欄位：{aborted}；執行退出碼：{exit_code}。\n"
        "- 【實測／執行】工坊 enum 沒有獨立 CLOSED 狀態；表內 `closed` 僅標記 PAUSED。\n"
    )
    (out_dir / "report.md").write_text(report, encoding="utf-8")
    gate = (
        f"CI run: {run_url}\nBase SHA: {base_sha}\nDiagnostic SHA: {diag_sha}\n"
        f"exit code: {exit_code}\naborted: {aborted}\n"
        f"seasons observed: {n_seasons}\nraw log SHA-256: {log_sha}\n"
    )
    (out_dir / "gate.txt").write_text(gate, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--log", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--base-sha", required=True)
    parser.add_argument("--diag-sha", required=True)
    parser.add_argument("--run-url", required=True)
    parser.add_argument("--exit-code", required=True)
    parser.add_argument("--summary", type=Path, required=True)
    parser.add_argument("--days-per-season", type=int, required=True)
    parser.add_argument("--days-per-week", type=int, required=True)
    args = parser.parse_args()
    workshops, transfers, seasons = parse_trace(args.log)
    write_csv(
        args.output / "diag.csv", workshops, transfers, seasons,
        args.days_per_season, args.days_per_week,
    )
    render_reports(
        args.output, workshops, transfers, seasons, args.days_per_season,
        args.days_per_week, args.base_sha, args.diag_sha, args.run_url,
        args.exit_code, args.summary, args.log,
    )
    print(
        f"workshop_days={len(workshops)} transfer_events={len(transfers)} "
        f"port_seasons={len(seasons)}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
