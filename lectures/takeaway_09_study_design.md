---
title: 'Lecture Takeaway: Study Design'
output:
  html_document:
    df_print: paged
---

> *"The combination of some data and an aching desire for an answer does not ensure that a reasonable answer can be extracted from a given body of data."*
>
> — **John W. Tukey**, *Sunset Salvo* (1986), *The American Statistician*.

---

### Introduction

**Recall Study Aspect From PPDAC:**

   * **Descriptive:** Estimating, summarizing, or tracking population attributes (what is/was happening).
   * **Predictive:** Generating optimal forecasts for unobserved individual units based on their explanatory profiles (what will happen to unit $i$).
   * **Causative:** Quantifying how an attribute changes when an explanatory variate is *deliberately intervened upon* (what happens if we intervene).

```text
#### Case 1: Does an AI Tutoring System Improve Exam Scores?

A university wants to know whether giving students access to a new AI tutoring system in lab sessions improves final exam scores in a 400-student course. Students are split into 10 weekly lab sections of 20 students.

* **Option A (Individual lottery):** Randomly assign 200 individual students to receive access to the AI tutor and 200 to use standard PDFs. At the end of the semester, compare the average final exam scores of the two groups.

* **Option B (Section lottery):** Randomly assign 5 of the 10 lab sections to receive the AI tutor and 5 sections to use standard PDFs. Compare final exam scores between the two groups of sections.

* **Option C (Voluntary opt-in):** Offer the AI tutor to all 400 students. At the end of the semester, compare the final exam scores of students who actively used it against those who did not.
```

**What aspect is the above case?** This is a **Causative** problem. We are not merely describing average exam scores (*Descriptive*) or forecasting which students will pass (*Predictive*). We want to know what happens to exam performance when we **deliberately intervene** by providing access to the AI tutor.

#### What are the pros and cons of each option?

* **Option A (Individual lottery):**
  * *Pros:* Creates comparable groups at baseline with high statistical power ($N = 400$ independent randomized units) and straightforward estimation.
  * *Cons:* Vulnerable to spillover (contamination). Friends and lab partners sit side by side and share logins across treatment and control arms. It may also trigger student resentment and non-compliance.
* **Option B (Section lottery):**
  * *Pros:* Follows the natural grouping and reduces within-lab sharing and cross-group contamination.
  * *Cons:* Collapses the number of independent randomized units from $N = 400$ students to $J = 10$ sections. Effective sample size and statistical power drop sharply, small-$J$ imbalances (e.g., TA quality or morning vs. afternoon sections) become dangerous, and ignoring section clustering during analysis causes pseudoreplication.
* **Option C (Voluntary opt-in):**
  * *Pros:* Zero fairness complaints, minimal administrative friction, and reflects real-world voluntary adoption.
  * *Cons:* Suffers from severe confounding (self-selection bias). Students who opt in may systematically differ from those who do not, so the effect of the tool cannot be separated from who chose to use it.

#### Is there a strictly better approach?

**No.** Option C is disqualified for a causal claim because self-selection destroys group comparability (it is an observation design). Option A buys statistical power at the risk of spillover, whereas Option B simplifies and reduces spillover at the cost of statistical power.

---

### Study Desing and Sampling

* **Study Design asks:** *"How are exposures, groups, and time structured?"*
* **Sampling asks:** *"Who enters the study from the Study Population (Sampling Frame), and with what probability?"* Example: None of the options in Case 1 have sampling, because we select all 400 students (there were no students in the study population that could have been selected but were not)

In this takeaway we focus on study design, but study design and sampling are related topics and are often considered together. 

We will group study design approaches into three groups along the intervention dimension:

1. **Experimental** (We control the intervention.)
2. **Observational** (Passive or no intervention.)
3. **Quasi-Experimental** (An external event causes a random or random-like intervention.)

Note that the study design does not always correspond to the aspect of the study. The most common scenario is that the aspect of the study is causative, but due to practical constraints we opt for a quasi-experimental or even an observational study design. Such a compromise must of course be acknowledged and justified.

---

### Common Experimental Study Types

Unless otherwise noted, we assume two groups, treatment (intervention) and control. However, all types generalize to two or more groups (treatments).

#### 1. Completely Randomized Design

Every unit is independently assigned to treatment or control with a fixed probability.

**Pros:** Simplest to design, administer, and analyze. Balances both observed and unobserved baseline traits in expectation.

**Cons:** Spillover / contamination risk, if treated and control units interact closely. Small samples can still suffer unlucky chance imbalances on key covariates.

**Case Examples:** 1A, 2A, 3A.


