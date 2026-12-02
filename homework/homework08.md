# Homework 08

Using the built-in dataset `datasets::ChickWeight`, complete the following:

1. **Exploratory Visualization & Iterative Model Building via LOOCV:**
   * Explore and visualize `weight` trajectories over `Time` across `Diet` and individual `Chick`s, noting any unbalanced group sizes (early dropouts) and variation at `Time = 0`.
   * Implement a LOOCV (Leave-One-Chick Out) comparison function that computes pointwise log-predictive densities ($\log p(y_i \mid y_{-i})$) and reports both the estimated ELPD difference (`ELPD_Diff`) and its standard error (`SE_Diff`).
   * Use it to compare three models: random slope only `(0 + Time | Chick)`, random intercept and random slope `(1 + Time | Chick)`, and the best model you can find that also includes Diet (but keeps the random Time slope on Chick). Which one is best?

2. **Shrinkage Comparison (No Pooling vs. Partial Pooling):**
   * Compare individual `Chick` growth slopes (`Time`) estimated by an unpooled fixed-effects interaction model against the partially pooled random slopes of the best model.
   * What happens to growt rate estimate for Chick number 18 that has only 2 observations?

3. **Model Diagnostics & Consequences of Violations:**
   * Evaluate your final mixed model using `DHARMa` simulated residuals, across `Time`, `Diet`, and `Chick`.
   * Assess group-level influence across `Chick`s using `lme4::influence()`.

---

## Required Project Structure

```text
erm-portfolio-[student_id]/hw-08/
├── hw-08.Rproj              # Mandatory project root anchor
└── hw-08-report.qmd         # Main reproducible Quarto report
```

Allowed additional packages:

```text
tidyverse
here::here() for paths
patchwork
lme4
DHARMa
```

To receive a **PASS** in initial screening:

* The project opens cleanly via `hw-08.Rproj` with no absolute path calls.
* `.qmd` renders to completion in reasonable time and with zero errors.
* The generated output is a clean, 1-page PDF document containing whatever you feel is essential for communicating your work and results.