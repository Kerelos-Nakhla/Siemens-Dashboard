#!/usr/bin/env python3
"""Load the project's workbooks into a local SQLite database, apply schema.sql,
then run every statement in queries.sql and print the results as markdown.

Usage (from the repo root):
    python3 sql/run_queries.py            # run all queries, print markdown
    python3 sql/run_queries.py --json out.json

Requirements: pandas, openpyxl (pip install pandas openpyxl)
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sqlite3
import sys

import pandas as pd

HERE = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(HERE, "..", "Data")
SCHEMA = os.path.join(HERE, "schema.sql")
QUERIES = os.path.join(HERE, "queries.sql")


def normalise(series: pd.Series) -> pd.Series:
    """Turn any date-like column into an ISO 'YYYY-MM-DD' string."""
    if series.dtype.kind in "OM":
        sample = series.dropna().astype(str).head(50)
        if len(sample) and sample.str.contains(r"\d{4}", regex=True).mean() > 0.8:
            parsed = pd.to_datetime(series, errors="coerce", format="mixed")
            if parsed.notna().mean() > 0.9:
                return parsed.dt.strftime("%Y-%m-%d")
    return series


def load(conn: sqlite3.Connection) -> dict[str, int]:
    conn.executescript(open(SCHEMA, encoding="utf-8").read())
    counts = {}
    for name in sorted(os.listdir(DATA_DIR)):
        if not name.endswith(".xlsx"):
            continue
        table = os.path.splitext(name)[0]
        df = pd.read_excel(os.path.join(DATA_DIR, name))
        df = df.apply(normalise)
        cols = [r[1] for r in conn.execute(f'PRAGMA table_info("{table}")')]
        if not cols:
            sys.exit(f"{table}: no CREATE TABLE in schema.sql")
        missing = [c for c in cols if c not in df.columns]
        if missing:
            sys.exit(f"{table}: workbook is missing {missing}")
        placeholders = ", ".join("?" for _ in cols)
        col_sql = ", ".join(f'"{c}"' for c in cols)
        rows = [tuple(None if pd.isna(v) else v for v in rec)
                for rec in df[cols].itertuples(index=False, name=None)]
        conn.executemany(f'INSERT INTO "{table}" ({col_sql}) VALUES ({placeholders})', rows)
        counts[table] = len(rows)
    return counts


def split_statements(sql: str):
    """Return [(caption, statement)] pairing each "Q<n>." comment with the SQL
    statement that follows it. Comments are removed before splitting on ';' so a
    semicolon inside a comment cannot cut a statement in half."""
    code_only = "\n".join(l for l in sql.splitlines() if not l.strip().startswith("--"))
    statements = [s.strip() for s in code_only.split(";") if s.strip()]
    captions = [l.strip().lstrip("-").strip() for l in sql.splitlines()
                if re.match(r"--\s*Q\d+\.", l.strip())]
    if len(captions) != len(statements):
        sys.exit(f"{len(captions)} captions but {len(statements)} statements in queries.sql")
    return list(zip(captions, statements))


def fmt(value):
    if value is None:
        return ""
    if isinstance(value, float):
        return f"{value:,.2f}"
    if isinstance(value, int):
        return f"{value:,}"
    return str(value)


def to_markdown(columns, rows, limit=25):
    shown = rows[:limit]
    out = ["| " + " | ".join(columns) + " |",
           "| " + " | ".join("---" for _ in columns) + " |"]
    for row in shown:
        out.append("| " + " | ".join(fmt(v) for v in row) + " |")
    if len(rows) > limit:
        out.append(f"\n_{len(rows)} rows, first {limit} shown._")
    return "\n".join(out)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", help="also write the results to this JSON file")
    args = ap.parse_args()

    conn = sqlite3.connect(":memory:")
    counts = load(conn)
    print("Loaded:", ", ".join(f"{k} ({v} rows)" for k, v in counts.items()))

    results = []
    for caption, body in split_statements(open(QUERIES, encoding="utf-8").read()):
        cur = conn.execute(body)
        columns = [d[0] for d in cur.description]
        rows = cur.fetchall()
        results.append({"caption": caption, "columns": columns,
                        "rows": [list(r) for r in rows]})
        print(f"\n### {caption}\n")
        print(to_markdown(columns, rows))

    if args.json:
        json.dump(results, open(args.json, "w", encoding="utf-8"), indent=1, default=str)


if __name__ == "__main__":
    main()
