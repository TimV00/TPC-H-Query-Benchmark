import sqlite3
import duckdb
import time
import statistics
import csv
import threading
import hashlib
import datetime
from decimal import Decimal, ROUND_HALF_UP

from common import (
    SCALES, ENGINES, RESULTS_DIR,
    db_path, load_query, prompt_query_numbers,
)

RUNS = 5
TIMEOUT = 1200  # seconds allowed for any single execution (warm-up or timed run)


def _normalize(value):
    """Make SQLite and DuckDB values comparable (Decimal vs float, date vs str)."""
    if isinstance(value, (float, Decimal)):
        # Snap away float noise (233906.66499999 vs 233906.665) then round half-up
        snapped = Decimal(f"{float(value):.4f}")
        return str(snapped.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP))
    if isinstance(value, (datetime.date, datetime.datetime)):
        return value.isoformat()
    return str(value)


def summarize(rows):
    """Row count plus a short fingerprint of the result, not the data itself."""
    # Sorted so that tied rows (e.g. equal revenue) hash the same whichever
    # order the engine returned them in; ORDER BY ties are not deterministic.
    lines = sorted("|".join(_normalize(v) for v in row) for row in rows)
    digest = hashlib.sha256()
    for line in lines:
        digest.update(line.encode("utf-8"))
        digest.update(b"\n")
    return len(rows), digest.hexdigest()[:16]


class QueryTimeout(Exception):
    pass


def run_with_timeout(con, query, timeout):
    """Run query; interrupt it from another thread if it exceeds timeout."""
    timed_out = threading.Event()

    def stop():
        timed_out.set()
        con.interrupt()

    timer = threading.Timer(timeout, stop)
    timer.start()
    try:
        return con.execute(query).fetchall()
    except Exception:
        if timed_out.is_set():
            raise QueryTimeout(f"exceeded {timeout}s")
        raise
    finally:
        timer.cancel()


def connect(engine, path):
    if engine == "sqlite":
        return sqlite3.connect(f"{path.as_uri()}?mode=ro", uri=True)
    con = duckdb.connect(str(path), read_only=True)
    con.execute("SET threads = 1")
    con.execute("SET memory_limit = '16GB'")
    return con


def benchmark_one(query_num, sf, engine):
    """Benchmark one query/scale/engine; never raises (except Ctrl+C)."""
    row = {
        "engine": engine, "scale": sf, "query": f"Q{query_num}",
        "status": "ok", "error": "",
        "median_seconds": None, "min_seconds": None,
        "max_seconds": None, "row_count": None, "result_hash": "",
    }
    con = None

    try:
        query = load_query(query_num, engine)
        con = connect(engine, db_path(sf, engine))

        run_with_timeout(con, query, TIMEOUT)  # warm-up

        times = []
        reference_result = None
        for i in range(RUNS):
            start = time.perf_counter()
            result = run_with_timeout(con, query, TIMEOUT)
            elapsed = time.perf_counter() - start

            if reference_result is None:
                reference_result = result
            elif result != reference_result:
                raise ValueError("Inconsistent query results")

            times.append(elapsed)
            print(f"Run {i+1}: {elapsed:.4f}s")

        row_count, result_hash = summarize(reference_result)
        row.update(
            median_seconds=statistics.median(times),
            min_seconds=min(times),
            max_seconds=max(times),
            row_count=row_count,
            result_hash=result_hash,
        )

    except QueryTimeout as e:
        row.update(status="timeout", error=str(e))
        print(f"  TIMEOUT: {e}")
    except Exception as e:
        row.update(status="error", error=f"{type(e).__name__}: {e}")
        print(f"  FAILED: {type(e).__name__}: {e}")
    finally:
        if con is not None:
            con.close()

    return row


RESULTS_DIR.mkdir(exist_ok=True)

for query_num in prompt_query_numbers("benchmark"):
    results = []

    for sf in SCALES:
        for engine in ENGINES:
            print(f"\nTesting Q{query_num} on {engine} SF{sf}")
            results.append(benchmark_one(query_num, sf, engine))

    output_file = RESULTS_DIR / f"q{query_num}_baseline.csv"
    with open(output_file, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=results[0].keys())
        writer.writeheader()
        writer.writerows(results)
    print(f"\nQ{query_num} done. Results saved to {output_file}")

print("\nBenchmark complete.")
