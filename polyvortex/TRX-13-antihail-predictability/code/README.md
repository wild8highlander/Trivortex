# TRX-13 — the executable study

[`trx13_antihail_predictability.py`](trx13_antihail_predictability.py) is the
single-script study of **Anti-Hail Predictability of the Convective Vortex
Cell** — a deterministic `numpy` program that computes every register of the
study, checks it against its registered tolerance bands and writes the
committed JSON protocols into [`../results/`](../results/).

## The four modes

```bash
python3 code/trx13_antihail_predictability.py                       # full run: statistics + JSON protocol
python3 code/trx13_antihail_predictability.py --smoke               # the CI smoke: seconds, status PASS required
python3 code/trx13_antihail_predictability.py --figures             # the full run + the 300-dpi figure set
python3 code/trx13_antihail_predictability.py --figures --extended  # + the scan layer + fig05-08
```

- **default** — the complete computation; every canonical registered check is
  evaluated and the protocol is written;
- **`--smoke`** — the CI mode: the same code paths at coarse resolution,
  deterministic, seconds of wall time, preset-scaled bands (documented in
  the script header);
- **`--figures`** — the full run plus the regeneration of the four canonical
  panels of [`../figures/`](../figures/) at 300 dpi;
- **`--extended`** — the v2.0.0 Extended Edition scan layer: five registered
  parameter scans (downdraft lag, breathing period, seven-point amplitude,
  radar-quality σ0 axis, Bayesian likelihood families), the dense 32-point
  seeding grid, the severe-threshold map and the melting-shift line, with ten
  extended checks written to `../results/trx13_results_extended.json` and, in
  combination with `--figures`, the four scan panels fig05–fig08. Composable
  with `--smoke`; without `--extended` the canonical output is byte-identical
  to v1.0.0.

The smoke bands are preset-scaled and documented; the committed protocols are
always the full run. The full run completes in about 12 s, the scan layer in
about 48 s; smoke in under 5 s including `--extended`.

## The structure of the script

| Block | Role |
|---|---|
| `gamma_t` | the breathing law with the quarter-period downdraft lag |
| `jacobian_entries`, `jacobian` | the analytic Jacobian of the softened field |
| `rhs_tangent`, `rhs_pairs` | the joint RHS: vortices + tracers (+ tangent vectors) |
| `run_ftle`, `run_pairs` | the tangent FTLE and finite-pair decorrelation registers |
| `hail_ensemble`, `seeding`, `acoustic`, `ground` | the SI growth and intervention layer |
| `bayes_update`, `entropy` | the Bayesian radar layer |
| `run_extended`, `make_figures_extended` | the Extended Edition scan engine and its gallery |
| `add` / `addx` | the registered-check protocol helpers (value / target / tolerance / verdict) |
