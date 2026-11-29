#!/usr/bin/env python3
"""C6: byte-compare OFF vs INT after stripping summary.csv elapsed_ms."""
from __future__ import annotations

import hashlib
import sys
from pathlib import Path

FILES = [
    "summary.csv",
    "season_ports.csv",
    "season_cells.csv",
    "trader_summary.csv",
]


def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def strip_elapsed(text: str) -> str:
    lines = text.splitlines()
    if not lines:
        return text
    hdr = lines[0].split(",")
    try:
        idx = hdr.index("elapsed_ms")
    except ValueError:
        return text if text.endswith("\n") else text + "\n"
    out = []
    for line in lines:
        cols = line.split(",")
        if len(cols) > idx:
            del cols[idx]
        out.append(",".join(cols))
    return "\n".join(out) + "\n"


def load(path: Path, name: str) -> bytes:
    p = path / name
    raw = p.read_bytes()
    if name == "summary.csv":
        return strip_elapsed(raw.decode("utf-8")).encode("utf-8")
    return raw


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: info_c6_compare.py INT_DIR OFF_DIR")
        return 2
    a = Path(sys.argv[1])
    b = Path(sys.argv[2])
    all_eq = True
    print("info_c6_compare.py")
    print(f"INT={a}")
    print(f"OFF={b}")
    for name in FILES:
        pa = a / name
        pb = b / name
        if not pa.is_file() or not pb.is_file():
            print(f"{name}: 缺 int_exists={pa.is_file()} off_exists={pb.is_file()}")
            all_eq = False
            continue
        ba = load(a, name)
        bb = load(b, name)
        ha = sha256_bytes(ba)
        hb = sha256_bytes(bb)
        eq = ha == hb
        all_eq = all_eq and eq
        print(f"{name}: equal={eq} int={ha} off={hb} int_bytes={len(ba)} off_bytes={len(bb)}")
    print(f"C6_BYTE_IDENTICAL={all_eq}")
    return 0 if all_eq else 1


if __name__ == "__main__":
    raise SystemExit(main())
