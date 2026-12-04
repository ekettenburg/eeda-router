# TODO (eeda-router)

Scores are from `scripts/run-parallel.sh`; see docs/testing.md. Keep a line with the date and numbers when something changes.

## Quality (score)
- [ ] latest: mean 91.8 (docs/results.md): coldfire 19 open, hackrf-one 14 open (mostly plane joins), vias 355 / 723 vs WeaveEngine 189 / 380
- [ ] hand-routed baselines for the four boards (originals from the upstream projects) so the bonus compares with hand routing too
- [ ] Freerouting baselines (`reference/freerouting`, needs a JDK): `scripts/baseline.py BOARD freerouting SES`
- [ ] coldfire / hackrf-one: complete without the second pass; fewer vias (WeaveEngine: 189 / 380)
- [ ] length: shorter first pass on the dense nets (PathFinder prices long detours late)
- [ ] DRC-clean rate: count `drcNew` against the score once the DRC kinds agree with KiCad's

## Router
- [ ] fixed copper in the soft search (today the rip-up asks and the fixed net is refused afterwards; the search should not offer it)
- [ ] `conn` mode: route a specific pad pair, not the k-th open connection
- [ ] group routing: order and length-match the nets of a selection together
- [ ] time limit per scope (single trace in the interactive editor under 100 ms)
- [ ] negotiation on a region (selection) instead of the whole board
- [ ] push-and-shove integration for the last connections (move hand routing by a tolerance instead of refusing)

## Infrastructure
- [ ] CI job: `tests/smoke.sh`, then `run-parallel.sh --min` on the small boards
- [ ] Windows scripts (`*.bat`) next to the shell scripts
- [ ] core as a versioned dependency (pin the cmm-eda commit the baselines were made with)
- [ ] more boards (a 6+ layer board, a board with pairs and length groups, a board with a keep-out heavy outline)
