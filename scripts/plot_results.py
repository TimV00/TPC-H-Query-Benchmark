"""Summarize and plot every benchmark CSV in results/.

Writes:
  results/summary.csv      one row per query / set / engine / scale factor
  results/summary_plot.png average time per query (bars) with min-max range,
                           one panel per scale factor, log scale

Usage:  python plot_results.py
Needs:  pip install matplotlib
"""

import csv
import re

try:
    import matplotlib
    matplotlib.use("Agg")  # write files only, no window needed
    import matplotlib.pyplot as plt
    from matplotlib.patches import Patch
except ImportError:
    raise SystemExit("matplotlib is not installed. Run: pip install matplotlib")

from common import RESULTS_DIR, SCALES, ENGINES, QUERY_SETS

FILE_PATTERN = re.compile(r"^q(\d+)_([a-z0-9]+)\.csv$")

# Categorical palette, fixed order: one color per engine/query-set pair
PALETTE = ["#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac", "#008a17",
           "#8a63d2", "#c4473a"]
TEXT = "#1f1f1f"
MUTED = "#6b6b6b"
GRID = "#e6e6e6"


def as_float(value):
    try:
        return float(value)
    except (TypeError, ValueError):
        return None


def load_rows():
    """Read every q<N>_<set>.csv into a list of summary rows."""
    rows = []
    for path in sorted(RESULTS_DIR.glob("q*_*.csv")):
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
                    "query_number": query_num,
                    "query_set": r.get("query_set") or file_set,
                    "engine": r["engine"],
                    "scale": int(r["scale"]),
                    "success": "yes" if status == "ok" else "no",
                    "status": status,
                    "error": r.get("error") or "",
                    "min_seconds": as_float(r.get("min_seconds")),
                    "max_seconds": as_float(r.get("max_seconds")),
                    # Older CSVs only recorded the median, so fall back to it
                    "avg_seconds": mean if mean is not None else median,
                    "avg_note": "" if mean is not None or median is None
                                else "median (mean not recorded)",
                })
    return rows


def write_summary(rows):
    out = RESULTS_DIR / "summary.csv"
    fields = ["query_number", "query_set", "engine", "scale", "success",
              "status", "error", "min_seconds", "max_seconds", "avg_seconds", "avg_note"]
    order = {name: i for i, name in enumerate(QUERY_SETS)}
    rows = sorted(rows, key=lambda r: (r["query_number"], r["scale"],
                                       order.get(r["query_set"], 99),
                                       r["engine"]))
    with open(out, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)
    return out


def plot(rows):
    queries = sorted({r["query_number"] for r in rows})
    present_sets = {r["query_set"] for r in rows}
    sets = [s for s in QUERY_SETS if s in present_sets] + \
           sorted(present_sets - set(QUERY_SETS))
    series = [(e, s) for s in sets for e in ENGINES
              if any(r["engine"] == e and r["query_set"] == s for r in rows)]
    colors = {key: PALETTE[i % len(PALETTE)] for i, key in enumerate(series)}
    lookup = {(r["query_number"], r["engine"], r["query_set"], r["scale"]): r
              for r in rows}

    scales = [sf for sf in SCALES if any(r["scale"] == sf for r in rows)]
    fig, axes = plt.subplots(len(scales), 1, squeeze=False,
                             figsize=(max(8, 0.9 * len(queries) * len(series) / 2 + 3),
                                      4.2 * len(scales)))
    timeout_re = re.compile(r"exceeded (\d+(?:\.\d+)?)s")
    successful = [r for r in rows if r["success"] == "yes" and r["avg_seconds"]]
    limits = [float(m.group(1)) for r in rows
              if (m := timeout_re.search(r.get("error") or ""))]
    y_low = min((r["min_seconds"] or r["avg_seconds"]) for r in successful) / 2
    y_top = max([(r["max_seconds"] or r["avg_seconds"]) for r in successful]
                + limits)
    y_high = y_top * 8

    for ax, sf in zip(axes[:, 0], scales):
        for qi, q in enumerate(queries):
            # Only the series that ran this query, centred on the tick
            here = [k for k in series if (q, k[0], k[1], sf) in lookup]
            width = 0.8 / max(len(here), 1)
            for i, (engine, qset) in enumerate(here):
                x = qi - 0.4 + width * (i + 0.5)
                r = lookup[(q, engine, qset, sf)]
                color = colors[(engine, qset)]
                if r["success"] == "yes" and r["avg_seconds"]:
                    ax.bar(x, r["avg_seconds"] - y_low, bottom=y_low,
                           width=width * 0.9, color=color, zorder=2)
                    lo, hi = r["min_seconds"], r["max_seconds"]
                    if lo is not None and hi is not None:
                        ax.plot([x, x], [lo, hi], color=TEXT, lw=1, zorder=3)
                else:
                    # Failed: hatched bar up to the time limit if known
                    m = timeout_re.search(r.get("error") or "")
                    top = float(m.group(1)) if m else y_top
                    ax.bar(x, top - y_low, bottom=y_low, width=width * 0.9,
                           facecolor="none", edgecolor=color, hatch="//",
                           lw=1, zorder=2)
                    ax.text(x, top * 1.3, r["status"], rotation=90,
                            ha="center", va="bottom", fontsize=7, color=MUTED)

        ax.set_yscale("log")
        ax.set_ylim(y_low, y_high)
        ax.set_xticks(range(len(queries)))
        ax.set_xticklabels([f"Q{q}" for q in queries], color=TEXT)
        ax.set_ylabel("seconds (log scale)", color=MUTED)
        ax.set_title(f"Scale factor {sf}", loc="left", color=TEXT,
                     fontsize=11, fontweight="bold")
        ax.grid(axis="y", color=GRID, lw=0.8, zorder=0)
        ax.tick_params(colors=MUTED, length=0)
        for side in ("top", "right", "left"):
            ax.spines[side].set_visible(False)
        ax.spines["bottom"].set_color(GRID)

    handles = [Patch(color=colors[k], label=f"{k[0]} / {k[1]}") for k in series]
    handles.append(Patch(facecolor="none", edgecolor=MUTED, hatch="//",
                         label="failed / timeout"))
    fig.legend(handles=handles, loc="upper right", ncol=min(4, len(handles)),
               frameon=False, fontsize=9)
    fig.suptitle("TPC-H query time: average with min–max range",
                 x=0.01, ha="left", color=TEXT, fontsize=13, fontweight="bold")
    fig.tight_layout(rect=(0, 0, 1, 0.93))

    out = RESULTS_DIR / "summary_plot.png"
    fig.savefig(out, dpi=150)
    plt.close(fig)
    return out


rows = load_rows()
if not rows:
    raise SystemExit(f"No result CSVs (q<N>_<set>.csv) found in {RESULTS_DIR}")

summary_file = write_summary(rows)
plot_file = plot(rows)

failed = [r for r in rows if r["success"] == "no"]
print(f"Read {len(rows)} results from {RESULTS_DIR}")
print(f"Summary table: {summary_file}")
print(f"Chart:         {plot_file}")
if failed:
    print(f"{len(failed)} failed or timed out:")
    for r in failed:
        print(f"  Q{r['query_number']} {r['query_set']} {r['engine']} "
              f"SF{r['scale']}: {r['status']}")
if any(r["avg_note"] for r in rows):
    print("Note: some CSVs predate mean_seconds; their avg_seconds is the median.")
