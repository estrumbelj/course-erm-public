---
title: 'Lecture Takeaway: Hypothesis Testing, Error Control, and Unified Modeling'
output:
  html_document:
    df_print: paged
---

> *"Without hoping to know whether each separate hypothesis is true or false, we may search for rules to govern our behaviour with regard to them, in following which we insure that, in the long run of experience, we shall not be too often wrong."*
>
> — **Jerzy Neyman & Egon S. Pearson**, *On the Problem of the Most Efficient Tests of Statistical Hypotheses* (1933), *Philosophical Transactions of the Royal Society A*.

---

### Part I: Null-Hypothesis Significance Testing (NHST)

Null-Hypothesis Significance Testing (NHST), built around null hypotheses, test statistics, and $p$-values, remains by far the most common analytical framework in empirical science. That alone warrants understanding how these tests work, how to interpret their output, and when they are appropriate.

The motivation for NHST arises when we have a concrete scientific claim in mind and want to formalize a statistical decision rule around it. Naively, we might hope a statistical test tells us whether our hypothesis is true with some degree of certainty. However, as we will see, NHST does something subtler, and much more indirect.

As a running introductory example, suppose we are measuring the response of a physics detector in a specific energy band, looking for signs of a new particle (similar to the CERN bump example from Lecture 01). Because any single run is subject to substantial Tier 4 stochastic noise, we repeat the experiment $n$ times, collecting a sample of measurements from the same underlying DGP. Suppose the background is calibrated to zero, so a genuine new particle would produce a positive mean excess signal ($\mu > 0$).

A natural way to state our question probabilistically is to ask: given the measurements we observed, how probable is it that a real signal exists—that is, $P(\mu > 0 \mid \text{data})$? If we were working in the Bayesian framework, we could answer that question directly by treating $\mu$ as a random variable with a probability distribution.

In the frequentist framework, however, the true parameter $\mu$ is not a random variable. It is a fixed, unknown constant of nature, whereas the data are the random realization drawn from the DGP. Because $\mu$ has no probability distribution, we cannot ask for $P(\mu > 0 \mid \text{data})$. Instead, we must invert the conditioning and make probability statements about the data (and functions of the data) conditional on an assumed value of $\mu$. 

We already saw this exact logic in estimators and their standard errors and confidence intervals. Estimators are functions of the random sample, so their standard error and long-run coverage rate describe how the procedure behaves across repeated runs of the DGP. 

---

#### The Key Components of a NHST

Every NHST is in its essence the same: we set up a null hypothesis with the goal of assessing how surprising the observed data would be, assuming the null hypothesis is true. The more surprising the data under that null world, the lower the probability of seeing such data by chance alone. If that probability is low enough to meet our pre-specified risk threshold, we reject the null hypothesis.

##### 1. A Statistical Model of the DGP

Before we can decide whether a detector reading looks unusual, we need an assumption about how our data are generated. This can be an explicit parametric assumption, like assuming our data are Bernoulli or Normally distributed, or a weaker, implicit assumption. For example, a $t$-test at larger sample sizes mainly relies on independent draws with finite variance (via the CLT), while non-parametric tests like Wilcoxon signed-rank avoid a bell-curve assumption yet still implicitly assume symmetry around the null.

Before using a test, understand the assumptions and check if they are reasonable in the given scenario.

*Example:* In our physics experiment (and in the most common test for the mean), we assume our underlying DGP produces independent, approximately Gaussian observations with unknown mean $\mu$ and unknown constant variance $\sigma^2$.

##### 2. The Null Hypothesis

Every NHST centers on a **null hypothesis ($H_0$)**—a specific, concrete claim about the DGP that we treat as our baseline. Most commonly, though not necessarily, $H_0$ is a point hypothesis (a single parameter value) representing a "no-effect" or "status-quo" world.

*Example:* In our experiment, $H_0$ states that there is no new particle: the detector is seeing pure background noise, so the true mean excess signal is zero ($\mu = 0$).

##### 3. The Test Statistic

Looking at a raw table of $n$ noisy measurements doesn't immediately tell us how far we are from zero or how surprising our data are under $H_0$. Instead, we compress the dataset into a single summary number called a *test statistic**.

*Example:* A natural test statistic for testing the mean would be the sample mean $\bar{y}$ itself—if $\bar{y}$ lands far from $0$, the data look hard to reconcile with $H_0$. In practice, we standardize that difference by its standard error so that datasets with different sample sizes and noise levels sit on the same dimensionless scale (giving the **$t$-statistic**):

