---
title: 'Lecture Takeaway: Linear Mixed Models'
output:
  html_document:
    df_print: paged
---

> *"Anterograde amnesia is bad for learning about the world."*
>
> — **Richard McElreath**, *Statistical Rethinking* (2020), on why models should share information across clusters rather than treat every group as a blank slate.

---

### Why Linear Mixed Models (LMMs)? Two Motivating Cases

Real-world datasets are often not just a collection of independent, identically distributed rows. Observations are grouped, measured repeatedly on the same subjects, or distributed across unbalanced categories. When we ignore this grouping or try to model it naively with standard linear models, we will fail to appropriately model the parameters (and their uncertainty) or be unable to predict or new, unseen observations:

#### Case 1: Pseudoreplication

Suppose an ecologist studies whether soil warming has a positive impact on plant height. For each site $j = 1, \dots, J$, warming is either applied or not ($x_j \in \{0, 1\}$), and plant height $y_{ij}$ is measured on each of $n_j$ plants $i = 1, \dots, n_j$ within each site. Our parameter of interest is the effect of applying warming, $\beta_{\text{warm}}$, and we also want to predict plant height at a new, previously unsampled site.

**Trying a simple linear model first:** Fitting $y_{ij} = \beta_0 + \beta_{\text{warm}} x_j + \epsilon_{ij}$, $\epsilon_{ij} \sim \mathcal{N}(0, \sigma^2)$, treats all $\sum_j n_j$ plants as independent replicates, ignoring that plants sharing a site also share microclimate, herbivory, and soil history. Because pseudoreplicates are positively correlated within sites, the LM treats $n_j$ correlated plants as $n_j$ independent pieces of information about the site-level predictor $x_j$. Standard errors for $\beta_{\text{warm}}$ are artificially shrunk, often leading to a false-positive finding, especially when variability between sites is large. Furthermore, predictive intervals for a new site underestimate between-site uncertainty.

**Adding site as a fixed predictor:** Giving each site its own fixed intercept, $y_{ij} = \beta_{\text{site}, j} + \beta_{\text{warm}} x_j + \epsilon_{ij}$, absorbs all between-site variation and removes within-site correlation. However, it immediately creates two failures:

  1. *Cannot model the parameter of interest:* Because soil warming $x_j$ is constant within each site, $x_j$ is **perfectly collinear** with the site indicators (warming is simply the difference between warmed and unwarmed site intercepts). The regression cannot separate the effect of warming from site identity, so $\beta_{\text{warm}}$ is unidentifiable.
  2. *Cannot predict for new observations in unseen sites:* A model with fixed dummy parameters $\beta_{\text{site}, 1}, \dots, \beta_{\text{site}, J}$ has no parameter for an unseen site $J+1$.

**How an LMM solves it:** By modeling site offsets as random draws from a population distribution, $y_{ij} = \beta_0 + \beta_{\text{warm}} x_j + u_j + \epsilon_{ij}$ with $u_j \sim \mathcal{N}(0, \tau_0^2)$, the model separates within-site plant variance $\sigma^2$ from between-site variance $\tau_0^2$. This yields valid uncertainty for $\beta_{\text{warm}}$ at the true effective sample size (driven by $J$ sites rather than $\sum_j n_j$ plants). It can also produces predictive distributions for plants at a new site, by first drawing the effect of that site from $\mathcal{N}(0, \tau_0^2)$ and then applying within site noise $\mathcal{N}(0, \sigma^2)$.

The first two attempts represent two extremes: sharing a single parameter ($\beta_0$) across all clusters (**complete pooling**), or estimating a separate, independent parameter for each cluster (**no pooling**). No pooling fails to share information across similar clusters, which inflates estimation uncertainty for individual clusters (and cannot predict for unseen ones). Complete pooling swings to the opposite extreme: it buys apparent precision by ignoring genuine differences between clusters, which introduces bias and artificially understates uncertainty when observations within clusters are correlated. The mixed model sits between these two extremes (**partial pooling**): it allows for cluster-specific parameters, but connects them hierarchically by assuming they are drawn from a common distribution.

#### Case 2: Repeated Measurements and Individual Trajectories (Random Slopes)

Suppose we track $J$ patients repeatedly over time $t_{ij}$ under a treatment or exposure, observing a response $y_{ij}$. Each subject starts at a different baseline *and* responds at a different rate over time. We want to infer the population-average trajectory ($\beta_0, \beta_1$), quantify how strongly individual trajectories vary across subjects, and predict both future measurements for an existing subject and the trajectory distribution for a new subject.

**Trying a standard LM first:** Fitting $y_{ij} = \beta_0 + \beta_1 t_{ij} + \epsilon_{ij}$ assumes every subject shares the exact same intercept and slope. It cannot model subject-specific trajectory heterogeneity, distorts population-level standard errors by ignoring within-subject dependence, and cannot predict subject-specific future observations for an existing individual.

