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
| `unviaMs` | 60000 | time for the via removal pass in each routing pass (up to 3 sweeps while one saves some) |
| `nopolish`, `polishMs` | false, 300000 | mode all: on the result kept, more via removal sweeps (no later than 25 min from the start), then stitch merging |
| `unviaMm` | 10 | mm of copper a removed via may cost |
| `nounviaRip` | false | via removal never rips other nets |
| `nounvNeg` | false | via removal does not negotiate ripped nets that will not go back one by one |
| `nomerge`, `mergeMm` | false, 5 | mode all, on the result kept (after polish): stitch via merging: a pour-net via with one stub from one pad goes when the pad reaches another via or through-hole pad of its net within `mergeMm` (straight or one bend); groups of 8 are undone if the fill leaves more open or DRC finds more |
| `viaMm` | 8 | a one-layer path at most this many mm longer per via saved is taken instead of one with vias |
| `negMs`, `negIters` | 60000, 400 | PathFinder negotiation budget |
| `negPen`, `negHist`, `negGrow` | 6, 2, 0.25 | PathFinder present-congestion penalty, history increment, penalty growth |
| `variants` | 3 negotiation settings | mode all, connections left open: runs from scratch with these options merged in, the best kept |
| `novariants`, `varMs` | false, 900000 | no variants; no new variant once this much time has gone |
| `noregion`, `regionMs`, `regionPour` | false, 90000, false | region rip-up after the rip-up (nets in a band around an open connection, negotiated again) |
| `nonudge`, `nudgeMm`, `nudgeMs` | false, max(5 mm, board/10), 180000 | mode all, once on the result kept: part nudge for what is still open: an unlocked part near the connection moves up to `nudgeMm` (8 directions), its signal nets and those whose copper clashes with the moved pads are routed again (pour nets lose only the part's stubs); kept only when fewer are open, courtyards stay clear, the part stays on the board and DRC finds no more. Locked parts never move |
| `nofixHops` | false | no dogleg repair of a blocked hop onto a pad |
| `noaxis` | false | pour stubs may leave a pad in any direction (default: along an elongated pad's long axis first) |
| `dbg` | false | rip-up / stitch / open-connection detail in `st.log` |

The bench takes options as `--o key=value` (repeatable), e.g. `build/bench BOARD --mode all --o passes=2 --o nounvia=true`;
`EEDA_BENCH_LOG=1` prints `st.log`.

## Result

`st.routed`, `st.failed` (names of nets with connections left open), `st.vias`, `st.log` (lines); the board `d` holds the copper. The
caller owns the undo step (`Edit.commit(d, u)` before the run in the editor) and runs the DRC afterwards.

## Compatibility

`AutoRoute.init(d, u, opts)` and `AutoRoute.step` keep their old meaning (everything that is open, `opts.only` for one net); `ToolPanels`
in eeda calls `begin` for the Route all / Route unrouted / Route net buttons.
