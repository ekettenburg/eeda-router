#!/usr/bin/env python3
"""Print the RESULT lines of a run as a table; exit 1 if the mean score is below --min."""
import json, sys

def main():
    path = sys.argv[1]
    mn = None
    if "--min" in sys.argv:
        mn = float(sys.argv[sys.argv.index("--min") + 1])
    rows = [json.loads(l) for l in open(path) if l.strip()]
    rows.sort(key=lambda r: (r.get("board", ""), r.get("mode", "")))
    cols = [("board", 16), ("mode", 14), ("score", 6), ("routed", 7), ("total", 6), ("open", 5), ("vias", 5), ("length", 8), ("drc", 5), ("kept", 5), ("secs", 7)]
    print("  ".join(c.ljust(w) for c, w in cols))
    for r in rows:
        print("  ".join(str(r.get(c, "-")).ljust(w) for c, w in cols) + (("  " + r["error"]) if "error" in r else ""))
    mean = sum(r.get("score", 0) for r in rows) / max(1, len(rows))
    print("mean score %.1f over %d run(s)" % (mean, len(rows)))
    if mn is not None and mean < mn:
        print("below the minimum %.1f" % mn)
        sys.exit(1)

main()
