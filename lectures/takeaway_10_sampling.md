---
title: 'Lecture Takeaway: Sampling'
output:
  html_document:
    df_print: paged
---

> *"If you don't believe in random sampling, the next time you have a blood test, tell the doctor to take it all."*
>
> — **A. C. Nielsen Jr.** *(quoted in survey research, 1960s)*.

---

### Introduction: Why Sample at All?

Recall the operational pipeline: Target Population (what we want our claims to apply to) ──► Study Population (who we can practically access) ──► Sample (who actually ends up in our data).

Often we want our claims to generalize over locations and time, so a narrower Study Population (and therefore some study error) is unavoidable. But why do we need sampling? Why not simply measure every single unit of the Study Population (that is, why not perform a **census**)? Here are the most common reasons:

1. **Practically infeasible:** Due to resource (time, cost, personnel) or ethical constraints, we cannot measure the entire study population.
2. **Infinite (or unbounded) study population:** In digital and simulation settings, such as Monte Carlo draws or evaluating an ML model over all possible synthetic prompts and inputs, the study population is literally infinite. In physical practice, it is effectively unbounded whenever we study an ongoing process (future patients, incoming web traffic, future student cohorts, ongoing factory output) or an unenumerable wild population (beetles in a tropical forest).
3. **Destructive measurement:** When measuring a unit damages, alters, or consumes it, such as crash-testing cars, drawing blood, stress-testing hardware to failure, or tasting food, measuring the entire population would destroy it completely.

### Categorizing Sampling Approaches

At the highest level, we organize sampling around a key question: **Are selection probabilities known?**

This gives us **Probability Sampling** and **Non-Probability Sampling**.

Probability sampling in its most basic form (**Simple Random Sampling (SRS)**) gives every unit (and every subset of size $n$) an identical chance of being selected.

Non-probability sampling in its most common form (**Convenience Sampling**) collects whoever or whatever is easiest to reach.

Fundamental differences:

* **Randomization eliminates systematic sampling bias:** In expectation, observed and unobserved traits are balanced. Without randomization, there is always the possibility of systematic bias, which cannot be verified from the sample alone. Note that selection bias typically does not vanish as sample size grows (unless we approach in size the entire population). Instead, we just become more sure about our incorrect (biased) results.

* **Randomization requires a sampling frame:** Probability sampling is impossible when no enumerated list of units exists.

> **Note — Why we avoid saying "representative sample":** A valid sample does not need to look like a miniature replica of the population. Disproportional stratified sampling, Neyman allocation, and case-control studies intentionally produce raw samples with skewed proportions, yet still yield unbiased estimates because every unit's selection probability is known, thus allowing reweighting. Conversely, a quota or convenience sample can match population demographics on paper while remaining biased because selection probabilities inside subgroups are unknown. What matters is not surface similarity, but known, strictly positive selection probabilities across the Study Population.

---

### Probability Sampling

#### 1: Simple Random Sampling *(Twin of Completely Randomized Design)*

Definition: Every unit in the Sampling Frame (and every possible subset of size $n$) has an equal, known, non-zero probability of selection. Note: Analogous to completely randomized design (from a unit sampling vs retment assingnment perspective).

**Running Example:** Using the UL central student registry, assign every enrolled student a number, use a random number generator to select 500 unique IDs, and send invitations only to those 500 students.

**Cons:** Requires a complete enumerated Sampling Frame. Expensive and logistically slow when selected units are geographically scattered. Leaves all population heterogeneity in the residual variance. Can miss or under-represent tiny subgroups by chance. Inefficient for very rare outcomes.

#### 2. Stratified Sampling *(Twin of Randomized Block Design)*

Definition: Partition the Sampling Frame into non-overlapping, internally homogeneous **strata** and do SRS independently within every stratum. Typically, the sample counts intentionally differ between strata.

**Running Example:** Using the central UL registry, divide all enrolled students into strata by faculty (or study program) and sample randomly within every faculty, either proportionally to faculty size, or oversampling tiny faculties so even small programs have tight confidence intervals.

**Pros:** Lowers sampling variance whenever strata differ in $Y$. Guarantees representation of every subgroup.

**Cons:** Requires knowing the stratifying variable for every unit. Stratifying on an irrelevant variable adds complexity with no gain in power. Analysis note: Bootstrap must mimic the sampling, resampling with replacement within each stratum.

##### Why Stratified Sampling Beats SRS (Two-Stratum Illustrative Example)

Suppose the population splits into two strata with shares $w$ and $1 - w$, means $\mu_1, \mu_2$, and within-stratum variances $\sigma_1^2, \sigma_2^2$. By the Law of Total Variance, the overall population variance is:

