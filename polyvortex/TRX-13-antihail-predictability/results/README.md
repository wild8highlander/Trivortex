# TRX-13 — the committed protocols

The deterministic output of the study script: the canonical JSON protocol
[`trx13_results.json`](trx13_results.json) and, since v2.0.0, the Extended
Edition scan protocol
[`trx13_results_extended.json`](trx13_results_extended.json) — the two
numeric oracles the study README, the monographs and the reproduction
instructions quote. Nothing in this folder is hand-written.

## The canonical protocol schema

```jsonc
{
  "study": "TRX-13",                  // the study id
  "title": "...",                     // the study title
  "status": "PASS",                   // the overall verdict
  "smoke": false,                     // whether this was a --smoke run
  "runtime_s": 12.1,                  // the wall-time stamp (not a register)
  "checks": [ ... ],                  // the 22 registered checks, one entry each
  "series": { ... },                  // the plotted series (the figure source)
  "meta": { ... }                     // the full parameter snapshot + headline
}
```

## The registered checks (22 / 22 PASS)

| check | registered band | recorded | status |
|-------|-----------------|----------|:------:|
| `lagrange_rotation_rate` | deficit of 1e-8 | 4.9e-10 | PASS |
| `triangle_rigid_control` | deficit of 1e-8 | 6.1e-10 | PASS |
| `invariants_control` | deficit of 1e-10 | 9.3e-12 | PASS |
| `triangle_rigid_breathing` | deficit of 1e-8 | 0 (exact) | PASS |
| `jacobian_fd_consistency` | deficit of 1e-6 | 5.3e-10 | PASS |
| `ftle_gap_positive` | gap >= 0.005 1/t.u. | +0.0122 | PASS |
| `decorrelation_gain` | gain >= 1.5 | 1.767 | PASS |
| `breathing_crosses_confusion` | sigma90 >= 1.0a | 1.0997 | PASS |
| `control_stays_below_confusion` | <= 0.8a | 0.6170 | PASS |
| `decorrelation_horizon_band` | 8-20 min | 10.30 | PASS |
| `chaos_horizon_beyond_decision` | >= 60 min | 86.0 | PASS |
| `decorrelation_seed_robustness` | <= 0.10 | 0.0805 | PASS |
| `seeding_scaling_exact` | deficit of 1e-12 | 1.1e-16 | PASS |
| `seeding_mean_below_damage` | <= 10 mm | 8.95 mm | PASS |
| `seeding_severe_fraction_zero` | <= 0.005 | 0 | PASS |
| `seeding_damage_fraction_zero` | <= 0.005 | 0.0025 | PASS |
| `ke_reduction_exact` | 1/256 exact | 0.00390625 | PASS |
| `acoustic_monotone` | 5 strict decreases | 5 | PASS |
| `bayes_entropy_reduction` | >= 0.2 nat | 0.621 | PASS |
| `bayes_posterior_hail_truth` | >= 0.85 | 1.0 | PASS |
| `bayes_posterior_clean_truth` | <= 0.15 | 4.3e-07 | PASS |
| `protocol_bitwise_reproducible` | 0 exact | 0 | PASS |

Each check was registered — target and tolerance committed **before** the
recorded run; one-sided checks record their deficit and quote the measured
value in the note.

## The Extended Edition protocol (v2.0.0)

Written by `--extended`; carries its own ten registered checks and the scan
series. The canonical protocol is unchanged by the scan layer (except that
`--extended` enriches its eps-scan series to the seven-point grid — the four
preset points are shared, so every v1.0.0 number stays valid).

```jsonc
{
  "study": "TRX-13",
  "version": "2.0.0-extended",
  "status": "PASS",                   // the ten extended checks
  "ext_checks": [ ... ],              // the registered scan checks
  "series": {
    "eps_scan_ext":  [],              // the seven-point amplitude grid
    "lag_scan":      [],              // the symmetry-breaker scan (0..180 deg)
    "tb_scan":       [],              // the period scan (10..40 min)
    "sigma0_sweep":  [],              // the radar-quality axis (150..900 m)
    "seed_spaghetti":[],              // the decorrelation front per seed
    "kappa_dense":   [],              // the 32-point seeding law grid (1..216)
    "dsv_map":       [],              // the severe-threshold map (5..30 mm)
    "melt_shift":    [],              // the melting-shift robustness line
    "bayes_grid":    []               // the likelihood-family sweep (3 x 5 cells)
  },
  "meta": { ... }
}
```

### The extended checks (10 / 10 PASS)

| check | registered band | recorded | status |
|-------|-----------------|----------|:------:|
| `lag_zero_no_chaos_excess` | <= 0.5 x gap (0.0061) | 0.00385 | PASS |
| `tb_scan_above_floor` | >= -0.002 over floor | +0.0065 (min) | PASS |
| `eps_scan_floor_gap` | >= 0.002 over floor | 0.0066 (min) | PASS |
| `sigma0_gain_band` | >= 1.2 at every sigma0 | 1.497 (min) | PASS |
| `kappa_dense_law` | deficit of 1e-12 | 3.3e-16 | PASS |
| `ke_dense_law` | deficit of 1e-12 | 1.1e-16 | PASS |
| `dsv_map_monotone` | 0 strict increases | 0 | PASS |
| `fsv_gap_salvo` | gap >= 0.3 at 20 mm | 0.3125 | PASS |
| `melt_shift_damage_band` | <= 0.005 | 0.0025 | PASS |
| `bayes_weak_lr_separates` | >= 0.85 | 0.9309 | PASS |

The registration history — including the amplitude check the scan itself
falsified (strict monotonicity) and its honest re-registration before the
recorded rerun — is documented in the study README §9 and §19.

The companion [`trx13_plot.svg`](trx13_plot.svg) is the study's vector plot
snapshot — the same series the PNG gallery in [`../figures/`](../figures/)
renders at 300 dpi.

## Determinism and reproduction

```bash
python3 code/trx13_antihail_predictability.py                  # rewrites the canonical protocol
python3 code/trx13_antihail_predictability.py --extended       # rewrites both protocols
```

Fixed seeds (base 20261213), fixed grids, no wall-clock dependence inside
the registers. A `git diff` on this folder after a re-run must show only the
`runtime_s` stamps changing; any drift in a check value is a reproducibility
bug — open an issue with the protocol attached.
