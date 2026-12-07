"""Summarize every benchmark CSV in results/ as a text table.

Prints the table and also writes:
  results/summary.txt   the same table, for pasting into a report
  results/summary.csv   the same data, for Excel

Usage:  python summarize_results.py
"""

import csv
import re

from common import RESULTS_DIR, QUERY_SETS

FILE_PATTERN = re.compile(r"^q(\d+)_([a-z0-9]+)\.csv$")


def as_float(value):
    try:
        return float(value)
    except (TypeError, ValueError):
        return None


def load_rows():
    """Read every q<N>_<set>.csv into a list of summary rows."""
    rows = []
    for path in RESULTS_DIR.glob("q*_*.csv"):
        match = FILE_PATTERN.match(path.name)
        if not match:
            continue
        query_num, file_set = int(match.group(1)), match.group(2)

        with open(path, newline="", encoding="utf-8") as f:
            for r in csv.DictReader(f):
                status = r.get("status") or "ok"
                mean = as_float(r.get("mean_seconds"))
                median = as_float(r.get("median_seconds"))
                rows.append({
                    "query": query_num,
                    "set": r.get("query_set") or file_set,
                    "engine": r["engine"],
                    "sf": int(r["scale"]),
                    "success": "yes" if status == "ok" else f"no ({status})",
                    "min": as_float(r.get("min_seconds")),
                    "max": as_float(r.get("max_seconds")),
                    # Older CSVs only recorded the median, so fall back to it
                    "avg": mean if mean is not None else median,
                    "avg_is_median": mean is None and median is not None,
                })

    set_order = {name: i for i, name in enumerate(QUERY_SETS)}
    rows.sort(key=lambda r: (r["query"], set_order.get(r["set"], 99),
                             r["sf"], r["engine"]))
    return rows


def fmt_seconds(value, mark=""):
    return "-" if value is None else f"{value:.3f}{mark}"


def build_table(rows):
    headers = ["Query", "Set", "Engine", "SF", "Success",
               "Min (s)", "Max (s)", "Avg (s)"]
    body = [[f"Q{r['query']}", r["set"], r["engine"], str(r["sf"]),
             r["success"], fmt_seconds(r["min"]), fmt_seconds(r["max"]),
             fmt_seconds(r["avg"], "*" if r["avg_is_median"] else "")]
            for r in rows]

    widths = [max(len(h), *(len(row[i]) for row in body))
              for i, h in enumerate(headers)]
    right = {3, 5, 6, 7}  # numeric columns are right-aligned

    def line(cells):
        return "  ".join(c.rjust(w) if i in right else c.ljust(w)
                         for i, (c, w) in enumerate(zip(cells, widths)))

    lines = [line(headers), "  ".join("-" * w for w in widths)]
    previous_query = None
    for r, row in zip(rows, body):
        if previous_query is not None and r["query"] != previous_query:
            lines.append("")  # blank line between queries
        lines.append(line(row))
        previous_query = r["query"]

    if any(r["avg_is_median"] for r in rows):
        lines += ["", "* median: this CSV was made before the average was recorded"]
    return "\n".join(lines)


def write_csv(rows):
    out = RESULTS_DIR / "summary.csv"
    with open(out, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["query", "query_set", "engine", "scale", "success",
                         "min_seconds", "max_seconds", "avg_seconds"])
        for r in rows:
            writer.writerow([f"Q{r['query']}", r["set"], r["engine"], r["sf"],
                             r["success"], r["min"], r["max"], r["avg"]])
    return out


rows = load_rows()
if not rows:
    raise SystemExit(f"No result CSVs (q<N>_<set>.csv) found in {RESULTS_DIR}")

table = build_table(rows)
print(table)

txt_file = RESULTS_DIR / "summary.txt"
txt_file.write_text(table + "\n", encoding="utf-8")
csv_file = write_csv(rows)
print(f"\nSaved {txt_file} and {csv_file}")
