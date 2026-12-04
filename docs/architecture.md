# Architecture of the A* router

`src/AutoRoute.cmm` is a time-sliced state machine: `init` builds the work list, `step(d, st, ms)` runs for at most `ms` milliseconds and
returns the progress (1.0 = done), so the editor keeps drawing while it works. Everything reads the same constraint data as the
interactive router and the DRC (`Drc.classTable`: net-class width, clearance, via size/drill; pin current ratings raise widths to IPC-2221).

## Pipeline

1. **init** (`init`): bring the model up to date (`Sync.after`), build the obstacle store (`Drc.buildObs`: pads, tracks, vias, keep-outs,
   board edge, filled pours), make pours that the stackup asks for (`Zones.ensurePours`), narrow nets that must reach pads their class
   width cannot reach (`narrowNets`), fan out fine-pitch pads (`fanout`, `escape`), then take the open connections from the ratsnest
   (`Rats.compute`, which already counts pours as joined) and order them: pairs, high-current/wide nets, matched groups, the rest short
   first (`priority`, `orderSign`).
2. **first pass** (`step`): each connection goes through `routeOne` (native multi-layer A* `Route.nat`: 8-direction moves on a pitch grid,
   exact clearance against the obstacle store, vias, a cost for turns and for vias) or, for differential pairs, `routePair`/`routePair3`
   (coupled traces). `commit` lays the result and updates the store.
3. **negotiated congestion** (`negBegin` / `negSlice` / `negEnd`): what is still open is routed again by the native PathFinder
   (`Obs.negCreate`/`negStep`): all open connections at once, shared resources get a rising price until the conflicts go away. Resumable in
   time slices. The better of "before" and "after" (open count, then vias, then length) is kept.
4. **rip-up** (`ripup`): for a connection that is still open, a soft search names the nets in its way (`blockers`), those are removed
   (`ripCopper`), the connection is routed, the removed nets go back in the queue. Nets ripped before cost more next time (history).
   Copper that was on the board before the run is **fixed**: it is never ripped (see below).
5. **finish** (`fin`): `pruneVias` (a via whose traces are all on one layer is taken out, as WeaveEngine's `_drawn`), `taper` (nets routed
   narrow to reach fine pads are widened again where clearance allows), `stitchPad` (pour nets: a pad the pour does not reach gets a stub
   and a via), `prune` (stubs in the air).
6. **restarts** (`restarts`): route everything again with the failed connections first; the best result is kept.
7. **tune** (`tune`, `meander`): matched-length groups and pair skew get meanders afterwards.

## Fixed copper

`begin` records the nets that have copper on the board once the scope's own nets are ripped (`fixedNames`). `ripup`, `prune` and
`pruneVias` do not touch those nets, and the from-scratch negotiation restores the starting copper (`snap0`). So routing the unrouted
connections of a hand-routed board leaves the hand routing as it is. `opts.ripFixed = true` lets the rip-up take it too (a last resort
for boards that cannot be completed otherwise). The bench reports `kept`: the share of the starting tracks that are still byte-identical.

## Files and what they own

| file | role |
|---|---|
| `AutoRoute.cmm` | the pipeline above, the scope API |
| `Route.cmm` | thin cmm wrappers for the native search in the eeda core (`Obs`: obstacle store, `Route.nat`, `corridor`, `negotiate`) |
| `ExtRoute.cmm` | exports DSN + KiCad files, runs WeaveEngine as a process, reads its SES back (`SesIn`) |
| `SesIn.cmm` | Specctra session reader |
| `Score.cmm` | everything the benches share |

The native obstacle store and search live in the eeda core (`native/eda_native.cpp`: `Obs`, `Pour`, `Hm`); only the topological router
(eeda-topo) has native code of its own.
