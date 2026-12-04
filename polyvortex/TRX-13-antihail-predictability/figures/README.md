# TRX-13 — the figure set

| file | content |
|---|---|
| [`scheme_trx13.svg`](scheme_trx13.svg) | the schematic diagram: the breathing triad and the decision chain (navy-gold) |
| `fig01_cell_landscape.png` | the breathing triad in the co-moving frame, the speed field and twelve tracer worldlines |
| `fig02_decorrelation_chaos.png` | the decorrelation curves of radar-scale errors and the seven-point tangent FTLE scan |
| `fig03_intervention_sweeps.png` | the seeding law and the acoustic fragmentation sweep |
| `fig04_dynamics_bayes.png` | the invariant pinning and the Bayesian radar update |
| `fig05_scans_symmetry.png` | *extended* — the downdraft-lag scan (the switch-off test of the symmetry breaker) and the breathing-period scan |
| `fig06_seeding_dense.png` | *extended* — the dense 32-point seeding grid and the severe-threshold map |
| `fig07_bayes_robustness.png` | *extended* — the Bayesian likelihood-family sweep at five cadences |
| `fig08_forecast_register.png` | *extended* — the radar-quality axis (T_half and gain vs σ0) and the seed-to-seed decorrelation front |

The canonical files are the 300-dpi PNG renditions (3450 x 2250 px) written
by `--figures` / `--figures --extended` / `make research-figures`; the
hand-authored schematic [`scheme_trx13.svg`](scheme_trx13.svg) is committed
as SVG. The figure language is English (repository convention); the bilingual
prose lives in the README and the monographs. Every number quoted in a
caption is bound to [`../results/trx13_results.json`](../results/trx13_results.json)
(canonical panels) or [`../results/trx13_results_extended.json`](../results/trx13_results_extended.json)
(scan panels fig05–fig08). Each PNG has a committed vector `.svg` rendition
alongside.
