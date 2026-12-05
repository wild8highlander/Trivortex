# -*- coding: utf-8 -*-
"""Content pack for TRX-13 (v2.0.0 Extended Edition). Rendered by scripts/build_study_docs.py."""

PACK = {
    "meta": {
        "study_id": "TRX-13",
        "dir_name": "TRX-13-antihail-predictability",
        "title_en": (
            "Anti-Hail Predictability of the Convective Vortex Cell: "
            "Decorrelation, Chaos and the Installation Response"
        ),
        "title_ru": (
            "Антиградовая предсказуемость конвективной вихревой ячейки: "
            "декорреляция, хаос и отклик установок"
        ),
        "script": "trx13_antihail_predictability.py",
        "results_json": "trx13_results.json",
        "results_json_extended": "trx13_results_extended.json",
        "scheme_file": "scheme_trx13.svg",
        "version": "2.0.0 — Extended Edition",
        "runtime_full": "12.1 s full; +47.5 s scan layer; 59.6 s with --figures --extended",
    },
    "essence_en": (
        "The atmospheric port of the TRIVORTEX vortex model: a mature convective "
        "cell is carried as a three-vortex Kirchhoff triad (two cyclonic mesovortex "
        "circulations Γ1 = Γ2 = +1 and the rear-flank downdraft vortex Γ3 = −0.6) on "
        "the equilateral Lagrange configuration, whose rigid rotation ω = "
        "Γ_tot/(2πa²) = 0.222817 is the classical anchor shared with TRX-09. The "
        "buoyancy cycle breathes the circulations with a quarter-period phase lag of "
        "the downdraft, breaking the time-rescaling symmetry and producing genuine "
        "chaotic advection of the tracer population (hail embryos), certified by a "
        "tangent FTLE gap of +0.0122 1/t.u. over the 20-rotation window. The study "
        "certifies three forecast registers end to end: the decorrelation of "
        "radar-scale (300 m) errors (gain 1.77 at the 60-min decision mark, "
        "T_half = 10.3 min), the chaos-limited horizon ln(L/σ0)/λ = 86 min beyond "
        "the decision window, and the installation response — rocket seeding divides "
        "every grown diameter by κ_s^(1/3) (35.8 mm → 8.95 mm at κ_s = 64, impact "
        "energy exactly κ_s^(−4/3) = 1/256 of the unseeded value) and the acoustic "
        "module fragments stones above d_f = 5 mm."
    ),
    "essence_ru": (
        "Атмосферный порт вихревой модели TRIVORTEX: зрелая конвективная ячейка "
        "переносится тройкой вихрей Кирхгофа (две циклонические мезовихревые "
        "циркуляции Γ1 = Γ2 = +1 и тыловой даундрафт Γ3 = −0.6) на равносторонней "
        "лагранжевой конфигурации, жёсткое вращение которой ω = Γ_tot/(2πa²) = "
        "0.222817 — классический якорь, общий с TRX-09. Цикл плавучести дышит "
        "циркуляциями с фазовым лагом даундрафта в четверть периода, ломая "
        "симметрию перепараметризации времени и рождая подлинно хаотическую "
        "адвекцию трассеров (зародышей града), сертифицированную разрывом "
        "тангентного FTLE +0.0122 1/t.u. на окне 20 лагранжевых оборотов. "
        "Исследование сертифицирует три прогнозных регистра: декорреляцию "
        "радарных (300 м) ошибок (выигрыш 1.77 на 60-минутной отметке принятия "
        "решения, T_half = 10.3 мин), ограниченный хаосом горизонт "
        "ln(L/σ0)/λ = 86 мин за пределами окна решений и отклик установок — "
        "ракетный засев делит каждый выращенный диаметр на κ_s^(1/3) (35.8 мм → "
        "8.95 мм при κ_s = 64, энергия удара точно κ_s^(−4/3) = 1/256 от незасеянной), "
        "акустический модуль раскалывает камни выше d_f = 5 мм."
    ),
    "mission_en": [
        (
            "TRIVORTEX has always been a vortex program, and the atmosphere is the "
            "one vortex medium every reader lives inside. This study ports the "
            "classical anchor — the equilateral Kirchhoff triad of TRX-09 — to the "
            "storm scale and asks the operational question the whole program is "
            "built for: given a radar observation of a convective cell, for how long "
            "is the cell predictable, what is the probability of severe hail, and "
            "what does an anti-hail installation actually buy? The equilateral "
            "triangle rotates rigidly at ω = Γ_tot/(2πa²) = 0.222817 (verified to "
            "4.9e-10), the invariants I, H, P, Q stay pinned to 9.3e-12, and the "
            "shape stays equilateral exactly even under the breathing modulation — "
            "the Lagrange property holds for arbitrary time-dependent circulations."
        ),
        (
            "The predictability answer is deliberately two-register. The "
            "decorrelation register says the practical thing: 300-m radar errors "
            "reach half the cell in 10.3 minutes and the confusion scale L = a "
            "within the storm lifetime (σ90 = 1.10a), while the integrable control "
            "saturates below it (0.61a) — the breathing cell decorrelates, the "
            "integrable one does not, with a gain of 1.77 at the 60-min decision "
            "mark. The chaos register says the honest thing: the tangent FTLE gap "
            "over the control floor is +0.0122 1/t.u., but the chaos-limited "
            "horizon ln(L/σ0)/λ = 86 min exceeds the decision window — the anti-hail "
            "decision problem is decorrelation-limited, not chaos-limited, and the "
            "network budget should buy radar refresh cadence, not longer "
            "deterministic integrations."
        ),
    ],
    "mission_ru": [
        (
            "TRIVORTEX всегда был вихревой программой, а атмосфера — единственная "
            "вихревая среда, внутри которой живёт каждый читатель. Настоящее "
            "исследование переносит классический якорь — равностороннюю тройку "
            "Кирхгофа из TRX-09 — на масштаб грозы и задаёт операционный вопрос, "
            "ради которого строилась вся программа: дана радарная наблюдение "
            "конвективной ячейки — как долго ячейка предсказуема, какова "
            "вероятность сильного града и что реально покупает противоградовая "
            "установка? Равносторонний треугольник вращается жёстко с ω = "
            "Γ_tot/(2πa²) = 0.222817 (проверено до 4.9e-10), инварианты I, H, P, Q "
            "закреплены до 9.3e-12, а форма остаётся равносторонней точно даже под "
            "дыхательной модуляцией — свойство Лагранжа выполняется для "
            "произвольных зависящих от времени циркуляций."
        ),
        (
            "Ответ о предсказуемости намеренно двухрегистровый. Регистр "
            "декорреляции говорит практическое: радарные ошибки 300 м достигают "
            "половины ячейки за 10.3 минуты и масштаба замешательства L = a за "
            "время жизни грозы (σ90 = 1.10a), тогда как интегрируемый контроль "
            "насыщается ниже него (0.61a) — дышащая ячейка декоррелирует, "
            "интегрируемая нет, с выигрышем 1.77 на 60-минутной отметке решений. "
            "Регистр хаоса говорит честное: разрыв тангентного FTLE над полом "
            "контроля равен +0.0122 1/t.u., но ограниченный хаосом горизонт "
            "ln(L/σ0)/λ = 86 мин превышает окно решений — задача принятия "
            "антиградового решения ограничена декорреляцией, а не хаосом, и бюджет "
            "сети должен покупать частоту радарного обновления, а не более длинные "
            "детерминированные интегрирования."
        ),
    ],
    "physics_en": (
        "The reduced model is a 2-D layer of the storm's mid-level mesovortex "
        "complex. Two same-sign vortices represent the cyclonic updraft couple, "
        "the third, opposite-sign vortex represents the rear-flank downdraft "
        "circulation; the preset takes q = 0.6. The buoyancy cycle breathes all "
        "three circulations, Γ_i(t) = Γ_i(1 + ε_b cos(2πt/T_b)) for the updraft "
        "pair and with a quarter-period lag for the downdraft — the phase lag is "
        "the physical statement that the downdraft pulse follows the updraft "
        "pulse. A uniform breathing would merely reparametrize time (the exact "
        "Lagrange configuration would stay integrable); the lag is what produces "
        "genuine 1.5-degree-of-freedom chaos in the co-rotating frame. The lagged "
        "breathing also pumps a systematic drift of the cell (dP/dt = Σ Γ̇_i x_i "
        "≠ 0) at 2.1 m/s — the reduced model reproduces storm propagation. Hail "
        "embryos are passive tracers; their growth follows the continuous-"
        "accretion law dD/dt = E_c ρ_w w / (2ρ_i), a melting fraction on the fall "
        "closes the ground diameter, rocket seeding multiplies the active embryo "
        "population by κ_s (equal partition of the fixed liquid-water budget gives "
        "the exact κ_s^(−1/3) law), and the acoustic module fragments stones above "
        "d_f with efficiency η(I_ac) = 1 − exp(−I_ac/I_0). The Bayesian layer "
        "updates the ensemble prior by radar VIL flags with a fixed likelihood "
        "ratio at a 5-min cadence."
    ),
    "physics_ru": (
        "Редуцированная модель — 2-D слой мезовихревого комплекса зрелой грозы на "
        "средних уровнях. Два однознаковых вихря представляют циклоническую пару "
        "восходящего потока, третий, противоположного знака, — циркуляцию тылового "
        "даундрафта; пресет берёт q = 0.6. Цикл плавучести дышит всеми тремя "
        "циркуляциями: Γ_i(t) = Γ_i(1 + ε_b cos(2πt/T_b)) для пары восходящих "
        "потоков и с лагом в четверть периода для даундрафта — фазовый лаг есть "
        "физическое утверждение о том, что импульс даундрафта следует за импульсом "
        "восходящего потока. Однородное дыхание лишь перепараметризовало бы время "
        "(точная лагранжева конфигурация осталась бы интегрируемой); лаг — именно "
        "то, что рождает подлинный хаос с полутора степенями свободы в "
        "сопровращающейся системе отсчёта. Лаговое дыхание также накачивает "
        "систематический дрейф ячейки (dP/dt = Σ Γ̇_i x_i ≠ 0) со скоростью "
        "2.1 м/с — редуцированная модель воспроизводит распространение грозы. "
        "Зародыши града — пассивные трассеры; их рост следует закону непрерывной "
        "аккреции dD/dt = E_c ρ_w w / (2ρ_i), доля плавления на пути к земле "
        "замыкает приземный диаметр, ракетный засев умножает активную популяцию "
        "зародышей на κ_s (равный раздел фиксированного запаса жидкой воды даёт "
        "точный закон κ_s^(−1/3)), а акустический модуль раскалывает камни выше "
        "d_f с эффективностью η(I_ac) = 1 − exp(−I_ac/I_0). Байесовский слой "
        "обновляет ансамблевый прайор радарными VIL-флагами с фиксированным "
        "отношением правдоподобия на 5-минутной частоте."
    ),
    "equations": [
        "(E1) Kirchhoff equations with breathing circulations: ẋ_i = −Σ_{j≠i} Γ_j(t) (y_i − y_j)/r_ij² / 2π, ẏ_i = +Σ_{j≠i} Γ_j(t) (x_i − x_j)/r_ij² / 2π",
        "(E2) Breathing law: Γ(t) = Γ⁰ (1 + ε_b cos(2πt/T_b)) updraft pair, Γ⁰ (1 + ε_b cos(2πt/T_b − π/2)) downdraft; Γ⁰ = (1, 1, −0.6)",
        "(E3) Lagrange rotation: ω = Γ_tot/(2πa²), Γ_tot = Σ Γ_i; exact equilateral shape for arbitrary Γ_i(t)",
        "(E4) Invariants (frozen Γ): I = Σ Γ|x|², H = −(1/2π) Σ ΓΓ ln r, P = Σ Γx, Q = Σ Γy",
        "(E5) Tangent dynamics: dδ/dt = J(x_ref(t)) δ with the analytic Jacobian of the softened field u = Γ(2π)⁻¹ ẑ×(x − x_i)/(|x − x_i|² + r_c²)",
        "(E6) Continuous accretion: D(t) = D_0 + (E_c ρ_w / 2ρ_i) w τ; ground: D_g = D (1 − m_f)",
        "(E7) Seeding law: D_s = D κ_s^(−1/3); impact energy KE ∝ D⁴ → KE ratio = κ_s^(−4/3)",
        "(E8) Acoustic fragmentation: D_ac = d_f + (D − d_f)(1 − η), η = 1 − exp(−I_ac/I_0) for D ≥ d_f",
        "(E9) Bayesian update: odds ← odds × LR per scan, LR± = P(flag|hail)/P(flag|clean)",
    ],
    "preset": [
        ["a (triad side)", "3 km", "cell scale; 1 t.u. = a²/Γ = 47.368 s"],
        ["Γ1 = Γ2", "+1.9e5 m²/s", "updraft couple (unit circulation)"],
        ["Γ3", "−0.6 Γ", "rear-flank downdraft anticyclone"],
        ["ε_b / T_b / lag", "0.7 / 20 min / T_b/4", "breathing amplitude, period, downdraft lag"],
        ["r_c (soft core)", "a/3 = 1 km", "mesocyclone core regularization"],
        ["σ0 radar / L", "300 m / 3 km", "localization error / confusion scale"],
        ["E_c, ρ_w, ρ_i", "0.8, 3 g/m³, 900 kg/m³", "accretion closure"],
        ["w, τ (ensemble)", "15 ± 3 m/s, 30 ± 6 min", "updraft and dwell time"],
        ["m_f (melting)", "U(0.35, 0.65)", "fall melting loss"],
        ["κ_s grid / salvo", "{1, 8, 27, 64, 125} / 64", "embryo multiplication (cubes)"],
        ["d_f / I_0 / I grid", "5 mm / 120 dB / 110–135 dB", "acoustic module"],
        ["m_scans, LR±", "12, 5.667 / 0.176", "Bayesian radar layer"],
        ["T_run / dt / n_tr", "90 min / 0.05 t.u. / 256", "integration preset"],
        ["FTLE window / τ_ren", "20 rotations / 1 t.u.", "Benettin register"],
        ["seed base", "20261213", "deterministic reproducibility"],
        ["*Ext:* lag grid", "0…180° (6 points)", "symmetry-breaker scan"],
        ["*Ext:* T_b grid", "10…40 min (5 points)", "period scan"],
        ["*Ext:* ε grid", "0…1.0 (7 points)", "amplitude scan"],
        ["*Ext:* σ0 grid", "150…900 m (4 levels)", "radar-quality axis"],
        ["*Ext:* κ dense grid", "32 log points, 1…216", "law certification"],
        ["*Ext:* D_sv map", "5…30 mm (6 lines)", "threshold map"],
        ["*Ext:* melt shifts", "0…+0.15 (4 values)", "closure robustness"],
        ["*Ext:* LR families × m", "3 families × 5 cadences", "Bayesian sweep"],
    ],
    "mapping": [
        [
            "Equilateral triad + ω = Γ_tot/(2πa²)",
            "TRX-09 classical anchor",
            "the same Lagrange solution, mixed-sign, breathing",
        ],
        [
            "Breathing amplitude ε_b",
            "cycloring breathing ε",
            "formal analogy: both modulate a frozen equilibrium",
        ],
        [
            "Tracer pair decorrelation",
            "TRX-06 escaper channel",
            "embryos ejected to the ground carry the energy",
        ],
        [
            "Equal partition of liquid water",
            "TRX-02 Manley–Rowe budgets",
            "fixed invariant budget shared among modes/embryos",
        ],
        [
            "Tangent FTLE of the breathing cell",
            "Theorem 3.1 choreography",
            "the breathing perturbs the exact three-vortex dance",
        ],
        [
            "Bayesian radar layer",
            "program discipline",
            "registered priors, fixed likelihoods, no tuned numbers",
        ],
    ],
    "checks_table": [
        ["lagrange_rotation_rate", "0", "1e-8", "4.9e-10"],
        ["triangle_rigid_control", "0", "1e-8", "6.1e-10"],
        ["invariants_control", "0", "1e-10", "9.3e-12"],
        ["triangle_rigid_breathing", "0", "1e-8", "0 (exact)"],
        ["jacobian_fd_consistency", "0", "1e-6", "5.3e-10"],
        ["ftle_gap_positive", "≥ 0.005", "one-sided", "0 (measured +0.0122)"],
        ["decorrelation_gain", "≥ 1.5", "one-sided", "0 (measured 1.767)"],
        ["breathing_crosses_confusion", "σ90 ≥ 1.0a", "one-sided", "0 (measured 1.0997)"],
        ["control_stays_below_confusion", "≤ 0.8a", "band", "0.6170"],
        ["decorrelation_horizon_band", "8–20 min", "band", "10.30"],
        ["chaos_horizon_beyond_decision", "≥ 60 min", "one-sided", "0 (measured 86.0)"],
        ["decorrelation_seed_robustness", "≤ 0.10", "band", "0.0805"],
        ["seeding_scaling_exact", "0", "1e-12", "1.1e-16"],
        ["seeding_mean_below_damage", "≤ 10 mm", "one-sided", "0 (measured 8.95 mm)"],
        ["seeding_severe_fraction_zero", "≤ 0.005", "band", "0"],
        ["seeding_damage_fraction_zero", "≤ 0.005", "band", "0.0025"],
        ["ke_reduction_exact", "κ_s^(−4/3) = 1/256", "1e-12", "0.003906"],
        ["acoustic_monotone", "5 strict decreases", "exact", "5"],
        ["bayes_entropy_reduction", "≥ 0.2 nat", "one-sided", "0 (measured 0.621)"],
        ["bayes_posterior_hail_truth", "≥ 0.85", "one-sided", "1.0 (deficit 2e-9)"],
        ["bayes_posterior_clean_truth", "≤ 0.15", "band", "4.3e-07"],
        ["protocol_bitwise_reproducible", "0", "exact", "0"],
    ],
    "checks_ext_table": [
        ["lag_zero_no_chaos_excess", "<= 0.5 x gap (0.0061)", "0.00385"],
        ["tb_scan_above_floor", ">= -0.002 over floor", "+0.0065 (min)"],
        ["eps_scan_floor_gap", ">= 0.002 over floor", "0.0066 (min)"],
        ["sigma0_gain_band", ">= 1.2 at every sigma0", "1.497 (min)"],
        ["kappa_dense_law", "deficit of 1e-12", "3.3e-16"],
        ["ke_dense_law", "deficit of 1e-12", "1.1e-16"],
        ["dsv_map_monotone", "0 strict increases", "0"],
        ["fsv_gap_salvo", "gap >= 0.3 at 20 mm", "0.3125"],
        ["melt_shift_damage_band", "<= 0.005", "0.0025"],
        ["bayes_weak_lr_separates", ">= 0.85", "0.9309"],
    ],
    "extended_en": (
        "The Extended Edition v2.0.0 doubles the evidence base without touching a "
        "single canonical number. Five registered scans: the downdraft-lag scan "
        "switches the symmetry breaker off and on (lag 0 deg sits only +0.0038 over "
        "the control floor - a uniform breathing is a time reparametrization, and "
        "the chaos register dies with the mechanism); the period scan 10-40 min and "
        "the seven-point amplitude scan 0-1.0 keep every point above the floor while "
        "recording the +/-0.004 finite-window fluctuations as context; the "
        "radar-quality axis sigma0 = 150-900 m delivers the observing-system "
        "dividend (T_half 22.0 -> 2.4 min, a ninefold return on a sixfold error "
        "reduction) with the gain never leaving the 1.50-1.77 corridor; the "
        "Bayesian likelihood-family sweep shows the weakest sensor (0.7/0.3) still "
        "separating both truths within twelve scans (0.9309 / 0.0151, 0.456 nat). "
        "The installation layer is doubled too: the equal-partition and "
        "kappa^(-4/3) laws are certified to ~1e-16 on 32 log-spaced points up to "
        "kappa_s = 216, the threshold map 5-30 mm shows the salvo clearing every "
        "line >= 15 mm, and the melting-shift line holds the damage fraction "
        "<= 0.0025 under shifts up to +0.15. Ten extended registered checks, all "
        "PASS; four new 300-dpi figures (fig05-fig08); a second committed protocol "
        "results/trx13_results_extended.json."
    ),
    "extended_ru": (
        "Расширенное издание v2.0.0 удваивает доказательную базу, не трогая ни "
        "одного канонического числа. Пять зарегистрированных сканов: скан по лагу "
        "даундрафта выключает и включает breaker симметрии (лаг 0° садится всего "
        "+0.0038 над полом контроля — однородное дыхание есть перепараметризация "
        "времени, и регистр хаоса умирает вместе с механизмом); скан по периоду "
        "10–40 мин и семиточечный скан по амплитуде 0–1.0 держат каждый пункт над "
        "полом, записывая флуктуации конечного окна ±0.004 как контекст; ось "
        "качества радара σ0 = 150…900 м даёт диведенд системы наблюдения "
        "(T_half 22.0 → 2.4 мин, девятикратная отдача на шестикратное снижение "
        "ошибки) при выигрыше, не выходящем из коридора 1.50–1.77; скан семей "
        "правдоподобия показывает, что слабейший сенсор (0.7/0.3) разделяет обе "
        "истины за двенадцать сканов (0.9309 / 0.0151, 0.456 нат). Слой установок "
        "тоже удвоен: законы равного раздела и κ^(−4/3) сертифицированы до ~1e-16 "
        "на 32 лог-точках до κ_s = 216, карта порогов 5–30 мм показывает, что залп "
        "очищает каждую линию ≥ 15 мм, а линия сдвига плавления держит долю "
        "повреждений ≤ 0.0025 при сдвигах до +0.15. Десять расширенных "
        "зарегистрированных проверок, все PASS; четыре новые 300-dpi фигуры "
        "(fig05–fig08); второй закоммиченный протокол "
        "results/trx13_results_extended.json."
    ),
    "bibtex": [
        "@book{kirchhoff1876,",
        "  author    = {Kirchhoff, Gustav},",
        "  title     = {Vorlesungen ueber mathematische Physik: Mechanik},",
        "  publisher = {Teubner},",
        "  address   = {Leipzig}, year = {1876}}",
        "",
        "@article{aref1979,",
        "  author  = {Aref, Hassan},",
        "  title   = {Motion of three vortices},",
        "  journal = {Physics of Fluids},",
        "  year    = {1979}, volume = {22}, pages = {393--400}}",
        "",
        "@article{lorenz1963,",
        "  author  = {Lorenz, Edward N.},",
        "  title   = {Deterministic nonperiodic flow},",
        "  journal = {Journal of the Atmospheric Sciences},",
        "  year    = {1963}, volume = {20}, pages = {130--141}}",
        "",
        "@book{dennis1980,",
        "  author    = {Dennis, Arnett S.},",
        "  title     = {Weather Modification by Cloud Seeding},",
        "  publisher = {Academic Press}, year = {1980}}",
        "",
        "@article{vonnegut1947,",
        "  author  = {Vonnegut, Bernard},",
        "  title   = {The nucleation of ice formation by silver iodide},",
        "  journal = {Journal of Applied Physics},",
        "  year    = {1947}, volume = {18}, pages = {593--595}}",
        "",
        "@article{benettin1980,",
        "  author  = {Benettin, Gianluca and Galgani, Luigi and Giorgilli, Antonio and Strelcyn, Jean-Marie},",
        "  title   = {Lyapunov characteristic exponents for smooth dynamical systems and",
        "             for Hamiltonian systems; a method for computing all of them. Part {II}: numerical application},",
        "  journal = {Meccanica},",
        "  year    = {1980}, volume = {15}, pages = {21--30}}",
        "",
        "@book{ott1993,",
        "  author    = {Ott, Edward},",
        "  title     = {Chaos in Dynamical Systems},",
        "  publisher = {Cambridge University Press}, year = {1993}}",
    ],
}
