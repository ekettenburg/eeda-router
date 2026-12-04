#!/usr/bin/env bash
# Smoke test: pic-programmer in every mode; checks score, hand-copper preservation and no new DRC.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
. "${EEDA_ENV:-$HERE/../scripts/env.sh}"      # eeda-topo reuses this test with EEDA_ENV set
cd "$ROOT"
scripts/build.sh >/dev/null
B=boards/pic-programmer/pic-programmer.kicad_pro
fail=0
check() {  # mode min_score
  line="$(build/bench "$B" --mode "$1" 2>&1 | grep '^RESULT ' | sed 's/^RESULT //')"
  python3 - "$1" "$2" "$line" <<'P' || fail=1
import json, sys
mode, mn, line = sys.argv[1], float(sys.argv[2]), sys.argv[3]
r = json.loads(line)
ok = r["score"] >= mn and (mode == "all" or (r.get("kept", 100) >= 99.9 and r.get("drcNew", 0) == 0))
print(("ok   " if ok else "FAIL ") + mode, line)
sys.exit(0 if ok else 1)
P
}
check all 90
check unrouted 90
check half 90
check "nets:VCC,VPP" 90
check "conn:/DATA-RB7#2" 90
exit $fail