$$t = \frac{\bar{y} - 0}{s / \sqrt{n}}$$

In plain terms, this test statistic asks: *how many standard errors away from the null value ($\mu = 0$) did our sample average land?*

##### 4. The Sampling Distribution of the Test Statistic under $H_0$

Pairing our DGP model with $H_0$ pins down how our test statistic behaves across repeated runs—notice that because $t$ is standardized by $s$, the unknown noise level $\sigma$ cancels out! This allows us to derive analytically (or simulate) the exact sampling distribution of the test statistic assuming $H_0$ is true. Until relatively recently, statistics was limited by the lack of computing power, forcing researchers to rely on assumptions and test statistics with tractable theoretical distributions whose critical values could be printed in tables. Today, we can easily simulate the null sampling distribution to arbitrary precision.

*Example:* In our experiment, the sampling distribution of the $t$-statistic under $H_0$ is Student's $t$-distribution with $n - 1$ degrees of freedom.

##### 5. Risk, Alternative Hypothesis, and Critical Region

Before collecting or peeking at the data, we turn that null distribution into a formal decision rule by specifying two choices:
* **Risk threshold ($\alpha$):** How often we are willing to falsely reject $H_0$ when nothing is actually there (commonly $\alpha = 0.05$).
* **Alternative hypothesis ($H_1$):** Which direction(s) of departure count as evidence against $H_0$. In a **one-sided** test ($H_1: \mu > 0$), we place all of our risk budget $\alpha$ in the positive tail. In a **two-sided** test ($H_1: \mu \neq 0$), we split $\alpha/2$ into each tail.

Together, $\alpha$ and $H_1$ define the **critical region**, the extreme tail(s) of the null sampling distribution containing the $\alpha$ most improbable test-statistic values under $H_0$.

*Example:* Choosing $\alpha = 0.05$ and a one-sided alternative $H_1: \mu > 0$ (since a new particle produces a positive excess) puts the critical region in the top $5\%$ right tail of the $t_{n-1}$ distribution (for $n = 100$, all $t \ge 1.66$).

##### 6. The Decision

Finally, we compute the test statistic on our actual sample and check where it lands relative to the critical region:

* **If our observed test statistic lands inside the critical region:** we **reject $H_0$**. The observed data are too inconsistent with our "background-only" story to comfortably chalk them up to routine chance.
* **If it lands outside the critical region:** we **fail to reject $H_0$**. Crucially, this does *not* prove H0 true! Only that our current experiment did not produce strong enough evidence to rule out chance.

---

#### Errors, Risk, and Power

Because NHST makes a binary decision on finite, noisy data, it can go wrong in two ways. Crossing the true state of nature against our test decision gives the classical $2 \times 2$ confusion matrix:

| Reality \ Decision | **Reject $H_0$ (Positive)** | **Fail to Reject $H_0$ (Negative)** |
| :--- | :--- | :--- |
| **$H_1$ True (Real Signal)** | **True Positive (TP)**<br>Probability $= 1 - \beta$ (**Power**) | **False Negative (FN)** — *Type II Error*<br>Probability $= \beta = 1 - \text{Power}$ |
| **$H_0$ True (No Signal)** | **False Positive (FP)** — *Type I Error*<br>Probability $= \alpha$ | **True Negative (TN)**<br>Probability $= 1 - \alpha$ |

* **Type I Error ($\alpha$):** Falsely declaring a discovery when $H_0$ is actually true (claiming a new particle when the detector only saw background noise).
* **Type II Error ($\beta$):** Missing a genuine effect when $H_1$ is actually true (failing to detect a real particle).
* **Statistical Power ($1 - \beta$):** The probability of correctly rejecting $H_0$ when a specific real effect exists.

