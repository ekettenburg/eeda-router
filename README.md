# eeda-router

The A* auto-router of [eeda](https://github.com/ekettenburg/cmm-eda), written in [cmm](https://github.com/ekettenburg/cmm), as a
repository of its own: it runs standalone on KiCad boards, is scored 0-100 against reference routers, and is included by eeda (and by
[eeda-topo](https://github.com/ekettenburg/eeda-topo), whose topological router falls back to it).

* **Router** (`src/AutoRoute.cmm`, `src/Route.cmm`): native-assisted A* over the board with exact clearance, net-class widths and via sizes,
  fan-out/escape, priority order, rip-up and reroute, negotiated congestion (PathFinder), restarts, differential pairs, length tuning,
  tapering, stub/via pruning, pour joins.
* **Scopes**: route everything, only what is open (hand-routed copper stays), one net or a group of nets (rip up and redo), or a single
  connection. See [docs/api.md](docs/api.md).
* **Bench** (`Bench.cmm`, `src/Score.cmm`): routes a board and prints a score from 0 to 100. [docs/scoring.md](docs/scoring.md)
* **Boards** (`boards/`): pic-programmer, lily58-pro, coldfire, hackrf-one with reference baselines. [docs/testing.md](docs/testing.md) Latest scores: [docs/results.md](docs/results.md).
* **References** (`reference/`): WeaveEngine and Freerouting as git submodules, for comparison only (both GPL; nothing is copied from them).

## Quick start

```sh
# next to this repo: cmm (compiler), cmm-gui (build driver + native layer), cmm-eda (the eeda core: board model, KiCad reader, DRC)
git clone https://github.com/ekettenburg/cmm-eda ../cmm-eda      # if you have none
(cd ../cmm-eda && ./fetch_deps.sh)                                 # Clipper2 etc., once
scripts/build.sh                                                   # -> build/bench
build/bench boards/pic-programmer/pic-programmer.kicad_pro         # one board, prints a RESULT line
scripts/run-parallel.sh                                            # all boards on all cores, prints a table and the mean score
scripts/run-parallel.sh -m all -m half -m 'nets:col1,col2' -b lily58-pro
```

`EEDA_CORE` and `CMM_GUI` point at the checkouts if they are not siblings of this repo (see `scripts/env.sh`).

## Layout

```
Bench.cmm              command line: route one board, print RESULT {...}
src/AutoRoute.cmm      the router and its scope API (begin / step / solve)
src/Route.cmm          cmm side of the native A* (obstacle store calls, corridor, negotiation)
src/ExtRoute.cmm       runs an external router (WeaveEngine) through Specctra DSN/SES
src/SesIn.cmm          Specctra session reader (lines, arcs, vias)
src/Score.cmm          loading, partial-board preparation, measuring, scoring, the shared bench command line
boards/<name>/         board, project, DSN, weave.ses (reference session), baseline.json
scripts/               build, run-parallel, report, baseline, env
docs/                  architecture, api, scoring, testing, integration, results
reference/             WeaveEngine, freerouting (submodules)
tests/                 smoke test, ExtRoute test
TODO.md                open work
```

The obstacle store (`Obs`), DRC, ratsnest, board model and file readers are **not** in this repository: they belong to the eeda core
(`core/` is a link to the cmm-eda checkout). See [docs/integration.md](docs/integration.md) for how the pieces fit.

## License

CC0 1.0 (public domain dedication) for the code in this repository. The boards keep the licences of the designs they come from
(`boards/LICENSES`, `boards/README.md`). The reference routers are GPL and live in their own repositories, linked as submodules.
