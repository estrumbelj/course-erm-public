# ==============================================================================
# Sampling, Design Effects, Non-Response, Raking, and MRP
# ==============================================================================
library(lme4)
set.seed(1)

source("util.R")

# ------------------------------------------------------------------------------
# Generate the dataset (our made up full study population)
# ------------------------------------------------------------------------------
# We'll be working on a toy study population of students from many different programs,
# 3 levels (undergrad., Master's, PhD), and male/female. We know the population shares
# of each combination. We are interested in student satisfaction score.

res <- generate_dataset()
pop <- res$pop # the entire study population - we'll sample from this and use it as ground truth
print(head(pop))

# study population cell weights for all combinations
pop_grid <- res$pop_grid # 
N_fac     <- table(pop$faculty)
W_faculty <- prop.table(N_fac)
W_level   <- prop.table(table(pop$level))
W_sex     <- prop.table(table(pop$sex))

print(head(pop_grid))
print(W_faculty)
print(W_level)
print(W_sex)

fac_eff <- res$fac_eff

mu_true   <- mean(pop$satisfaction)
cat(sprintf("=== GROUND TRUTH POPULATION MEAN: %.2f (SD = %.2f) ===\n\n",
            mu_true, sd(pop$satisfaction)))

# ------------------------------------------------------------------------------
# PART 1: Probability Sampling Schemes (n = 200 out of N = 20,000)
# ------------------------------------------------------------------------------

# 1A. Simple Random Sampling (SRS)
# Draw n students without replacement, with each student having the sample probability of being selected
draw_srs <- function(pop, n = 200) {
  pop[sample.int(nrow(pop), n, replace = FALSE), ]
}

# 1B. Proportional Stratified Sampling (by 20 faculties)
# NOTE: Proportional is not the only way to do stratified sampling. Instead,
# we could take 10 students from each faculty. Or use optimal assingment,
# which requires us to know not only the share of each faculty, but also
# the standard deviation (uncertainty) of satisfaction in that faculty.
draw_strat_prop <- function(pop, n = 200) {

  # initial guess
  n_h <- floor(n * W_faculty)
  rem <- n - sum(n_h)
  
  # distribute remainder to get to 200
  if (rem > 0) {
    idx <- order(n * W_faculty - n_h, decreasing = TRUE)[seq_len(rem)]
    n_h[idx] <- n_h[idx] + 1
  }
  
  parts <- lapply(names(n_h), function(f) {
    idx <- which(pop$faculty == f)
    pop[sample(idx, n_h[f], replace = FALSE), ]
  })
  do.call(rbind, parts)
}

# For SRS, the estimator is just the mean. If the sample is the result of stratified
# sampling, we need to weigh every faculty mean with the share of that faculty.
est_strat <- function(samp, w_fac) {
  means_h <- tapply(samp$satisfaction, samp$faculty, mean)
  sum(w_fac[names(means_h)] * means_h) # sum of the terms "weight of faculty times satisfaction at that faculty"
}

# 1C. Two-Stage Cluster Sampling (sample 4 of 20 faculties, SRS 50 within each)
draw_cluster <- function(pop, n_clusters = 4, m_per_cluster = 50) {
  chosen <- sample(levels(pop$faculty), n_clusters, replace = FALSE)
  parts <- lapply(chosen, function(f) {
    idx <- which(pop$faculty == f)
    pop[sample(idx, m_per_cluster, replace = FALSE), ]
  })
  do.call(rbind, parts)
}

# For cluster sampling, we need to weigh according to chosen cluster size, 
# proportional to total number of students.
est_cluster <- function(samp, N_fac) {
  chosen <- as.character(unique(samp$faculty))
  cl_means <- tapply(samp$satisfaction, samp$faculty, mean)
  sum(N_fac[chosen] * cl_means[chosen]) / sum(N_fac[chosen]) # weigh by share of faculty among chosen faculties
}

# ------------------------------------------------------------------------------
# PART 2: Comparing sampling schemes on one sample
# ------------------------------------------------------------------------------
# Even with one sample for each scheme, we can see that cluster sampling has
# the largest variability:

set.seed(1)

s_srs   <- draw_srs(pop, 200)
s_strat <- draw_strat_prop(pop, 200)
s_clust <- draw_cluster(pop, n_clusters = 4, m_per_cluster = 50)

