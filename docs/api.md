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
| `AutoRoute.solve(d, u, scope, opts) -> st` | `begin` + `step` to the end + the second pass the editor makes for leftovers |
| `AutoRoute.tune(d, st) -> lines` | length matching / skew after a run (optional) |
| `AutoRoute.ripNet(d, name)`, `ripAll(d)`, `ripScope(d, scope)` | ripping alone |
| `AutoRoute.scopeOpts(scope, opts)`, `fixedNames(d, opts)` | what `begin` builds from the scope |

`opts` (all optional): `order` ("short"|"long"), `only` (one net, older form of `nets`), `nets`, `conn`, `fixedNames`, `ripFixed`,
`nopour`, `nofanout`, `escape`, `nonarrow`, `negIters`, `negMs`, `viaCost`, `drcLog`, `notaper`.

## Result

`st.routed`, `st.failed` (names of nets with connections left open), `st.vias`, `st.log` (lines); the board `d` holds the copper. The
caller owns the undo step (`Edit.commit(d, u)` before the run in the editor) and runs the DRC afterwards.

## Compatibility

`AutoRoute.init(d, u, opts)` and `AutoRoute.step` keep their old meaning (everything that is open, `opts.only` for one net); `ToolPanels`
in eeda calls `begin` for the Route all / Route unrouted / Route net buttons.
