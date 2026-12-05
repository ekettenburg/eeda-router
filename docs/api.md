# API

All calls take the board `d` (the eeda document), a user/state map `u` holding the obstacle store (`{"obs": Obs.create()}`), a **scope** and
the router **options**.

## Scope

```
{"mode": "all"}                                  rip up every track and via, route every connection
{"mode": "unrouted"}                             keep all copper, route what is open (hand routing stays)
{"mode": "nets",  "nets": ["A", "B"]}            rip up these nets and route them again: one trace is a net of two pads,
                                                  a group is several nets
{"mode": "conn",  "nets": ["A"], "conn": k}      rip up net A, route only its k-th open connection (ratsnest order)
```

## Calls

| call | what |
|---|---|
| `AutoRoute.begin(d, u, scope, opts) -> st` | rips what the scope says, marks the remaining copper fixed, returns the state for `step` |
| `AutoRoute.step(d, st, ms) -> progress` | one time slice; call until it returns 1.0 |
| `AutoRoute.solve(d, u, scope, opts) -> st` | `begin` + `step` to the end + further passes (`passes`) for leftovers |
| `AutoRoute.tune(d, st) -> lines` | length matching / skew after a run (optional) |
| `AutoRoute.ripNet(d, name)`, `ripAll(d)`, `ripScope(d, scope)` | ripping alone |
| `AutoRoute.scopeOpts(scope, opts)`, `fixedNames(d, opts)` | what `begin` builds from the scope |

`opts` (all optional): `order` ("short"|"long"), `only` (one net, older form of `nets`), `nets`, `conn`, `fixedNames`, `ripFixed`,
`nopour`, `nofanout`, `escape`, `nonarrow`, `negIters`, `negMs`, `viaCost`, `drcLog`, `notaper`, and:

| option | default | what |
|---|---|---|
| `passes` | 4 | solve passes at most; another runs while connections are open and the last pass left fewer |
| `ripMs` | 60000 | time for one rip-up phase |
| `nocascade` | false | a net ripped by the rip-up that cannot be routed again does not rip what is in its way in turn |
| `stitchMm` | 6 | how far from a cut-off pour pad a via site for its stub may be |
| `nounvia` | false | skip the via removal pass |
| `unviaMs` | 60000 | time for the via removal pass |
| `unviaMm` | 10 | mm of copper a removed via may cost |
| `nounviaRip` | false | via removal never rips other nets |
| `viaMm` | 8 | a one-layer path at most this many mm longer per via saved is taken instead of one with vias |
| `dbg` | false | rip-up / stitch / open-connection detail in `st.log` |

The bench takes options as `--o key=value` (repeatable), e.g. `build/bench BOARD --mode all --o passes=2 --o nounvia=true`;
`EEDA_BENCH_LOG=1` prints `st.log`.

## Result

`st.routed`, `st.failed` (names of nets with connections left open), `st.vias`, `st.log` (lines); the board `d` holds the copper. The
caller owns the undo step (`Edit.commit(d, u)` before the run in the editor) and runs the DRC afterwards.

## Compatibility

`AutoRoute.init(d, u, opts)` and `AutoRoute.step` keep their old meaning (everything that is open, `opts.only` for one net); `ToolPanels`
in eeda calls `begin` for the Route all / Route unrouted / Route net buttons.