**Risk and asymmetric costs:** There is nothing sacred about $\alpha = 0.05$ or power $= 0.80$. Setting $\alpha$ and $\beta$ is a domain risk decision made in Stage Problem, weighing the real-world cost of a false alarm against the cost of a missed discovery. Tightening $\alpha$ (say, from $0.05$ to particle physics' $5\sigma$ threshold) shrinks false positives, but for a fixed sample size $n$ automatically pushes the critical cutoff further out and increases your Type II risk $\beta$ (lowering power).

**The hidden danger of low-powered tests:** Running an underpowered study does not merely mean you will often miss real effects, it also corrupts the positives you do publish. Suppose we run $1{,}000$ tests where only $10\%$ are true effects ($100$ $H_1$, $900$ $H_0$), using $\alpha = 0.05$ and a low power of $10\%$ ($1 - \beta = 0.10$):
* **True Positives:** $100 \times 0.10 = \mathbf{10}$
* **False Positives:** $900 \times 0.05 = \mathbf{45}$

Even though $\alpha$ was held at $5\%$, $45 / (10 + 45) \approx 82\%$ of all "statistically significant" positives are actually false positives! Worse still, the rare true positives that do clear the critical cutoff in an underpowered study only manage it when random Tier 4 noise pushes them far upward, dramatically exaggerating the estimated effect size or even flipping its sign.

---

#### Explicit Alternative Hypotheses and Power Testing

Notice a crucial asymmetry between $\alpha$ and $\beta$:
* To compute **$\alpha$**, we only needed $H_0: \mu = 0$.
* To compute **$\beta$** or **Power ($1 - \beta$)**, a vague composite alternative like $H_1: \mu > 0$ is not enough. For example, a particle producing an average excess of $\mu = 0.01$ is vastly harder to detect than one producing $\mu = 2.0$.

To perform power analysis, as we did in our **Inner PPDAC** sample-size planning in our Marbles example, we must explicitly commit to:
1. A specific target effect size $\mu_1 = \delta$ (typically the minimum practically meaningful effect from Stage Problem), and
2. An assumed noise spread $\sigma$ (from pilot data, prior literature, or worst-case bounds).

This enables two planning calculations before collecting data: finding the minimum sample size $n$ required to achieve a target power for effect $\delta$, or, when $n$ is fixed by budget, checking the minimum detectable effect to verify the study is even worth running. By contrast, computing "post-hoc power" by plugging a noisy observed sample mean and $p$-value back into a power formula adds zero new information beyond the $p$-value itself.

---

#### Power Function of a Test

Because power varies with the true parameter value, it is best viewed as a curve (the power function):
$$\pi(\theta) = P(\text{Reject } H_0 \mid \theta)$$

Controlling Type I error at $\alpha = 0.05$ by itself is trivial, even ignoring the data and rejecting whenever a random 20-sided die lands on `20`, has $\alpha = 0.05$, yet its power function stays flat at $\pi(\mu) = 0.05$ everywhere! Among all tests that respect our Type I error cap $\alpha$, we want the test statistic whose power function $\pi(\mu)$ climbs as high as possible across $H_1$. A test that achieves the highest possible power at every parameter value in $H_1$ simultaneously is called Uniformly Most Powerful (UMP) (for example, the one-sided $z$-test under known $\sigma$, or the one-sided $t$-test among scale-invariant tests on Normal data). When no single UMP test exists, or when real data violate idealized Gaussian assumptions, comparing power functions explains why we match our test or GLM to the actual DGP rather than settling for weak or mis-specified summaries.

---

#### NHST with Confidence Intervals

Recall that a frequentist $(1 - \alpha)$ **Confidence Interval (CI)** (e.g., $95\%$ when $\alpha = 0.05$) is a random interval $[L(\mathbf{y}), U(\mathbf{y})]$ constructed by a procedure that covers the fixed true parameter $\theta$ in at least $(1 - \alpha) \times 100\%$ of repeated experiments.

This gives an immediate, exact duality with NHST: **a $(1 - \alpha)$ CI contains all candidate null values $\theta_0$ that would *not* be rejected by a level-$\alpha$ test.** Equivalently: **Every parameter value $\theta_0$ lying outside our observed $(1 - \alpha)$ CI can be rejected as a null hypothesis at risk level $\alpha$**.

**Why CIs are usually better than reporting a bare $p$-value:** You get the hypothesis test for free (simply check whether $0$ or $\theta_0$ falls outside the interval), plus the estimated effect size and its plausible range in real physical units. That prevents confusing statistical significance with practical significance—for example, at $n = 1{,}000{,}000$, even a tiny signal yields $p < 0.05$, while the 95% CI immediately reveals that the true effect is practically negligible. Moreover, pairing this with the **bootstrap** lets us test quantities that lack standard textbook tests, such as medians, custom quantiles, or variance ratios, simply by bootstrapping their CI and checking whether $\theta_0$ falls outside, without needing specialized analytical null distributions or rank transformations.

---

#### When to Use NHST?

NHST is neither universally mandatory nor universally broken. Instead, it is a specific decision tool whose value depends on the context from Stage Problem. 

Use NHST when:

  * You genuinely need a **pre-specified binary decision rule** with controlled long-run error rates (regulatory approval, industrial A/B shipping rules, quality-control alarms, or high-bar discovery thresholds like $5\sigma$).
  * $H_0$ represents a sharp, scientifically meaningful baseline (e.g. a theoretical constant, calibration parity, or randomized placebo control) *and* the study has enough power that failing to reject is informative rather than just noise.
  
Avoid (or go beyond) NHST when:

  * **You are exploring or fitting post-hoc:** Searching the data for patterns and running NHST on those same data destroys $\alpha$-control (inflating false positives through silent multiple testing).
  * **Your aspect is Descriptive or Predictive:** When the goal is estimating a quantity or forecasting new units, parameter estimates with CIs and out-of-sample predictive evaluation (LOOCV) answer the question directly.
  * **Sample size is huge and $H_0$ is a "straw man":** In large observational datasets where $H_0: \mu = 0$ is rarely literally true, $p$-values almost automatically drop below $0.05$ regardless of practical relevance, report effect sizes and CIs instead.
  * **Comparing non-nested or complex models:** Framing inference through models (`LM`, `GLM`, `LMM`), **Bootstrap CIs**, and **LOOCV** is cleaner, keeps units interpretable, and avoids disconnected classical tests.

---

#### Likelihood Ratio Test (and Model Comparison via LOOCV/AIC)

Rather than inventing a separate named test for every situation, virtually every classical parametric test can be framed as **comparing two nested models**: a simpler null model $M_0$ ($k_0$ free parameters) constrained inside a fuller alternative model $M_1$ ($k_1 > k_0$ parameters, $\Delta k = k_1 - k_0$), both fit by MLE on the same dataset $\mathbf{y}$.

The general classical tool for this comparison is the **Likelihood Ratio Test (LRT)**:
$$G^2 = -2\ln\left(\frac{L(\hat{\boldsymbol{\theta}}_0)}{L(\hat{\boldsymbol{\theta}}_1)}\right) = 2\big(\ell(\hat{\boldsymbol{\theta}}_1) - \ell(\hat{\boldsymbol{\theta}}_0)\big) \ge 0$$

Under $M_0$ and standard regularity conditions, Wilks' theorem tells us that asymptotically $G^2 \xrightarrow{d} \chi^2_{\Delta k}$ as $n \to \infty$, giving $p = P(\chi^2_{\Delta k} \ge G^2)$. *(For Gaussian `lm()`, scaling this likelihood ratio by the residual variance yields the exact finite-sample $F$-test—meaning $t$-tests, ANOVA, ANCOVA, Pearson correlation, and $\chi^2$ contingency tests are all special cases of comparing $M_0$ vs. $M_1$.)*

**The more general approach (`takeaway_05`):** Instead of restricting ourselves to nested models and in-sample asymptotics, we can compare *any* two models predicting the same outcomes using **LOOCV ELPD**. When models are strictly nested and parametric assumptions hold, **LRT / $F$-tests** offer higher power and exact false-positive control for testing a null hypothesis. However, when models are non-nested, LRT assumptions break and **LOOCV ELPD** is the more general, unified tool.

---

### Part II: Common Tests Through Our Unified Toolset

Instead of memorizing many disconnected procedures, common tests are special cases of `lm()`, `glm()`, or `lmer()` applied to specific predictor structures and/or transformed data (see Lindeløv reference below).

---

### Post-Lecture Reflections

* **Recommended Readings:**
  * **Conover, W. J. (2012).** *The rank transformation—an easy and intuitive way to connect many nonparametric methods to their parametric counterparts for seamless teaching introductory statistics courses.* WIREs Computational Statistics, 4(5), 432–438. 
  * **Lindeløv, J. K. (2019).** *Common statistical tests are linear models (or: how to teach stats).* (`lindeloev.github.io/tests-as-linear`)
  * **Wasserstein, R. L., & Lazar, N. A. (2016).** *The ASA statement on $p$-values: Context, process, and purpose.* The American Statistician, 70(2), 129–133.