$$\sigma_{\text{total}}^2 = \underbrace{w\sigma_1^2 + (1 - w)\sigma_2^2}_{\text{Within-stratum variance}} + \underbrace{w(1 - w)(\mu_1 - \mu_2)^2}_{\text{Between-stratum variance}}$$

* **Under SRS (total $n$):**  
  $$\operatorname{Var}(\bar{Y}_{\text{SRS}}) = \frac{w\sigma_1^2 + (1 - w)\sigma_2^2}{n} + \frac{w(1 - w)(\mu_1 - \mu_2)^2}{n}$$

* **Under Proportional Stratified Sampling ($n_1 = wn,\; n_2 = (1 - w)n$):**  
  Since $\bar{Y}_{\text{strat}} = w\bar{Y}_1 + (1 - w)\bar{Y}_2$ with independent draws in each stratum:
  $$\operatorname{Var}(\bar{Y}_{\text{strat, prop}}) = w^2\frac{\sigma_1^2}{wn} + (1 - w)^2\frac{\sigma_2^2}{(1 - w)n} = \frac{w\sigma_1^2 + (1 - w)\sigma_2^2}{n}$$

Subtracting the two, stratification **eliminates the between-stratum term completely**:
$$\operatorname{Var}(\bar{Y}_{\text{SRS}}) - \operatorname{Var}(\bar{Y}_{\text{strat, prop}}) = \frac{w(1 - w)(\mu_1 - \mu_2)^2}{n} \ge 0$$

The further apart $\mu_1$ and $\mu_2$ are, the bigger the precision gain; if $\mu_1 = \mu_2$, stratification buys nothing. *(If $\sigma_1 \neq \sigma_2$, **Neyman allocation** $n_1 \propto w\sigma_1$ cuts variance by an additional $\frac{w(1-w)(\sigma_1 - \sigma_2)^2}{n}$.)*

To summarize:

* **SRS:** $\bar{Y}_{\text{SRS}} = \underbrace{\left(\frac{n_1}{n}\right)}_{\text{random!}}\bar{Y}_1 + \underbrace{\left(\frac{n_2}{n}\right)}_{\text{random!}}\bar{Y}_2$
* **Stratified:** $\bar{Y}_{\text{strat}} = \underbrace{\,w\,}_{\text{fixed}}\bar{Y}_1 + \underbrace{(1 - w)}_{\text{fixed}}\bar{Y}_2$

SRS lets the stratum weights $(n_1/n,\; n_2/n)$ wobble randomly around $(w, 1-w)$ from sample to sample. Stratified sampling locks the stratum weights to exact constants (so between-stratum differences $\mu_1 - \mu_2$ can never leak into your error)—and it works whether you sample proportionally ($n_1 = wn$) or oversample a small stratum and weight back with $w$.

#### 3. Systematic Sampling

Definition: Orders the Sampling Frame (or an arrival stream), chooses a single random start, and selects every $k$-th unit thereafter.

**Running Example:** Sort the UL central registry by `faculty → study program → gender → age`, pick one random start $r$ and invite every $k$-th student.

**Pros:** Avoids the need for random sampling of many small strata (except for the start). Works even on an ordered arrival stream without a full upfront list. When the registry is sorted hierarchically by relevant covariates, we have implicit stratification.

**Cons:** If the ordering hides a repeating cycle matching $k$ , the sample becomes biased. With only one random start across the list, exact standard errors are tricky to compute. Unlike explicit stratification, you cannot oversample small subgroups.

#### 4. Cluster (Twin of Cluster-Randomized Trials)*

Definition: Partitions the population into intact groups (**clusters**), randomly samples $m$ of the $J$ clusters, and either measures every unit inside selected clusters (**one-stage cluster**) or draws random subsamples inside only those chosen clusters (**multi-stage sampling**).

**Running Example:** With no central registry, list all UL study programs, pick e.g. 25 programs at random, and ask only those 25 program heads to select 20 students each.

**Pros:** Works without a central individual roster. Lowers travel, administrative, and coordination costs.

**Cons:** Inflates sampling variance as units inside the same cluster tend to share characteristics. Analysis note: Bootstrap must mimic the sampling, resampling entire clusters (but not within cluster).

#### 5. Case-Control Sampling

Definition: Instead of sampling independent of the outcome $Y$, stratify directly on the outcome. That is, selects all (or a known random fraction of) units with $Y = 1$ (**cases**) alongside a random fraction of units with $Y = 0$ (**controls**).

**Running Example (Modified):** Suppose we use the UL central registry to study what predicts a rare event like first-year academic expulsion. A 500-student SRS would likely yield only a handful of cases—or none at all. Instead, we can take all expelled students ($Y = 1$) from the registry and randomly sample non-expelled students ($Y = 0$) for the control group.

