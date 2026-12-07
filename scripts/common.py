"""Shared paths and helpers for the TPC-H benchmark scripts."""

from pathlib import Path

# Project root (this file lives in <root>/scripts/)
ROOT = Path(__file__).resolve().parent.parent

DATA_DIR = ROOT / "data"
QUERY_DIR = ROOT / "queries"
RESULTS_DIR = ROOT / "results"

SCALES = [1, 10]
ENGINES = ["sqlite", "duckdb"]

TABLES = [
    "region", "nation", "supplier", "customer",
    "part", "partsupp", "orders", "lineitem"
]

# Each engine has its own SQL dialect (e.g. date arithmetic differs)
ENGINE_QUERY_DIRS = {
    "sqlite": QUERY_DIR,
    "duckdb": QUERY_DIR / "duckdb",
}


def db_path(sf, engine):
    """Path to the database file for a scale factor and engine."""
    return DATA_DIR / f"tpch_sf{sf}.{engine}"


def load_query(query_num, engine):
    """Read the SQL text of query `query_num` in `engine`'s dialect."""
    path = ENGINE_QUERY_DIRS[engine] / f"q{query_num}.sql"
    return path.read_text(encoding="utf-8")


def available_queries():
    """Query numbers that have a file for every engine."""
    available = sorted(
        int(p.stem[1:]) for p in QUERY_DIR.glob("q*.sql")
        if p.stem[1:].isdigit()
        and all((d / p.name).exists() for d in ENGINE_QUERY_DIRS.values())
    )
    if not available:
        raise SystemExit(
            f"No query files (q1.sql, q2.sql, ...) in {QUERY_DIR}"
        )
    return available


def prompt_query_number(action="benchmark"):
    """Ask the user for ONE TPC-H query; re-prompt until valid."""
    available = available_queries()

    while True:
        choice = input(
            f"Which TPC-H query would you like to {action}? "
            f"({available[0]}-{available[-1]}): "
        ).strip().lower().removeprefix("q")

        if choice.isdigit() and int(choice) in available:
            return int(choice)

        print(f"Invalid choice '{choice}'. Enter a number from "
              f"{available[0]} to {available[-1]}.")


def prompt_query_numbers(action="benchmark"):
    """Ask for one or more queries; re-prompt until valid.

    Accepts: '6', 'q6', '1,3,5', '1 3 5', 'q1 q3', 'odd', 'even', 'all'.
    """
    available = available_queries()

    while True:
        raw = input(
            f"Which TPC-H queries would you like to {action}? "
            f"(e.g. 6 | 1,3,5 | odd | even | all; "
            f"{available[0]}-{available[-1]}): "
        )
        keyword = raw.strip().lower()

        if keyword == "all":
            return available
        if keyword == "odd":
            return [n for n in available if n % 2 == 1]
        if keyword == "even":
            return [n for n in available if n % 2 == 0]

        parts = [p.strip().removeprefix("q")
                 for p in keyword.replace(",", " ").split()]
        if parts and all(p.isdigit() and int(p) in available for p in parts):
            # Keep the order typed, drop duplicates
            return list(dict.fromkeys(int(p) for p in parts))

        print(f"Invalid input '{raw.strip()}'. Use numbers from "
              f"{available[0]} to {available[-1]}, or odd / even / all.")