#### 2. Cluster-Randomized Trial

Instead of randomizing individuals, entire intact groups are randomized to treatment or control, while outcomes are measured on the individuals inside them.

**Pros:** Typically better at containing spillover / contamination risk. Necessary when an intervention can only be delivered at the group level (entire site, class, hospital). Cheaper and simpler to roll out in group settings.

**Cons:** Pseudoreplication trap or loss of statistical power (driven primarily by the number of clusters). With few clusters, randomization can leave large group-level imbalances.
  
**Case Example:** 1B.

#### 3. Randomized Block Design

Starts with groups (**blocks**), just as in a cluster-randomized trial, but cluster randomization is replaced by within-group randomization (assigning treatment independently inside each block). Note that within-group randomization is typically balanced (same number or proportion of treatment in each group). A completely random assignment would reduce this to completely randomized design.

**Pros:** Accounts for between-block variance. Ensures treatment and control appear in balanced proportions inside every block, reducing stochastic error.

**Cons:** Does not prevent spillover. Blocking on an irrelevant variable adds complexity without a benefit in statistical power.

**Case Example:** None among the pre-class options. *Modified Case 1:* Group the 400 students by their 10 lab sections and randomly assign 20 students to the AI tutor and 20 to control within each section.

#### 4. Crossover / Within-Subject Design

Paul Holland’s Fundamental Problem of Causal Inference (1986): *it is impossible to simultaneously observe both potential outcomes (under treatment and under control) for the same unit at the same time.* Note that this is not true for cloneable digital units. For example, we can apply different machine learning algorithms to the same test observation.

Each unit receives multiple treatments sequentially in a randomly assigned order, ideally separated by a washout period.

**Pros:** Eliminates all stable between-unit differences (we observe each unit with and without treatment), increasing statistical power. Everyone eventually receives the intervention, easing recruitment and stakeholder resistance.

**Cons:** Carryover effects both dependent and independent of intervention type (fatigue, learning). Cannot be applied to irreversible outcomes (mortality, graduation, surgery).

**Case Example:** None among the pre-class options.  *Modified Case 1:* One half of the labs use the AI tutor during Weeks 1–5 and no tutor during Weeks 6–10, while the other half of the labs do the reverse. Tests after Weeks 1-5 and Weeks 6-10.

#### 5. Factorial Design

Two or more factors (interventions) are randomized simultaneously, assigning units across all combinations of factor levels (for example, neither, A, B, A and B).

**Pros:** Tests multiple interventions in a single study without doubling the required sample size when interactions are small. It can test whether two interventions reinforce each other or substitute for each other.

**Cons:** Sample size per combination shrinks exponentially as factors multiply, leaving interaction tests with substantially lower power than main effects. Design and deployment complexity. Cross-arm confusion.

**Case Example:** None among the pre-class options.  *Modified Case 1:* **AI Tutor access (Yes/No)** $\times$ **Mandatory weekly TA feedback (Yes/No)** across the 400 students (100 per cell). Beyond measuring each factor individually, this directly tests whether the AI tutor replaces human TA feedback (negative interaction) or **amplifies** it (positive interaction).

---

```text
#### Case 3: Do Statins Reduce 10-Year Cancer Risk?

Statins are proven to prevent heart attacks, so doctors routinely prescribe them to high-risk cardiovascular patients. Researchers now suspect statins might *also* reduce cancer risk over 10 years. They have access to 10 years of national electronic health records (EHRs) covering 700,000 adults.

* **Option A (10-year placebo trial):** Recruit 50,000 adults today, randomly assign half to take a statin and half to take a placebo, and track cancer diagnoses over the next 10 years.

* **Option B (Simple archive comparison):** In the 10-year EHR archive, classify anyone who received a statin prescription *at any point* during the 10 years as a "Statin User," and everyone else as a "Non-user," then compare their 10-year cancer and survival rates starting from Year 0.

* **Option C (Matched start-date comparison):** In the 10-year EHR archive, whenever a patient starts a statin, pair them with another patient of the same age and health profile who has *not* started a statin on that exact calendar date, and track both forward from that date.
```

#### What is the aspect? What type are the studies?

Aspect is causative. A is experimental, B and C are observational.

#### What are the pros and cons of each option?

* **Option A (10-year placebo trial):**
  * *Pros:* Benefits of randomized trial.
  * *Cons:* Unethical. Takes 10 years (wait, attrition).