**Pros:** More efficient for rare outcomes (no need for an extremely large sample just to capture enough cases).

**Cons:**Analysis note: Raw proportions and predicted probabilities are wrong unless reweighed.

---

### Non-Probability Sampling


#### 1. Convenience & Voluntary (Opt-In) Sampling

Definition: Selection probabilities are unknown because the researcher either samples whoever is easiest to reach or lets participants decide for themselves whether to respond.

**Running Example:** Program heads post a survey link through their usual channels and you collect the first 500 replies.

**Pros:** Easy to design and deploy.

**Cons:** Bias (including self-selection bias for opt-in) that does not shrink with larger $n$. Open online recruitment also attracts insincere or bot responses.

#### 2. Quota Sampling *(Non-Random Twin of Stratified Sampling)*

Definition: Partitions the population into subgroups just like Stratified Sampling, but fills each subgroup quota through convenience or voluntary selection rather than drawing randomly within strata.

**Running Example:** Instead of taking the first 500 overall clicks, require 50 responses from each of 10 UL faculties—collected by surveying the first 50 students encountered outside each faculty's building or replying in each faculty's chat group.

**Pros:** Guarantees balanced subgroup counts matching known population shares without requiring an enumerated Sampling Frame or random selection.

**Cons:** Balances only the quota variables themselves, while selection within each quota remains completely non-random.

#### 3. Snowball Sampling

Definition: Begins with a small convenience group of initial "seeds" and asks each participant to recruit peers from their own social network across successive referral waves.

**Running Example:** With no registry of former Data Science students, you survey current Data Science Master's students as initial seeds and ask them to forward the survey to alumni they know, who in turn forward it to former classmates.

**Pros:** Reaches hidden or frame-less populations through peer trust where direct outreach is impossible.

**Cons:** Introduces new biases, such as familiarity and recency bias.

Honorable mention (upgrade): **Respondent-Driven Sampling (RDS)** (Heckathorn, 1997): Caps referrals per person using numbered coupons, tracks who recruited whom, and weights inversely by network size using Markov chain logic so estimates asymptotically forget the initial seeds, still relying on honest network-size reporting and non-insular mixing.

#### 4. Extreme Case *(Purposive)* Sampling

Definition: A purposive (judgment) sampling approach in which the investigator deliberately selects units from the far tails of a distribution rather than typical or random units.

**Running Example (Modified):** Instead of surveying 500 typical students, intentionally interview only the 10 courses with the highest student ratings and the 10 courses with the highest dropout/complaint rates (or the top 1% vs. bottom 1% GPA students) to understand what makes teaching succeed or break down.

**Pros:** Concentrates qualitative and mechanistic signal during problem exploration, diagnosing failure modes, or stress-testing measurement scales at their boundaries.

**Cons:** Biased.

---

### Non-Response Bias in Probability Sampling

Even with a carefully chosen sampling frame, non-response bias is a common failure that distorts probability samples: It occurs when units selected into the sample fail to participate or provide measurements.

In essence, non-response bias is a missing-value problem, so we can draw on what we have already learned. If non-response is MCAR, we will have a smaller sample, but no additional bias has been introduced. If non-response is MNAR, this introduces a bias that cannot be dealt with using the sample we have. However, we can additionally sample the non-respondents, when possible, to provide some additional understanding.

So, the practically interesting cases are the ones where non-response is MAR (or at least parts of the non-response can be explained with observed variables, even if parts are MNAR). In these cases we can partially repair the sample.

#### Exact Cell Post-Stratification

Suppose we partition the Study  Population into $C$ mutually exclusive cells $c = 1, \dots, C$ for which true population shares are known from an external benchmark.

If our sample contains $n_c$ observations in cell $c$ with cell mean $\bar{Y}_c$, post-stratification replaces the wobbly sample shares $n_c / n$ with the true population shares $W_c$:

$$\hat{\mu}_{\text{PS}} = \sum_{c=1}^C W_c \bar{Y}_c$$

Equivalently, we can assign every observation $i$ inside cell $c$ a post-stratification weight $w_i = \frac{W_c}{n_c / n}$ (scaled so weights sum to $n$) and compute a weighted mean—or pass $w_i$ into a weighted regression or GLM:

$$\hat{\mu}_{\text{PS}} = \frac{\sum_{i=1}^n w_i y_i}{\sum_{i=1}^n w_i}$$

Suppose the UL student population splits across two faculties (`CS` = 30%, `Law` = 70%) and gender (`Male` = 50%, `Female` = 50%), with known joint shares $W_c$. In **Situation 3**, $n = 500$ students voluntarily click the survey link—heavily over-representing CS males:

