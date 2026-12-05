# Results

2026-12-05 (evening), `scripts/run-parallel.sh -j 2`, mode all: every board fully routed, DRC clean

```
board             mode            score   routed   total   open   vias   length    drc    kept   secs
coldfire          all             95      478      478     0      404    7634.2    0      100    512
hackrf-one        all             96.2    953      953     0      605    7191.6    0      100    696.6
lily58-pro        all             100     311      311     0      48     3776.8    0      100    104.3
pic-programmer    all             99.7    86       86      0      0      1480      0      100    1.5
mean score 97.7 over 4 run(s)
```

* Vias 480 / 835 -> 404 / 605. Stitch via merging on the result kept (a pour pad's stub goes to another via or through-hole pad of its net
  within 5 mm, its own via goes: 37 on coldfire, ~185 on hackrf-one), then `polish`: 300 s more via removal sweeps on the result kept, with
  the pours checked every 6 removals. hackrf-one is now under twice its reference (380) and earns part of the via bonus; coldfire needs
  < 378 for any.
* Both run once on the result kept: in every routing pass they cost the time the variants need, and the merged stubs sit on the top layer
  in the way of later passes (hackrf-one then ended 1 open).
* Part nudge (mode all, on the result kept, only while something is open): an unlocked part near an open connection moves up to
  max(5 mm, board / 10); locked parts never. With forced opens (`negMs=6000 negIters=150 novariants`) on coldfire it kept C114 by 0.5 mm
  (8 -> 7 open); the bench boards complete without it.
* What is left on coldfire: of 169 pour vias, 38 have stubs that do not end at a pad centre, 36 carry several stubs, 28 have no other via
  in reach, 26 are blocked; ~240 signal vias, many from the core A*'s per-layer direction preference (a via costs 8 grid steps).

2026-12-05 (later), `scripts/run-parallel.sh -j 2`, mode all: every board fully routed, DRC clean

```
board             mode            score   routed   total   open   vias   length    drc    kept   secs
coldfire          all             95      478      478     0      480    7717.6    0      100    181.8
hackrf-one        all             95      953      953     0      835    6970.5    0      100    325.4
lily58-pro        all             100     311      311     0      50     3767.6    0      100    35.5
pic-programmer    all             99.7    86       86      0      0      1480      0      100    0.8
mean score 97.4 over 4 run(s)
```

* What closed the last connections: PathFinder negotiation with 60 s / 400 iterations instead of 6 s / 150 (coldfire's first pass left 13
  open, now 1); pour stubs out of a fine-pitch pad along its long axis (a fan-out via beside the pin closed the next pins' way out); the
  stitch rip-up may take another pour net's stub when that net stays joined (coldfire QFP pin 42: a decoupling cap on one side, the +3.3V
  fan-out of pin 41 on the other); dogleg repair of a blocked hop onto a pad.
* Remaining bonus on coldfire / hackrf-one is vias: 480 / 835 against 189 / 380 count nothing until below twice the reference. The A* prices a
  via at a fixed 8 grid steps (core), and signals use the plane layers In1 / In2 too.
* When a mode-all run leaves something open, `solve` runs negotiation variants from scratch and keeps the best (`variants`, `varMs`).


2026-12-05, `scripts/run-parallel.sh -j 2`, mode all, eeda-router (A*, rip-up with pour stitching, via removal, up to 4 passes)

```
board             mode            score   routed   total   open   vias   length    drc    kept   secs
coldfire          all             89.6    476      478     2      485    8803.1    0      100    519.3
hackrf-one        all             89.8    951      953     2      735    7161.4    0      100    503.6
lily58-pro        all             100     311      311     0      50     3767.6    0      100    43.4
pic-programmer    all             99.7    86       86      0      0      1480      0      100    0.9
mean score 94.8 over 4 run(s)
```

* Peak memory: lily ~60 MB, coldfire / hackrf-one ~1 GB (was 1 GB / ~11 GB: a list of the board's records built in a function is a deep
  copy, and storing it back into the board copied every record for good; `compact()` filters in place). Big boards can run with `-j 2`.
* coldfire / hackrf-one vary between 1 and 3 open from run to run (the rip-up's time limit); the last ones are dense fan-out at the big
  QFP / BGA (a signal pair swapping one channel, a diff-pair member).
* lily58-pro `half`: 85.2 (10 open, kept 99.8, drcNew 0); the original was 85.7 (9 open, drcNew 1): the open ones are walled in by kept hand copper.

Earlier: 2026-12-04, mode all, A* one variant

```
board             mode            score   routed   total   open   vias   length    drc    kept   secs   
coldfire          all             86.4    459      478     19     355    6281.9    0      100    122.6  
hackrf-one        all             88.7    939      953     14     723    6247.2    0      100    115.5  
lily58-pro        all             97      311      311     0      137    3624.5    0      100    6.5    
pic-programmer    all             94.9    86       86      0      5      1453.4    0      100    0.5    
mean score 91.8 over 4 run(s)
```

Notes
* `total` counts every connection the eeda ratsnest has on the bare board, plane (pour) pads included (coldfire 478, hackrf-one 953), while WeaveEngine's
  own report counts 313 / 545 signal connections and leaves 62 / 55 plane pads unjoined. A run with a few open connections is therefore not
  directly comparable to "313/313"; the open ones here are mostly plane joins. Signal-only opens are in each run's log.
* Baselines (WeaveEngine, no teardrops): pic-programmer 86 conn / 0 vias / 1440 mm; lily58-pro 311 / 95 / 4686 mm; coldfire 313 / 189 / 7932 mm (820 s);
  hackrf-one 545 / 380 / 7103 mm (1148 s). No hand-routed baselines yet. The bonus only applies when a board is fully routed (pic, lily).
* Machine: 4 cores, the runs above used `-j 4` (A*) and `-j 2` (topo). Times include the topo portfolio (2 extra variants while open).