* **Option B (Simple archive comparison):**
  * *Pros:* Instant, free, ethical, and massive sample size ($N = 700{,}000$).
  * *Cons:* Strictly invalid by design. Beyond confounding (patients prescribed statins differ in health, screening habits, and medical care), classifying Year-0 groups using future prescriptions creates severe immortal time bias: a patient prescribed a statin in Year 7 had to survive cancer-free for 7 years just to enter the "User" group, while early cancer cases and deaths fall into the "Non-user" group—making statins look artificially protective even if they have zero biological effect.
* **Option C (Matched start-date comparison):**
  * *Pros:* Fast, ethical, uses existing data, and fixes the fatal timing flaw of Option B and balances key observed confounders (age and baseline health).
  * *Cons:* Still vulnerable to unmeasured confounding (why did a doctor prescribe a statin to one patient and not their match on that exact day).
  
#### Is there a strictly better alternative?

**No!** Option C is the only viable choice among the three for high-risk patients, yet it is not strictly better than Option A on causal design.

---

### Common Observational Study Types

When neither we nor an external rule/event creates randomized assignment, we rely on passive observation.

#### 1. Cross-Sectional Study

Measures all variables ($Y$, and optionally $X$ and covariates) at a single point in time. Note that taking snapshots on new samples across multiple waves, such as annual polls, is a repeated cross-sectional design, distinct from tracking the same units longitudinally.

**Pros:** Simple design, deployment, and immune to multi-year loss to follow-up. Well suited for Descriptive snapshots (prevalence, population summaries) and Predictive models that do not require causal ordering.

**Cons:** Weak for causative questions due to temporal ambiguity (reverse causality). Also vulnerable to confounding and prevalence-duration bias.

**Case Example:** None directly among Cases 1–3 (all three separate exposure and outcome over time). *Modified Case 1 (Causative):* Surveying all 400 students at the end of the semester on AI tutor usage and exam grades. Even if tutor usage predicts better exam scores, the design makes it impossible to distinguish whether the tutor helped outright or if students that do better at exams used it more.

---

#### 2. Cohort Study

Follows units defined without conditioning on outcome $Y$ (from baseline exposure) to observe who develops $Y$.

**Pros:** Establishes that exposure precedes outcome ($X$ before $Y$, resolving cross-sectional reverse causality) and estimates absolute risks and incidence directly. Can track multiple outcomes from a single exposure.

**Cons:** Remains vulnerable to confounding (no randomization) and loss to follow-up. Inefficient when outcome is very rare, and prone to immortal time bias if group labels depend on future events.

**Case Example:** 1C, 2B, 3B.

---

#### 3. Target Trial Emulation

The analyst explicitly structures the observational dataset to emulate a hypothetical randomized trial: specifying clear eligibility criteria, synchronizing "time-zero" (matching or cloning at the exact moment exposure starts), and tracking outcomes forward.

**Pros:** Eliminates self-inflicted structural biases and selection bias, while keeping the ethical and cost advantages of existing data.

**Cons:** Still succeptible to unmeasured confounding.

**Active-Comparator Upgrade:** Instead of comparing new treatment starters against untreated non-users (who often differ in unmeasured doctor-seeking or lifestyle habits), match new starters of Treatment A against new starters of an alternative active treatment B on that same calendar date. This sharply reduces healthy-user and healthcare-access confounding, at the trade-off of changing the causal question (*A vs. B*, not *A vs. nothing*) and assuming B has no effect on $Y$. It is also more ethical and has less dropout (for example, it is problematic keeping patients in the control group off of medication for weeks or months).

**Case Example:** 3C.

```
Bonnesen, K., Heide-Jørgensen, U., Christensen, D. H., Lash, T. L., Pedersen, L., Thomsen, R. W., Matthews, A. A., & Schmidt, M. (2025).** *Cardiovascular Effectiveness of Semaglutide Versus Dulaglutide in Type 2 Diabetes.* 

Head-to-head RCTs showed that subcutaneous semaglutide beats dulaglutide on blood sugar and weight, yet no RCT had compared them on hard cardiovascular events heart attack, stroke, heart failure, cardiovascular death. Rather than comparing semaglutide users to untreated diabetes patients (heavily confounded by disease severity), Bonnesen et al. used nationwide Danish health registries to emulate a target trial comparing **new initiators of semaglutide ($n = 2{,}535$)** against **new initiators of dulaglutide ($n = 569$)**—matching up to 5:1 on 52 baseline covariates, starting follow-up on the initiation date (eliminating immortal time bias), and reweighting for nonadherence over follow-up. Over 3 years, major cardiovascular event risk was nearly identical (**6.0%** [95% CI: 4.5%–7.8%] vs. **6.2%** [95% CI: 4.0%–8.9%]; risk difference $-0.2\%$, 95% CI: $-3.2\%$ to $2.8\%$)—showing how an active-comparator emulation answers a real clinical question when an RCT is missing, while still leaving wide uncertainty and potential residual confounding compared to a large head-to-head trial.
```