cat(sprintf("=== GROUND TRUTH POPULATION MEAN: %.2f (SD = %.2f) ===\n\n",
            mu_true, sd(pop$satisfaction)))
cat("--- Single Sample Estimates (n = 200) ---\n")
cat(sprintf("SRS:                  %.2f\n", mean(s_srs$satisfaction)))
cat(sprintf("Stratified (Prop.):   %.2f\n", est_strat(s_strat, W_faculty)))
cat(sprintf("Cluster (4 x 50):     %.2f\n\n", est_cluster(s_clust, N_fac)))

# ------------------------------------------------------------------------------
# PART 3: Comparing sampling schemes with 500 simulations
# ------------------------------------------------------------------------------
# Cluster sampling has the biggest variability of the estimator. We can only reduce
# this variability if we sample more clusters. Proportional stratified sampling has
# the smallest variablity, smaller than SRS.
# The difference between SRS and stratified would be more obvious if the differences
# in satisfaction between faculties were larger.
# In expectation, all three sampling schemes return the correct value (they are unbiased).

# Monte Carlo comparison across R = 500 draws (Visualizing Variance & DEFF)
R <- 500
mc_srs   <- replicate(R, mean(draw_srs(pop, 200)$satisfaction))
mc_strat <- replicate(R, est_strat(draw_strat_prop(pop, 200), W_faculty))
mc_clust <- replicate(R, est_cluster(draw_cluster(pop, 4, 50), N_fac))
#mc_clust <- replicate(R, est_cluster(draw_cluster(pop, 10, 20), N_fac))

# Plot sampling distributions side-by-side
op <- par(mfrow = c(3, 1), mar = c(4, 4, 2.5, 1))
xlims <- c(50, 100)
hist(mc_strat, breaks = 30, xlim = xlims, col = "lightblue", border = "white",
     main = "Proportional Stratified across 20 Faculties (n = 200): Tightest",
     xlab = "Estimated Mean")
abline(v = mu_true, col = "red", lwd = 2)

hist(mc_srs, breaks = 30, xlim = xlims, col = "gray80", border = "white",
     main = "Simple Random Sampling (n = 200): Baseline",
     xlab = "Estimated Mean")
abline(v = mu_true, col = "red", lwd = 2)

hist(mc_clust, breaks = 30, xlim = xlims, col = "mistyrose", border = "white",
     main = "Two-Stage Cluster (4 of 20 faculties x 50 = 200): Widest",
     xlab = "Estimated Mean")
abline(v = mu_true, col = "red", lwd = 2)
par(op)

# ------------------------------------------------------------------------------
# PART 4: MAR Non-Response on SRS + Exact PS, Raking, and MRP
# ------------------------------------------------------------------------------
# Now we will simulate non-response:
# Response probability depends strongly on faculty (correlated with fac_eff),
# level, and a faculty*sex interaction (MAR given observed variables)
# 91 students do not respong.
# NOTE: Raking will fail if a marginal is empty in the sample. For example,
# if we have 0 observations from a faculty. We can address this by combining
# faculties.

set.seed(2)
logit_resp <- 0.2 +
  ifelse(pop$level == "PhD", -0.5, ifelse(pop$level == "Masters", 0.3, 0.0)) +
  ifelse(p_female_fac[as.character(pop$faculty)] < 0.35 & pop$sex == "Female", -0.8, 0.0)

pop$p_resp <- plogis(logit_resp)

srs_invited <- draw_srs(pop, 200)
responded   <- rbinom(nrow(srs_invited), size = 1, prob = srs_invited$p_resp) == 1
samp        <- srs_invited[responded, ]

# 109 respondents out of 200
print(head(samp))
print(nrow(samp))

# basic insights
print(data.frame(Pop = W_faculty, Sample = as.numeric(prop.table(table(samp$faculty)))))
print(data.frame(Pop = W_level, Sample = as.numeric(prop.table(table(samp$leve)))))
print(data.frame(Pop = W_sex, Sample = as.numeric(prop.table(table(samp$sex)))))

# Because missingness is not MCAR, the sample average is now biased!
cat(sprintf("=== PART 3: NON-RESPONSE ON SRS (200 invited -> %d responded) ===\n",
            nrow(samp)))
est_naive <- mean(samp$satisfaction)
cat(sprintf("True Population Mean:          %.2f\n", mu_true))
cat(sprintf("Naive Unweighted Mean:         %.2f  (Bias = %+.2f)\n",
            est_naive, est_naive - mu_true))

