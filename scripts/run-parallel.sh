#!/usr/bin/env bash
# Run the bench over boards and modes on several cores and print the scores.
#
#   scripts/run-parallel.sh [-j JOBS] [-m MODE]... [-b BOARD]... [-t SECONDS] [-- BENCH ARGS]
#
#   -j JOBS     processes at a time (default: number of cores; one board is one single-threaded process, mind the memory: hackrf-one peaks ~2-7 GB)
#   -m MODE     bench mode, repeatable (default: all). e.g. -m all -m half -m nets:col1,col2 -m conn:VCC#0
#   -b BOARD    board directory name under boards/, repeatable (default: every board)
#   -t SECONDS  time limit for one run (default 1800)
#   --min SCORE exit 1 when the mean score is below SCORE (for CI)
#   after --    arguments handed to the bench program, e.g. -- --classic --portfolio 0
#
# Results: results/<timestamp>/*.log (full logs), results/<timestamp>/results.jsonl, results/latest.jsonl
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
. "${EEDA_ENV:-$HERE/env.sh}"      # eeda-topo points EEDA_ENV at its own env.sh and reuses this script
cd "$ROOT"
JOBS="$(nproc 2>/dev/null || echo 4)"; MODES=(); BOARDS=(); LIMIT=1800; MIN=""
while [ $# -gt 0 ]; do
  case "$1" in
    -j) JOBS="$2"; shift 2;;
    -m) MODES+=("$2"); shift 2;;
    -b) BOARDS+=("$2"); shift 2;;
    -t) LIMIT="$2"; shift 2;;
    --min) MIN="$2"; shift 2;;
    --) shift; break;;
    -h|--help) sed -n '2,16p' "$0"; exit 0;;
    *) echo "unknown option $1" >&2; exit 2;;
  esac
done
EXTRA=("$@")
[ ${#MODES[@]} -eq 0 ] && MODES=(all)
# biggest boards first so the long runs start early
[ ${#BOARDS[@]} -eq 0 ] && BOARDS=(hackrf-one coldfire lily58-pro pic-programmer)
[ -x build/bench ] || "$ROOT/scripts/build.sh"
STAMP="$(date +%Y%m%d-%H%M%S)"; OUT="results/$STAMP"; mkdir -p "$OUT"
export OUT LIMIT
run_one() {  # board mode extra...
  board="$1"; mode="$2"; shift 2
  tag="${board}__$(echo "$mode" | tr -c 'A-Za-z0-9_.-' '_')"
  f="boards/$board/$board.kicad_pro"; [ -f "$f" ] || f="boards/$board/$board.kicad_pcb"
  timeout "$LIMIT" build/bench "$f" --mode "$mode" "$@" > "$OUT/$tag.log" 2>&1
  rc=$?
  if ! grep -q '^RESULT ' "$OUT/$tag.log"; then
    echo "RESULT {\"board\":\"$board\",\"mode\":\"$mode\",\"score\":0,\"error\":\"no result (exit $rc)\"}" >> "$OUT/$tag.log"
  fi
}
export -f run_one
echo "running ${#BOARDS[@]} board(s) x ${#MODES[@]} mode(s) on $JOBS process(es) -> $OUT"
for b in "${BOARDS[@]}"; do for m in "${MODES[@]}"; do printf '%s\0%s\0' "$b" "$m"; done; done \
  | xargs -0 -n 2 -P "$JOBS" bash -c 'run_one "$0" "$1" '"$(printf '%q ' "${EXTRA[@]}")"
grep -h '^RESULT ' "$OUT"/*.log | sed 's/^RESULT //' > "$OUT/results.jsonl"
cp "$OUT/results.jsonl" results/latest.jsonl
python3 "$HERE/report.py" "$OUT/results.jsonl" ${MIN:+--min "$MIN"}