In target trial emulation, one of the main challenges is matching treatment and control patients. If we have few covariates, we can seek near-exact matches (same age, health status, etc.). However, the more covariates we have, the better the matching can be, but it cannot be exact anymore. The most common approach in such cases is **Propensity Score Matching**. Instead of searching for identical twins across $p$ variables, we fit a binary model (typically a logistic GLM) predicting treatment initiation from pre-treatment covariates to estimate each unit's propensity score, $e(\mathbf{x}_i) = \hat{P}(T_i = 1 \mid \mathbf{X}_i)$, a single scalar that balances the full joint distribution of those observed covariates between matched groups in expectation. Treated and comparator units with nearly identical scores are then paired. Crucially, propensity matching only balances the observed baseline variables and cannot fix unmeasured confounding.

---

### Common Quasi-Experimental Study Types

Exploiting external rules, policy rollouts, within-unit changes, or nudges that create random or random-like variation.

#### 1. Regression Discontinuity Design

Exploits a rigid threshold on a continuous running variable where treatment switches sharply, making units immediately above and below the cutoff nearly exchangeable. Assuming only the treatment rate changes, any difference in outcomes can be attributed to the treatment. 

**Pros:** Closest quasi-experimental analog to a coin flip right at the cutoff, because it balances both observed and unobserved traits locally.

**Cons:** Estimates generalize strictly to units near the threshold. Breaks under external manipulation around the threshold. The smaller the jump in treatment probabiltiy, the more uncertainty remains.

**Case Example:** 2C.


```
Scott, L., Redaniel, M. T., Booker, M., Payne, R. A., & Tilling, K. (2022).** *Regression discontinuity analysis for pharmacovigilance: statin example reflected trial findings showing little evidence of harm.* *Journal of Clinical Epidemiology*, 141, 121–131.

Earlier observational studies linked statins to muscle pain, liver disease, and diabetes, conflicting with RCT evidence. Rather than comparing statin users to non-users directly, Scott et al. exploited UK clinical guidelines recommending statins whenever a patient's 10-year cardiovascular risk score reached $\text{QRISK} \ge 20$, using routine primary-care records. Because clinicians did not follow the rule rigidly, prescribing jumped from 13.3% at $\text{QRISK} = 19$ to 32.7% at $\text{QRISK} = 20$ (an 18.0 percentage-point discontinuity). Proof-of-concept confirmed statins lowered total cholestero, and RDD showed little evidence of harm on diabetes, myalgia, liver disease, or mortality. However, standard adjusted linear regression on the exact same data reproduced spurious associations for diabetes and myalgia.
```

---

#### 2. Difference-in-Differences (DiD)

Compares the pre-to-post change in a group exposed to a treatment or event at time $t$ against the pre-to-post change in an unexposed comparison group.

**Pros:** Subtracts out both permanent baseline differences between the two groups and shared time shocks affecting everyone. Works with repeated cross-sections as well as tracked cohorts.

**Cons:** Relies on the untestable parallel trends assumption: absent the intervention, both groups would have followed identical trajectories over time. Fails if another shock hits only one group at treatment time, or if group composition shifts differentially.

**Case Example:** None among the pre-class options. *Modified Case 1:* The Computer Science department deploys the AI tutor in Fall 2026 while Physics does not; compare the `2025 -> 2026` score change in CS against Physics (fails if CS also changed its exam difficulty or CS students adopted outside LLMs faster than Physics students).


```
del Rio-Chanona, R. M., Laurentsyeva, N., & Wachs, J. (2024). Large language models reduce public knowledge sharing on online Q&A platforms. PNAS Nexus, 3(9), pgae400.

Simply comparing Stack Overflow activity before and after ChatGPT's release cannot separate the LLM's impact from seasonal cycles or broader industry trends. To isolate the effect, del Rio-Chanona et al. used a **Difference-in-Differences** design comparing Stack Overflow against counterfactual human knowledge platforms far less affected by ChatGPT: Russian and Chinese coding counterparts where access to ChatGPT was limited, and similar mathematics forums where ChatGPT was less capable. Within 6 months of ChatGPT's release, Stack Overflow activity decreased by 25% relative to these counterfactuals—with larger declines in the most widely used programming languages, no significant change in post quality (measured by peer feedback), and similar drops across both experienced and less-experienced users alike. However, because the counterfactual platforms could still be partially affected rather than completely isolated, the authors interpret 25% as a lower bound on the true impact, and the comparison still relies on parallel trends across distinct linguistic and subject communities.
```

