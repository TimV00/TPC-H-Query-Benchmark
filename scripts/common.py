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

# Each query set has its own folder; inside it, each engine has its own
# SQL dialect (e.g. date arithmetic differs). A set only needs the queries
# that were rewritten, and a query may exist for just one engine.
QUERY_SETS = {
    "baseline": {"sqlite": QUERY_DIR,
                 "duckdb": QUERY_DIR / "duckdb"},
    "claude":   {"sqlite": QUERY_DIR / "claude",
                 "duckdb": QUERY_DIR / "claude" / "duckdb"},
    "chatgpt":  {"sqlite": QUERY_DIR / "chatgpt",
                 "duckdb": QUERY_DIR / "chatgpt" / "duckdb"},
}

# Baseline dirs, kept for scripts that only use the original queries
ENGINE_QUERY_DIRS = QUERY_SETS["baseline"]


def db_path(sf, engine):
    """Path to the database file for a scale factor and engine."""
    return DATA_DIR / f"tpch_sf{sf}.{engine}"


def query_path(query_num, engine, query_set="baseline"):
    """Path of query `query_num` in `engine`'s dialect within a query set."""
    return QUERY_SETS[query_set][engine] / f"q{query_num}.sql"


def load_query(query_num, engine, query_set="baseline"):
    """Read the SQL text of query `query_num` in `engine`'s dialect."""
    return query_path(query_num, engine, query_set).read_text(encoding="utf-8")


def available_queries(query_set="baseline", require_all_engines=False):
    """Query numbers in a set that have a file for any (or every) engine."""
    found = {}
    for engine, d in QUERY_SETS[query_set].items():
        for p in d.glob("q*.sql"):
            if p.stem[1:].isdigit():
                found.setdefault(int(p.stem[1:]), set()).add(engine)
    needed = set(QUERY_SETS[query_set]) if require_all_engines else None
    return sorted(n for n, engines in found.items()
                  if needed is None or engines >= needed)


def prompt_query_sets():
    """Ask which query sets to run, e.g. 'baseline claude' or 'all'."""
    names = list(QUERY_SETS)
    while True:
        raw = input(f"Which query sets? ({', '.join(names)} or all) [all]: ")
        parts = raw.replace(",", " ").lower().split()
        if not parts or parts == ["all"]:
            return names
        if all(p in QUERY_SETS for p in parts):
            return list(dict.fromkeys(parts))
        print(f"Invalid input '{raw.strip()}'. Choose from {names} or 'all'.")


def prompt_query_number(action="benchmark"):
    """Ask the user for ONE baseline TPC-H query; re-prompt until valid."""
    available = available_queries("baseline", require_all_engines=True)
    if not available:
        raise SystemExit(f"No query files (q1.sql, q2.sql, ...) in {QUERY_DIR}")

    while True:
        choice = input(
            f"Which TPC-H query would you like to {action}? "
            f"({available[0]}-{available[-1]}): "
        ).strip().lower().removeprefix("q")

        if choice.isdigit() and int(choice) in available:
            return int(choice)

        print(f"Invalid choice '{choice}'. Enter a number from "
              f"{available[0]} to {available[-1]}.")


def prompt_query_numbers(action="benchmark", available=None):
    """Ask for one or more queries; re-prompt until valid.

    Accepts: '6', 'q6', '1,3,5', '1 3 5', 'q1 q3', 'odd', 'even', 'all'.
    `available` limits the choices (default: baseline queries).
    """
    if available is None:
        available = available_queries("baseline", require_all_engines=True)
    if not available:
        raise SystemExit("No query files found for the chosen query sets.")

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
