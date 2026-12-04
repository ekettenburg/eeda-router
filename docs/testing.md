# Testing

## One run

```sh
build/bench boards/lily58-pro/lily58-pro.kicad_pro [--mode MODE] [--baseline FILE] [--ses FILE] [--out routed.kicad_pcb]
```

Prints progress lines and one `RESULT {json}` line (board, engine, mode, score, base, bonus, routed, total, open, vias, length, drc, drcNew,
kept, secs). Modes:

| mode | start state | what is routed |
|---|---|---|
| `all` (default) | no copper | everything |
| `unrouted` | the board as given | what is open |
| `half` | `weave.ses` laid on the board, every 3rd net's copper removed | the open rest; the other nets must stay identical (`kept` = 100) |
| `nets:A,B` | `weave.ses` laid on | nets A and B ripped up and routed again (one trace, or a group) |
| `conn:NET#k` | `weave.ses` laid on | net NET ripped up, only its k-th open connection routed |
| `info` | - | prints the nets with their connection counts (to pick names for `nets:` / `conn:`) |
| `measure:FILE` | session FILE laid on the bare board | nothing; prints the board's open/vias/length/drc |

`EEDA_BENCH_DRC=1` prints the first design-rule messages and their kinds.

## All boards, all cores

```sh
scripts/run-parallel.sh                         # every board, mode all, one process per core
scripts/run-parallel.sh -j 4 -m all -m half -m 'nets:GND,VCC' -b lily58-pro -b pic-programmer
scripts/run-parallel.sh --min 90                # exit 1 when the mean score is below 90 (CI)
scripts/run-parallel.sh -- --classic            # arguments after -- go to the bench program
```

Largest boards start first. Logs are in `results/<timestamp>/`, `results/latest.jsonl` has the last run, and the table is printed at the end.
Each run is one single-threaded process; hackrf-one needs a few GB, so `-j` should respect the memory.

## Smoke test

`tests/smoke.sh` builds, routes pic-programmer in every mode and checks the invariants (score at least 90, `kept` 100 for partial modes,
no new DRC): a minute on one core.

## Baselines

`scripts/baseline.py BOARD_DIR weave SES LOG [seconds]` after running WeaveEngine:

```sh
weaveengine boards/NAME/NAME.dsn -o boards/NAME/weave.ses --no-teardrops --no-ses-arcs --quiet > weave.log
scripts/baseline.py boards/NAME weave boards/NAME/weave.ses weave.log
```