---

#### 3. Instrumental Variables

An instrumental variable is a variable that influences the probability of receiving a treatment but is not directly associated with the outcome, except through that treatment.

**Pros:** Recovers causal effects even under strong unmeasured confounding between $X$ and $Y$, and handles non-compliance in randomized trials.

**Cons:**  The instrument must satisfy three key assumptions: relevance (associate with probability), independence from confounders (factors that influence the outcome), and exclusion restriction (effects outcome only through effecting treatment).

**Case Example:** None directly among the pre-class options. *Modified Case 1:* Randomly email half the class an encouragement nudge to use the AI tutor. Assuming this nudge satisfies the assumptions, it will cause more AI tutor use in the emailed group and the effect of the tutor can be measured from the difference in performance between the groups.

```
Taubman, S. L., Allen, H. L., Wright, B. J., Baicker, K., & Finkelstein, A. N. (2014). *Medicaid increases emergency-department use: Evidence from Oregon's Health Insurance Experiment.* *Science*, 343(6168), 263–268.

Simply comparing uninsured adults against Medicaid enrollees is severely confounded by income, age, and illness. However, you cannot ethically deny coverage solely for research. In 2008, Oregon had limited funds to expand Medicaid for low-income uninsured adults, so it allocated spots on a waiting list by random lottery. Because winning the lottery did not automatically enroll everyone (only raising actual Medicaid coverage by 24.7 percentage points), the researchers used lottery selection as an instrumental variable for Medicaid coverage across $24{,}646$ Portland-area adults over 18 months. Refuting the common belief that insurance reduces ER strain, Medicaid coverage actually increased emergency-department visits by 0.41 visits per person (a 40% jump over the control average of 1.02 visits), including visits treatable in primary care.
```

---

### The Temporal Dimension: Timing vs. Time Structure

Study design terms often clash because people mix up **when the researcher starts** with **how many time points are observed**:

1. **Investigator Timing (Prospective vs. Retrospective):** *When is the study designed relative to when the outcomes happen?*
   * **Prospective:** The protocol, operational definitions, and measurements are locked **before** outcomes occur. Data are collected moving forward in time. Gives tight control over measurement, confounder recording, and attrition, but can be slow and expensive.
   * **Retrospective:** Outcomes have already occurred before the study begins. Data are reconstructed from archives, EHRs, server logs, or participant memory. Fast, cheap, and ideal for long-term or rare outcomes, but vulnerable to unmeasured confounders, messy routine records, recall bias, and time-zero errors.
   * **Ambidirectional:** Combines both—pulling historical records retrospectively and continuing to follow the same units forward prospectively.

2. **Time Structure:** *Does the data capture one snapshot or changes over time?*
   * **Longitudinal:** Tracks units across time (either repeated measures or following baseline groups until an outcome occurs).
   
---

### Post-Lecture Reflections

* **Design-to-Analysis Chain:** Pick two contrasting designs from this lecture—for example, a **Cluster-Randomized Trial** vs. a **Randomized Block Design**, or a **Crossover Design** vs. a **Target Trial Emulation**. Trace how your design choice dictates everything downstream: what random effects belong in your model, what the bootstrap resampling unit must be, and which missingness, spillover, or attrition risks threaten your conclusions.
* **Self-Test with your favorite AI tool:** Find an empirical paper making a causative claim using an observational or quasi-experimental design. Before consulting AI:
  1. Describe the closest idealized randomized experiment and explain why it was not run (ethics, time, cost, or feasibility).
  2. Identify the study's primary causal vulnerability and state its inductive boundary.  
  Once you have written your assessment, prompt an AI tool to audit the same paper independently and compare where you agree or disagree.
* **Recommended Readings:**
  * **Deaton, A., & Cartwright, N. (2018).** *Understanding and misunderstanding randomized controlled trials.* Social Science & Medicine, 210, 2–21. 
  * **Marinescu, I. E., Lawlor, P. N., & Kording, K. P. (2018).** *Quasi-experimental causality in neuroscience and behavioural research.* Nature Human Behaviour, 2(12), 891–898.
  * **Cunningham, S. (2021).** *Causal Inference: The Mixtape.* Yale University Press.
  * **Grimes, D. A., & Schulz, K. F. (2002).** *Bias and causal associations in observational research.* *The Lancet*, 359(9302), 248–252.