**Trying a fixed-effect interaction LM instead:** Fitting separate intercepts and slopes per subject, $y_{ij} = \beta_{0,j} + \beta_{1,j} t_{ij} + \epsilon_{ij}$, uses $2J$ parameters and runs into the same two issues:

  1. *Cannot model the parameter of interest cleanly:* It estimates $J$ disconnected slopes and will overfit subjects with only a few measurements.
  2. *Cannot predict for new subjects:* Having learned nothing about the cross-subject distribution of intercepts and slopes, it cannot generate  predictions for a brand-new subject $J+1$.
  
**How an LMM solves it:** An HMM with random intercepts and random slopes,
  $$y_{ij} = (\beta_0 + u_{0,j}) + (\beta_1 + u_{1,j}) t_{ij} + \epsilon_{ij}, \qquad \begin{pmatrix} u_{0,j} \\u_{1,j} \end{pmatrix} \sim \mathcal{N}\!\left(\mathbf{0}, \Sigma\right),$$
  explicitly models both the population-average trajectory $(\beta_0, \beta_1)$ and the joint variance–covariance matrix $\Sigma$ of individual departures. Well-sampled subjects retain individualized trajectory forecasts, while subjects with few observations are pulled towards the population mean (*shrinkage*).

---

### LMMs, Fixed Effects, and Random Effects

For a **Linear Mixed Model (LMM)** with $N$ total observations across clusters, we write:
$$y = X\beta + Z u + \epsilon, \qquad u \sim \mathcal{N}(\mathbf{0}, G), \quad \epsilon \sim \mathcal{N}(\mathbf{0}, R), \quad u \perp \epsilon,$$
where:

* $y \in \mathbb{R}^N$ is the response vector.
* $X \in \mathbb{R}^{N \times p}$ is the fixed-effects design matrix and $\beta \in \mathbb{R}^p$ is the vector of **fixed effects**. These are deterministic, population-level parameters shared across all clusters. 
* $Z \in \mathbb{R}^{N \times q}$ is the random-effects design matrix and $u \in \mathbb{R}^q$ is the vector of **random effects** with covariance matrix $G$ (typically block-diagonal across independent clusters, with cluster-level covariance $\Sigma$).
* $\epsilon \in \mathbb{R}^N$ represents observation-level errors with covariance $R$ (typically $R = \sigma^2 I_N$).

Note that for non-Gaussian responses (counts, binary outcomes, rates), we can use a **Generalized Linear Mixed Model (GLMM)** which extends a LLM with a different likelihood and a link function, exactly as the GLM extends a LM.

#### Estimation: MLE vs. REML

Gaussian Linear Mixed Models (LMMs) can be estimated using either Maximum Likelihood Estimation (MLE) or Restricted Maximum Likelihood (REML):

* **MLE** maximizes the marginal log-likelihood $\ell(\beta, G, R \mid y)$ **jointly** over both fixed effects ($\beta$) and variance–covariance parameters ($G, R$).
* **REML** separates the two steps: it first transforms the data into linear combinations orthogonal to the fixed-effects design matrix $X$ (effectively factoring out $\beta$), estimates $(G, R)$ from this restricted likelihood, and then plugs in $(\hat{G}, \hat{R})$ to obtain $\hat{\beta}$.

Because REML projects out $X$, two models with different fixed effects are evaluated on different transformed data. Therefore, REML likelihoods, AIC, and likelihood-ratio tests cannot compare models with different fixed effects. Note, however, that LOOCV compares predictive densities on the same held-out raw data, so comparing REML models with different fixed effects via LOOCV is valid. Also note that exact REML relies on Gaussian linear algebra and does not generalize cleanly to non-Gaussian GLMMs, so these typically use MLE.

Because MLE ignores the degrees of freedom spent estimating $\beta$, it systematically underestimates within-cluster variance (dividing roughly by $N$ instead of $N - p$) and especially between-cluster variance  when the number of clusters $J$ is small relative to the number of cluster-level fixed parameters. *(For example, with $J = 10$ sites, an intercept, and $3$ site-level covariates, MLE effectively divides between-site variation by $10$ instead of $10 - 4 = 6$, shrinking variance by $40\%$ or more.)* When the number of clusters is moderately large relative to the cluster-level fixed effects *(for example $J = 50\text{–}100$ sites with $1\text{–}3$ site-level covariates, where $50$ vs. $46$ or $100$ vs. $96$ differs by only $4\text{–}8\%$)*, the gap between MLE and REML becomes negligible. *(Practical R note: `lme4::lmer()` uses `REML = TRUE` by default, so pass `REML = FALSE` whenever you want MLE or plan to compare fixed-effects structures using in-sample likelihoods like AIC or `anova()`; out-of-sample LOOCV remains valid under REML.)*

