# Using eeda-router from eeda

## Layout in the main project

```
cmm-eda/
  routers/eeda-router/     this repository (submodule)
  routers/eeda-topo/       the topological router (submodule; it has its own link to this repo, which the main project does not use)
```

`eeda.sh` (and the other build scripts) put `routers/eeda-router/src` and `routers/eeda-topo/src` on `CMMGUI_PATH`, so `use AutoRoute;`,
`use TopoRoute;` resolve exactly as before the split. Initialise the submodules without `--recursive`:
`git submodule update --init routers/eeda-router routers/eeda-topo`.

## Direction of the dependency

The router repositories need the eeda core (board model, KiCad reader, DRC, obstacle store, ratsnest); the core must not need the routers
to be present to be understood, only to be linked. In standalone mode the core is `core/` (a link to a cmm-eda checkout, made by
`scripts/env.sh`, `EEDA_CORE` overrides). The core is not a submodule of the router repositories: that would be a cycle.

Interfaces the core calls (keep them stable):

* `AutoRoute.begin / step / solve / tune / ripNet / ripAll` (docs/api.md), `ExtRoute.engine/available/start/done/finish/runSync`;
* `AutoRoute.init(d, u, opts)` for the older callers (agent CLI, auto-place cost estimate, tests).

Interfaces the router calls in the core: `Doc`, `Net`, `Geo`, `Drc` (`classTable`, `buildObs`, `check`, `lookup`, `widthFor*`), `Obs` (native
store), `Rats`, `Sync`, `Zones`, `Shove` (chain/anchored helpers), `Edit` (tags), `Colors`, `Hm`, `Mx`, `Host`.

## Editor flows

| button | call |
|---|---|
| Route all | `AutoRoute.begin(d, u, {"mode": "all"}, params)` |
| Route unrouted | `begin(..., {"mode": "unrouted"}, ...)` |
| Route net / selected traces / group | `begin(..., {"mode": "nets", "nets": [...]}, ...)` |
| Route one connection | `begin(..., {"mode": "conn", "nets": [net], "conn": k}, ...)` |

then `step` per frame; the editor makes its undo step before `begin` and runs the DRC after the last step.
