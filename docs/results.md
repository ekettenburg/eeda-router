# Results

2026-12-04, `scripts/run-parallel.sh`, mode all, eeda-router (A*, one variant)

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
