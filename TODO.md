# TODO (eeda-router)

Scores are from `scripts/run-parallel.sh`; see docs/testing.md. Keep a line with the date and numbers when something changes.

## Quality (score)
- [ ] latest 2026-12-05: mean 94.8 (docs/results.md): coldfire 2 open, hackrf-one 2 open (signal fan-out at the big parts); was 91.8 (19 / 14 open)
- [ ] coldfire / hackrf-one: the last 1-3 connections (pair swapping one channel; diff-pair member in the rip-up); then vias (485 / 735 vs 189 / 380) count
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
