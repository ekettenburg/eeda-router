# Scoring (0-100)

```
score = 90 * routed / total  +  bonus
bonus = 10 * (f_length + f_vias) / 2     only when routed == total, else 0
```

* **total**: the connections the run has to make. For `all`, `unrouted` and `half` that is every connection that is open when the run
  starts (pours count as joined, as in eeda's ratsnest); for `nets:` it is the open connections of those nets; for `conn:` it is 1.
* **routed**: total minus the connections still open after the run (measured with the same ratsnest; pours are refilled first).
  All routed is 90.
* **bonus**: from 90 to 100 by length and vias against the **reference**: the better of the hand routing and the best example router
  (`baseline.json`; only references that completed the board count, the smallest length and the smallest via count of them).

  ```
  rho_length = ref_length / length                      rho_vias = (ref_vias + 1) / (vias + 1)
  f = clamp((rho - 0.5) / 0.5, 0, 1)                    twice as bad or worse = 0, as good or better = 1
  ```
  Without a reference the bonus is 0 (a board with no baseline tops out at 90).

So 90 means "routed everything", 100 means "routed everything with no more copper and vias than the reference". A router that beats the
reference on one figure and loses on the other lands in between.

## Reported next to the score (not part of it)

`drc` (track/via design-rule messages after the run), `drcNew` (more than before the run: the hand routing a half-routed board starts with
may not be clean), `kept` (percentage of the starting tracks still identical: hand routing must survive `unrouted`/`half`/`nets:`/`conn:`),
`secs`, `vias`, `length`. A DRC-dirty result is a failed result even where the score does not say so; `scripts/run-parallel.sh` prints the
column, and CI should look at it (`drcNew` > 0 or `kept` < 100 fail a partial-board run).

## Baselines (`boards/<name>/baseline.json`)

```json
{"weave": {"total": 311, "open": 0, "complete": true, "vias": 95, "length": 4686.3, "source": "..."},
 "hand":  {"open": 0, "complete": true, "vias": 120, "length": 4100.0}}
```

Figures are the reference router's own: WeaveEngine's report for connections routed and the session counted by `scripts/baseline.py` for
length and vias, so a reference is not marked down for how eeda reads its copper. WeaveEngine runs without teardrops and with curves written
as chords (teardrops are copper added after routing and would inflate the length). The hand-routed originals are not in the board files; add
`hand` with `scripts/baseline.py` when you have them.

Known limits of the score: it does not weigh copper on plane layers, trace width, or clearance margins; the plane nets of coldfire count
as connections here while WeaveEngine leaves 62 plane pads unjoined (that is a score *against* the reference, deliberately).