---

### Applying Mixed Models in R

#### Core Packages

* **`lme4`** (`lmer()` for LMMs, `glmer()` for GLMMs): The standard workhorse for fitting frequentist linear and generalized linear mixed models, with built-in utilities for random-effect extraction (`ranef()`), variance components (`VarCorr()`), deletion diagnostics (`influence()`), and parametric/semi-parametric bootstrap (`bootMer()`).
* **`DHARMa`** (`simulateResiduals()`): Simulation-based scaled quantile residuals for `lme4`, providing visual diagnostics (`plot()`, `plotResiduals()`), omnibus and targeted assumption tests (`testResiduals()`, `testUniformity()`, `testDispersion()`, `testOutliers()`, `testZeroInflation()`, `testQuantiles()`), cluster-level aggregation (`recalculateResiduals()`), and dependence checks (`testTemporalAutocorrelation()`, `testSpatialAutocorrelation()`). These diagnostics also apply to LMs and GLMs.

#### Formula Syntax Across Our Three Cases

In `lme4`, random effects are written in parentheses as `(varying_terms | grouping_factor)`:

| Case | Formula | What It Models |
|---|---|---|
| **Case 1: Pseudoreplication**<br>*(plants in sites)* | `height ~ warming + (1 | site)` | Fixed warming effect plus a random intercept per site. |
| **Case 2: Repeated trajectories**<br>*(subjects over time)* | `y ~ time + (1 + time | subject)` | Random intercepts and random slopes of `time` per subject, including their correlation. |

---

### Model Evaluation with LOOCV

We already know how to compare models using out-of-sample (expected) log-predictive density, using Leave-One-Out Cross-Validation (LOOCV). In hierarchical models, however, *"leaving one out"* is ambiguous unless we specify **which unit** is left out. The resampling unit in LOOCV must mirror our prediction task!

For example, in our sites-plants case, we could leave-one-plant-out or leave-one-site-out. Each serves a different purpose. Leaving-one-site-out will test how well our model would generalize to new sites (we never train on a site we are testing on). Leave-one-plant-out should not be used in this case, because we would train on the remaining plants for the site, overfitting and overestimating the quality of our predicitons. However, if our goal is to predict for new or unseen plants within existing clusters, then leave-one-plant-out would be appropriate!

---

### Uncertainty Quantification with the Bootstrap

Smilar to LOOCV, bootstrapping can still be used for LLMs, but must be adapted to the hierarchical nature of the problem. However, unlike LOOCV, which should mirror our prediction task, bootstrap must mirror the actual hierarchical sampling design.

#### Why Naive Row-Wise Bootstrap Fails

Resampling individual rows $(y_{ij}, x_{ij})$ independently with replacement across the whole dataset destroys the cluster structure: observations from the same site or subject are scattered and recombined arbitrarily, within-cluster correlation is broken, and cluster sizes are scrambled.

#### Cluster Bootstrap

Instead of resampling individual observations, we should, again using resampling with replacement, resample clusters, but keeping all the observations withing a cluster.

At first glance, if observations were sampled inside clusters in real life, it seems like we should use a two-stage bootstrap (first resample clusters with replacement, then resample observations with replacement inside each selected cluster). However, counter-intuitively, this is suboptimal, as it double-counts within-cluster variance! See Field, C. A., & Welsh, A. H. (2007). Bootstrapping clustered data. *Journal of the Royal Statistical Society: Series B*, 69(3), 369–390. *(Section 3.4 Other bootstraps)*

---

### Post-Lecture Reflections

* **Self-Test with your favorite AI tool:** Find an empirical paper with grouped or repeated-measures data (using a LMM). Map out the data hierarchy and assess whether an LMM makes sense, whether a simple LM would have been better, or whether key random effects (such as random slopes or extra levels) are missing. Once finished, ask an AI tool to audit the same paper independently and compare your conclusions.
* **Recommended Readings:**
  * **Brown, V. A. (2021). An Introduction to Linear Mixed-Effects Modeling in R. *Advances in Methods and Practices in Psychological Science*, 4(1), 1–19.**
  * **Schielzeth, H., & Nakagawa, S. (2013). Nested by design: model fitting and interpretation in a mixed model era. *Methods in Ecology and Evolution*, 4(1), 14–24.** *(Clarifies nested vs. crossed data hierarchies and how study design translates into random-effect specifications.)*
  * **Loy, A., & Korobova, J. (2023). Bootstrapping clustered data in R using lmeresampler. *The R Journal*, 14(4), 103–120.** *(Practical R guide to cluster, residual, parametric, and wild bootstraps for `lme4` models)*