# WHY THE BIAS?
print(tapply(pop$satisfaction, pop$faculty, mean))
print(tapply(pop$satisfaction, pop$level, mean))
print(tapply(pop$satisfaction, pop$sex, mean))

# --- 4A. Exact Cell Post-Stratification (all 120 faculty x level x sex cells) ---
cell_counts <- table(factor(samp$cell_id, levels = pop_grid$cell_id))
cell_means  <- tapply(samp$satisfaction,
                      factor(samp$cell_id, levels = pop_grid$cell_id),
                      mean)
empty_cells <- sum(cell_counts == 0)
obs_idx     <- which(cell_counts > 0)

# Many of the 120 cells are empty! Dropping empty cells leaves residual bias
est_ps_120 <- sum(pop_grid$W_c[obs_idx] * cell_means[obs_idx]) /
  sum(pop_grid$W_c[obs_idx])

# Coarser PS (20 faculties only) has fewer empty cells, but ignores level & sex
fac_counts <- table(samp$faculty)
fac_means  <- tapply(samp$satisfaction, samp$faculty, mean)
fac_obs    <- which(fac_counts > 0)
est_ps_fac <- sum(W_faculty[fac_obs] * fac_means[fac_obs]) / sum(W_faculty[fac_obs])

cat(sprintf("Exact PS (120 cells; %d empty): %.2f  (Bias = %+.2f)\n",
            empty_cells, est_ps_120, est_ps_120 - mu_true))
cat(sprintf("Coarse PS (20 faculties; %d empty): %.2f  (Bias = %+.2f)\n",
            sum(fac_counts == 0), est_ps_fac, est_ps_fac - mu_true))


# --- 4B. Raking (IPF) Assuming ONLY Marginal Shares Are Known ---
rake_weights <- function(df, targets, max_iter = 10, tol = 1e-8) {
  
  # we will be reweighing each observation
  w <- rep(1, nrow(df))
  for (it in seq_len(max_iter)) {
    # we do it for several iterations, until the raked weights match the
    # marginal distributions of our covariates (faculty, level, sex)
    cat(sprintf("--- ITERATION:     %d\n", it))
    w_old <- w
    for (var in names(targets)) {
      cat(sprintf("\t --- VARIABLE:     %s\n", var))
      # each iteration, we go through each covariate

      t_shares   <- targets[[var]]
      cur_sums   <- tapply(w, df[[var]], sum)

      cur_shares <- cur_sums / sum(w)
      
      mult <- setNames(rep(1, length(t_shares)), names(t_shares))
      present <- intersect(names(t_shares), names(cur_shares)[cur_shares > 0])
      mult[present] <- t_shares[present] / cur_shares[present]
      print(data.frame("Current reweighted share:" = cur_shares, "Target population share" = t_shares,    "Reweighing:" = mult[present]))
      w <- w * mult[as.character(df[[var]])]
    }

    if (max(abs(w - w_old)) < tol) break
  }
  w * (nrow(df) / sum(w))
}

targets <- list(
  faculty = setNames(as.numeric(W_faculty), names(W_faculty)),
  level   = setNames(as.numeric(W_level),   names(W_level)),
  sex     = setNames(as.numeric(W_sex),     names(W_sex))
)

w_rake     <- rake_weights(samp, targets)
est_rake   <- weighted.mean(samp$satisfaction, w_rake)
n_eff_rake <- (sum(w_rake)^2) / sum(w_rake^2)

cat(sprintf("Raked Mean (margins only):     %.2f  (Bias = %+.2f)\n",
            est_rake, est_rake - mu_true))

# --- 4C. MRP (Multilevel Regression + Poststratification) ---
# Main idea of MRP:
# - Fit multilevel regression model that predicts satisfaction from
# covariates.
# - Use that model to get mean of each cell.
# - Post-stratify those means.
#
# Why multilevel model? Because we typically have too many cells for
# reliable estimates within each cell using only data from that cell (no pooling).
# So we do partial pooling.
#
# In our case we have enough data for each sex and level, so we include them
# as fixed effects. But we have many faculties, so some might not have a lot of data,
# so we include them as a random effect so that each faculty informs the estimate of 
# each other faculty, proportionately more, the less data we have for that faculty.
mrp_fit <- lmer(satisfaction ~ 1 + sex + level + (1 | faculty), data = samp)