| Cell ($c$) | True Pop. Share ($W_c$) | Sample Count ($n_c$) | Sample Share ($n_c/n$) | Cell Mean ($\bar{Y}_c$) | Weight ($w_c = \frac{W_c}{n_c/n}$) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **CS, Male** | `0.20` | `200` | `0.40` | `4.2` | `0.20 / 0.40 = 0.50` |
| **CS, Female** | `0.10` | `50` | `0.10` | `4.0` | `0.10 / 0.10 = 1.00` |
| **Law, Male** | `0.30` | `100` | `0.20` | `3.0` | `0.30 / 0.20 = 1.50` |
| **Law, Female** | `0.40` | `150` | `0.30` | `3.4` | `0.40 / 0.30 = 1.33` |

* **Naive unweighted mean:**  
  $\bar{Y}_{\text{raw}} = 0.40(4.2) + 0.10(4.0) + 0.20(3.0) + 0.30(3.4) = \mathbf{3.70}$
* **Post-stratified mean:**  
  $\hat{\mu}_{\text{PS}} = 0.20(4.2) + 0.10(4.0) + 0.30(3.0) + 0.40(3.4) = \mathbf{3.50}$

Downweighting CS males (`0.50`) and upweighting Law students (`1.50`, `1.33`) removes the `+0.20` compositional distortion caused by CS over-responding.

#### When Exact Post-Stratification Fails: Missing Joint Population Weights

The number of cross-tabulated categories grows exponentially with the number of explanatory variates, making it increasingly difficult to know the population share in every cell. Instead, only partial summaries are available, most commonly, only the marginal shares.

**Example:** Public university reports often list overall faculty shares (`30% CS / 70% Law`) and overall gender shares (`50% Male / 50% Female`) separately, without providing the joint `Faculty × Gender` cross-tabulation.

The standard approach for handling this is **Raking** *(Iterative Proportional Fitting)*. When only marginal benchmarks $W_{\text{faculty}}$ and $W_{\text{gender}}$ are known (or joint cells are sparse), raking adjusts weights one margin at a time in a loop:

1. Start with initial weights $w_i^{(0)} = 1$ (or base design weights $d_i$).
2. **Match Margin 1 (Faculty):** Multiply each unit's weight by $\frac{W_{\text{faculty}}}{\text{current weighted sample share of that faculty}}$. *(In our table above, raw CS is `0.50` vs. target `0.30`, so CS weights are multiplied by `0.60` and Law by `1.40`—putting weighted Gender at `0.52` Male / `0.48` Female.)*
3. **Match Margin 2 (Gender):** Multiply each unit's weight by $\frac{W_{\text{gender}}}{\text{current weighted sample share of that gender}}$ (`0.50/0.52` for Male, `0.50/0.48` for Female). *(Faculty shares now drift slightly off `30/70`.)*
4. **Repeat Steps 2–3** until every margin simultaneously matches its benchmark within tolerance.

*Key limitation:* If a joint interaction skews selection (for example, specifically female CS students refused to participate), raking will not reconstruct that interaction.

#### When Exact Post-Stratification Fails: Empty Cells

Crossing multiple variables can also result in sparsely populated cells in the sample. This produces huge, unstable weights, or, in the case of an empty cell, division by zero.

In essence, *no pooling* across cells produces unstable estimates. Instead, we can rely on *partial pooling* (`takeaway_08`) through **Multilevel Regression and Poststratification (MRP)**:

1. **Multilevel Regression:** Fit a hierarchical model predicting $Y$ from all adjustment variables (for example, `satisfaction ~ 1 + gender + (1 | faculty) + (1 | year)`). Partial pooling borrows strength across groups so tiny or even empty sample cells receive stable predicted averages.
2. **Poststratification:** Weight those stabilized cell predictions by the known population shares in each cell.

Because the hierarchical model shares information across groups, MRP also produces reliable estimates for individual small subgroups (like one tiny faculty). Additionally, it makes it straightforward to model non-categorical (continuous) explanatory variates smoothly before post-stratifying across known population bins (or means).

#### Uncertainty Quantification

Just as missing values require bootstrapping before imputing, we should bootstrap before post-stratifying: draw each bootstrap replicate $b = 1, \dots, B$ following the sampling design, and re-compute the post-stratification/raking weights (or re-fit the MRP model) inside every replicate so weight-estimation uncertainty propagates into your confidence intervals.

### Post-Lecture Reflections

* Look back at **Situations 1–4** from your pre-class activity: for whichever strategy you chose in each situation, identify **(a)** the exact **Study Error** (gap between UL students and your broader Target Population), **(b)** the **Sampling Bias** risk, and **(c)** what the **bootstrap resampling unit** must be during Stage Analysis.
* **Lohr, S. L. (2021).** *Sampling: Design and Analysis* (3rd ed.), Chapters 1–5. CRC Press.