# NOTE: If we have enough data or we suspect strong interactions, we could also
# model interactions. Or include slopes, if we have some continuous predictors.
# The goal here is to have the best model of cell means, so it reduces to 
# a model selection problem. We could also use robust tabular ML models, such as
#random forests, boosting, etc.

pop_grid_fac <- transform(
  pop_grid,
  faculty = factor(faculty, levels = faculties),
  level   = factor(level,   levels = levels),
  sex     = factor(sex,     levels = sexes)
)
pop_grid_fac$pred_mrp <- predict(mrp_fit, newdata = pop_grid_fac, allow.new.levels = TRUE)
est_mrp_lmer <- sum(pop_grid_fac$W_c * pop_grid_fac$pred_mrp)

cat(sprintf("MRP Mean (lmer + W_c):         %.2f  (Bias = %+.2f)\n\n",
            est_mrp, est_mrp - mu_true))

# NOTE: Raking performs better than MRP here because non-response is strongly associated 
# with observed population characteristics (faculty, level, and sex), and raking directly 
# corrects the resulting sample-composition imbalance using known population margins. 
# MRP relies on correctly specifying the outcome model, which is difficult with only 
# 100 respondents and 120 joint cells.

# --- 4C. MRP (Random Forest Regression + Poststratification) ---
# Random forests do better than MRP.
# NOTE: We left out the part where we should justify our choice of RF by 
# comparing it with the multilevel model.
library(randomForest)

mrp_fit <- randomForest(
  satisfaction ~ faculty * sex * level,
  data = samp,
  ntree = 1000,
  mtry = 3,
  nodesize = 5
)

pop_grid_fac <- transform(
  pop_grid,
  faculty = factor(faculty, levels = faculties),
  level   = factor(level, levels = levels),
  sex     = factor(sex, levels = sexes)
)

pop_grid_fac$pred_mrp <- predict(
  mrp_fit,
  newdata = pop_grid_fac
)

est_mrp_rf <- sum(pop_grid_fac$W_c * pop_grid_fac$pred_mrp)

cat(sprintf("MRP Mean (Random Forest + W_c): %.2f  (Bias = %+.2f)\n\n",
            est_mrp, est_mrp - mu_true))


# NOTE: Raking and MRP are steps that help us get to a better estimate. When
# quantifying uncertainty in that estimate, those two steps should be done
# on each bootstrap replication. That is, as with dealing with missing values,
# these steps must be done within the bootstrap loop.

# ==============================================================================
# SUMMARY SCOREBOARD (Comparing All Estimators against Ground Truth)
# ==============================================================================
# Make sure to store est_mrp_lmer before overwriting est_mrp with Random Forest!

scoreboard <- data.frame(
  Method = c(
    "Naive Unweighted Mean",
    "Exact PS (120 cells)",
    "Coarse PS (20 faculties)",
    "Raking (IPF)",
    "MRP (lmer)",
    "MRP (Random Forest)"
  ),
  Information_Used = c(
    "None (samp only)",
    "Full 120-cell weights W_c",
    "Marginal W_faculty only",
    "All 3 margins (W_faculty, W_level, W_sex)",
    "Full W_c + partial pooling",
    "Full W_c + tree ensemble"
  ),
  Estimate = round(c(
    est_naive,
    est_ps_120,
    est_ps_fac,
    est_rake,
    est_mrp_lmer,
    est_mrp_rf
  ), 2),
  Bias = sprintf("%+.2f", c(
    est_naive    - mu_true,
    est_ps_120   - mu_true,
    est_ps_fac   - mu_true,
    est_rake     - mu_true,
    est_mrp_lmer - mu_true,
    est_mrp_rf   - mu_true
  )),
  Key_Takeaway = c(
    "Biased because non-response is MAR, not MCAR.",
    "52 empty cells force us to drop data, worsening bias.",
    "Avoids empty cells (0 empty), but ignores level & sex.",
    "Matches all 3 margins simultaneously without empty joint cells.",
    "Borrows strength across small faculties to fill all 120 cells.",
    "Captures interactions, though small-n trees lack smooth shrinkage."
  ),
  stringsAsFactors = FALSE
)

cat(sprintf("\n=== LAB 09 SUMMARY SCOREBOARD (Ground Truth = %.2f) ===\n", mu_true))
print(scoreboard, row.names = FALSE, right = FALSE)
