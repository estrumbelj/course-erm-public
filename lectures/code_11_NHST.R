library(ggplot2)

plot_t_test <- function(n = 100, confidence = NULL, sided = "two",
                        t_obs = NULL, m = 10000) {
  sided <- match.arg(sided, c("two", "right", "left"))

  t_stat <- function(x, mu0 = 0) (mean(x) - mu0) / (sd(x) / sqrt(length(x)))
  sim_t  <- replicate(m, t_stat(rnorm(n, mean = 0, sd = 1)))
  
  t_crit <- NULL
  if (!is.null(confidence)) {
    alpha <- 1 - confidence
    t_crit <- switch(sided,
                     two   = qt(1 - alpha / 2, df = n - 1),
                     right = qt(1 - alpha, df = n - 1),
                     left  = qt(alpha, df = n - 1))
  }
  
  x_vals <- c(t_obs, t_crit)
  x_max  <- if (is.null(x_vals)) 5 else max(5, abs(x_vals) + 0.5)
  x_lim  <- c(-x_max, x_max)
  
  p <- ggplot(data.frame(t = sim_t), aes(x = t)) +
    geom_histogram(aes(y = ..density..), binwidth = 0.1,
                   fill = "steelblue", color = "white", alpha = 0.7)
  
  info <- paste0("n = ", n)
  
  if (!is.null(t_crit)) {
    if (sided == "two") {
      p <- p +
        stat_function(fun = dt, args = list(df = n - 1), xlim = c(-x_max, -t_crit),
                      n = 500, geom = "area", fill = "red", alpha = 0.35) +
        stat_function(fun = dt, args = list(df = n - 1), xlim = c(t_crit, x_max),
                      n = 500, geom = "area", fill = "red", alpha = 0.35) +
        geom_vline(xintercept = c(-t_crit, t_crit), linetype = "dashed", color = "darkred")
      info <- paste0(info, " | ", confidence * 100, "% two-sided cutoff: ±", round(t_crit, 2))
    } else if (sided == "right") {
      p <- p +
        stat_function(fun = dt, args = list(df = n - 1), xlim = c(t_crit, x_max),
                      n = 500, geom = "area", fill = "red", alpha = 0.35) +
        geom_vline(xintercept = t_crit, linetype = "dashed", color = "darkred")
      info <- paste0(info, " | ", confidence * 100, "% right-sided cutoff: ", round(t_crit, 2))
    } else {
      p <- p +
        stat_function(fun = dt, args = list(df = n - 1), xlim = c(-x_max, t_crit),
                      n = 500, geom = "area", fill = "red", alpha = 0.35) +
        geom_vline(xintercept = t_crit, linetype = "dashed", color = "darkred")
      info <- paste0(info, " | ", confidence * 100, "% left-sided cutoff: ", round(t_crit, 2))
    }
  }
  
  p <- p +
    stat_function(fun = dt, args = list(df = n - 1),
                  xlim = x_lim, n = 500, color = "red", linewidth = 1)
  
  if (!is.null(t_obs)) {
    p_val <- switch(sided,
                    two   = 2 * pt(-abs(t_obs), df = n - 1),
                    right = pt(t_obs, df = n - 1, lower.tail = FALSE),
                    left  = pt(t_obs, df = n - 1, lower.tail = TRUE))
    p <- p + geom_vline(xintercept = t_obs, color = "black", linewidth = 1)
    info <- paste0(info, " | sample t = ", round(t_obs, 2),
                   " (p = ", signif(p_val, 3), ")")
  }
  
  p +
    coord_cartesian(xlim = x_lim) +
    labs(subtitle = info, x = "t-statistic", y = "Density") +
    theme_minimal()
}


diy_t.test <- function(x, alternative = c("two.sided", "less", "greater"),
                       mu = 0, conf.level = 0.95) {

  alternative <- match.arg(alternative)
  
  # test statistic
  n      <- length(x)
  mx     <- mean(x)
  df     <- n - 1
  stderr <- sd(x) / sqrt(n)
  tstat  <- (mx - mu) / stderr
  
  # p-value
  pval <- switch(alternative,
                 less      = pt(tstat, df),
                 greater   = pt(tstat, df, lower.tail = FALSE),
                 two.sided = 2 * pt(-abs(tstat), df))
  
  # confidence interval
  cint <- switch(alternative,
                 less      = c(-Inf, mx + qt(conf.level, df) * stderr),
                 greater   = c(mx - qt(conf.level, df) * stderr, Inf),
                 two.sided = mx + c(-1, 1) * qt((1 + conf.level) / 2, df) * stderr)
  attr(cint, "conf.level") <- conf.level
  
  structure(
    list(statistic = c(t = tstat), parameter = c(df = df), p.value = pval,
         conf.int = cint, estimate = c("mean of x" = mx), null.value = c(mean = mu),
         stderr = stderr, alternative = alternative, method = "My One Sample t-test",
         data.name = deparse(substitute(x))),
    class = "htest"
  )
}


library(ggplot2)

# TOY DGP ----------------------------------------------------------------------
# Samples from a physics experiment. Mean > 0 indicates the presence of a new
# partical. Here we assume that there indeed is a new particle, but it is difficult
# to detect in the noise, so a large number of repetitions of the experiment is required.

set.seed(1)

mu <- 0.01
ss <- 5

x_small <- rnorm(100, mu, ss)   # small experiment 
x_large <- rnorm(1500000, mu, ss) # large experiment


# ==============================================================================
# 1| Applying the built-in t-test for a single mean
# ==============================================================================

# on the small sample, we do not reject H0
print(t.test(x_small, mu = 0, alt = "greater", conf.level = 0.95))

# on the large sample, we do reject H0
print(t.test(x_large, mu = 0, alt = "greater", conf.level = 0.95))


# ==============================================================================
# 2| Deconstructing the t-test
# ==============================================================================

# the test statistic
t_stat <- function(x, mu0 = 0) {
  n <- length(x)
  (mean(x) - mu0) / (sd(x) / sqrt(n))
}

# the distribution of the test statistic under H0 (simulated vs exact)
# NOTE: Because we standardize anyway, we can assume H0 standard deviation is 1

# Simulate m samples under H0 (any positive sd gives the exact same distribution)
n     <- 100
sim_t <- replicate(10000, t_stat(rnorm(n, mean = 0, sd = 1)))

plot_t_test(n)

# the critical region (assuming 95% confidence level, and H1: mu > 0)
plot_t_test(n, confidence = 0.95, sided = "right")

# the actual test statistic
plot_t_test(n, confidence = 0.95, sided = "right", t_obs = t_stat(x_small, mu = 0))

# the actual test statistic on the large sample
plot_t_test(n, confidence = 0.95, sided = "right", t_obs = t_stat(x_large, mu = 0))

# NOTE: Larger sample has a much smaller mean, yet we are more certain that
# the data were not generated from N(mu = 0, ), because our sample is so large!
print(mean(x_small))
print(mean(x_large))

# ==============================================================================
# 3| p-value = the largest confidence (smallest risk) where we would still reject
# ==============================================================================
print(t.test(x_small, alt = "greater"))
ts <- t_stat(x_small, mu = 0)
pt(ts, df = length(x_small) - 1, lower.tail = FALSE)

# ==============================================================================
# 4| DIY t-test
# ==============================================================================
print(t.test(x_small, alternative = "greater"))
print(diy_t.test(x_small, alternative = "greater"))

# ==============================================================================
# 5| Long-run error rates
# ==============================================================================

n       <- 1500000
m       <- 1000     # Simulated experiments per truth state (H0 and H1)
alpha   <- 0.05
mu_alt  <- 0.01
sd_true <- 5 

t_stat <- function(x, mu0 = 0) (mean(x) - mu0) / (sd(x) / sqrt(length(x)))
t_crit <- qt(1 - alpha, df = n - 1)   # One-sided right-tailed (two-sided: abs(...) > qt(1 - alpha / 2, df = n - 1))

# Simulate m runs under H0 (no signal) and m runs under H1 (small signal)
reject_H0 <- replicate(m, t_stat(rnorm(n, mean = 0,      sd = sd_true))) > t_crit
reject_H1 <- replicate(m, t_stat(rnorm(n, mean = mu_alt, sd = sd_true))) > t_crit

TP <- sum(reject_H1);  FN <- sum(!reject_H1)
FP <- sum(reject_H0);  TN <- sum(!reject_H0)

# 1. 2x2 Decision Matrix
counts <- matrix(
  c(TP, FN,
    FP, TN),
  nrow = 2, byrow = TRUE,
)
print(counts)

# 2. Labeled Long-Run Error & Power Summary
summary_tbl <- data.frame(
  Outcome = c("TP", "FP", "FN", "TN"),
  Label   = c("Power (1 - beta)",
              "Type I Error (alpha)",
              "Type II Error (beta = 1 - Power)",
              "True Negative (1 - alpha)"),
  Count   = c(TP, FP, FN, TN),
  
  Rate    = round(c(TP, FP, FN, TN) / m, 3)
)
print(summary_tbl, row.names = FALSE)

# NOTE: Low power samples can in the long run lead to a lot of incorrect conclusions,
# as the number of false positives will be of the same order as the number of true positives.
# In our example, with n = 100, approximately one half the positives are false positives!



# ==============================================================================
# 6| The t-test is based on a linear model!
# ==============================================================================
# A one-sample t-test is practically equivalent to fitting an intercept only
# model to the variable of interest and reasoning from the CI/SE of the only
# coefficient. NOTE: If we want to test mean other than 0, we should subtract
# that mean from all samples and test 0 on that modified data.


mu0  <- 0      # Null mean of interest
conf <- 0.95
B    <- 10000

# Shift y by mu0 so H0 becomes 0 (works for both lm() and bootstrap)
df <- data.frame(y = x_small - mu0)

est      <- coef(lm(y ~ 1, data = df))
boot_est <- replicate(B, coef(lm(y ~ 1, data = df[sample(nrow(df), replace = TRUE), , drop = FALSE])))

# 95% Bootstrap Percentile CIs (for y - mu0) 
ci_two     <- quantile(boot_est, c((1 - conf) / 2, 1 - (1 - conf) / 2))
ci_greater <- c(quantile(boot_est, 1 - conf), Inf)   # H1: mu > mu0 (reject if ci_greater[1] > 0)
ci_less    <- c(-Inf, quantile(boot_est, conf))      # H1: mu < mu0 (reject if ci_less[2] < 0)

# we get the p-value by inverting the confidence interval: asking what fraction of
# the bootstrap distribution crossed 0 (or mu0 if you didn't subtract mu0 first):
p_greater <- mean(boot_est <= 0)                       # H1: mu > mu0
p_less    <- mean(boot_est >= 0)                       # H1: mu < mu0
p_two     <- min(1, 2 * min(p_greater, p_less))        # H1: mu != mu0

print(ci_greater)
print(p_greater)




# ==============================================================================
# 6| Wilcoxon signed-rank test via a linear model (and bootstrap median!)
# ==============================================================================
# Non-parametric counterpart to the one-sample (or paired) t-test.
# For paired data (x1, x2), simply set y <- x2 - x1.
# Lindelov's LM equivalent replaces raw values with their signed ranks (N > 14).

# ==============================================================================
# 8| Wilcoxon signed-rank vs. Lindelov LM vs. Bootstrap Median (Exponential data)
# ==============================================================================
# For Exp(1): true mean = 1, true median = log(2) ≈ 0.693, pseudo-median ≈ 0.839
# We test H0 against the TRUE median (log(2)):

set.seed(1)
x   <- rexp(50, rate = 1.1) # 1
mu0 <- log(2)
B   <- 5000

# 1. Classical Wilcoxon signed-rank test (rejects due to asymmetry!)
p_wilcox <- wilcox.test(x, mu = mu0)$p.value

# 2. Lindelov's LM equivalent (matches Wilcoxon, also rejects!)
signed_rank <- function(z) sign(z) * rank(abs(z))
p_lindelov  <- coef(summary(lm(signed_rank(x - mu0) ~ 1)))[1, "Pr(>|t|)"]

# 3. Bootstrap the median (no ranks, no symmetry assumption, keeps real units!)
boot_med <- replicate(B, median(sample(x, replace = TRUE)))
ci_med   <- quantile(boot_med, c(0.025, 0.975))
p_boot   <- min(1, 2 * min(mean(boot_med <= mu0), mean(boot_med >= mu0)))

# Compare p-values and check the median CI against true mu0
print(round(c(wilcox_p = p_wilcox, lindelov_p = p_lindelov, boot_median_p = p_boot), 4))
print(round(c(est_median = median(x), ci_med, true_median = mu0), 4))

# ==============================================================================
# 7| Two-sample t-test (with unequal variances) via linear model + bootstrap!
# ==============================================================================
# A two-sample t-test is equivalent to fitting a linear model with a binary
# group indicator (0 = control, 1 = treatment). The slope beta_1 equals the
# difference in group means (mean_treat - mean_ctrl).
#
# Unequal variances: OLS summary()/confint() pools variances (Student's t-test).
# Bootstrapping within each group automatically accounts for unequal variances
# (matching Welch's t-test) without switching models or computing Welch df!
set.seed(1)
x_ctrl  <- rnorm(200, mean = 0.0, sd = 1)   # Large group, small variance
x_treat <- rnorm(100, mean = 2.0, sd = 5)   # Small group, large variance

delta0 <- 0
conf   <- 0.95
B      <- 5000

# Subtract delta0 from treatment so H0 becomes beta_1 = 0
df <- data.frame(
  y     = c(x_ctrl, x_treat - delta0),
  group = rep(c(0, 1), c(length(x_ctrl), length(x_treat)))
)

est <- coef(lm(y ~ group, data = df))["group"]

# Within-group bootstrap handles unequal variances automatically (like Welch's t-test)
i0 <- which(df$group == 0)
i1 <- which(df$group == 1)
boot_est <- replicate(B, {
  idx <- c(sample(i0, replace = TRUE), sample(i1, replace = TRUE))
  coef(lm(y ~ group, data = df[idx, ]))["group"]
})

ci   <- quantile(boot_est, c((1 - conf) / 2, 1 - (1 - conf) / 2))
pval <- min(1, 2 * min(mean(boot_est <= 0), mean(boot_est >= 0)))

print(c(est = unname(est) + delta0, se = sd(boot_est), ci + delta0, p.value = pval))

# Regular R t-test (Welch by default) for comparison
t.test(x_treat, x_ctrl, mu = delta0, conf.level = conf)




# ==============================================================================
# 9| Correlation (Pearson & Spearman): cor.test vs. Lindelov LM vs. Bootstrap
# ==============================================================================
set.seed(1)
n <- 60
x <- rnorm(n)
y <- 0.35 * x + rnorm(n)
# Uncomment 1 leverage outlier to watch Pearson collapse while Spearman holds:
# x <- c(x, 5); y <- c(y, -5)

B <- 5000

# --- 1. PEARSON ---
ct_p   <- cor.test(x, y, method = "pearson")
lm_p   <- lm(scale(y) ~ 1 + scale(x))   # scale() makes slope == r without changing t or p
boot_p <- replicate(B, {
  idx <- sample(length(x), replace = TRUE)
  cor(x[idx], y[idx], method = "pearson")
})

pearson_tbl <- rbind(
  cor.test  = c(est = unname(ct_p$estimate), lo = ct_p$conf.int[1], hi = ct_p$conf.int[2], p = ct_p$p.value),
  lindelov  = c(est = unname(coef(lm_p)[2]), confint(lm_p)[2, ], p = coef(summary(lm_p))[2, "Pr(>|t|)"]),
  bootstrap = c(est = cor(x, y), quantile(boot_p, c(0.025, 0.975)),
                p = min(1, 2 * min(mean(boot_p <= 0), mean(boot_p >= 0))))
)

# --- 2. SPEARMAN ---
ct_s   <- cor.test(x, y, method = "spearman", exact = FALSE)  # exact = FALSE uses t_{n-2}, matching lm()
lm_s   <- lm(scale(rank(y)) ~ 1 + scale(rank(x)))
boot_s <- replicate(B, {
  idx <- sample(length(x), replace = TRUE)
  cor(x[idx], y[idx], method = "spearman")
})

spearman_tbl <- rbind(
  cor.test  = c(est = unname(ct_s$estimate), lo = NA, hi = NA, p = ct_s$p.value),  # cor.test omits Spearman CI
  lindelov  = c(est = unname(coef(lm_s)[2]), confint(lm_s)[2, ], p = coef(summary(lm_s))[2, "Pr(>|t|)"]),
  bootstrap = c(est = cor(x, y, method = "spearman"), quantile(boot_s, c(0.025, 0.975)),
                p = min(1, 2 * min(mean(boot_s <= 0), mean(boot_s >= 0))))
)

print(round(pearson_tbl, 4))
print(round(spearman_tbl, 4))



# ==============================================================================
# 10| Chi-square test of independence via a Poisson GLM (log-linear model)
# ==============================================================================
tbl <- matrix(
  c(25, 45, 30,    # Control (n = 100)
    12, 43, 45),   # AI Tutor (n = 100)
  nrow = 2, byrow = TRUE,
  dimnames = list(group = c("Control", "AI_Tutor"),
                  grade = c("Fail", "Pass", "Honors"))
)

# 1. Classical Pearson Chi-square test
cs <- chisq.test(tbl)

# 2. Equivalent Poisson GLM (long format: one row per cell count)
df <- as.data.frame(as.table(tbl))   # Columns: group, grade, Freq

m_indep <- glm(Freq ~ group + grade, data = df, family = poisson()) # H0: independent
m_dep   <- glm(Freq ~ group * grade, data = df, family = poisson()) # H1: interaction (dependent)

# Exact Pearson Chi-square statistic from the independence GLM residuals:
chi2_glm  <- sum(residuals(m_indep, type = "pearson")^2)
p_pearson <- pchisq(chi2_glm, df = df.residual(m_indep), lower.tail = FALSE)

# Standard GLM Likelihood-Ratio (Deviance) test comparing nested models:
lrt <- anova(m_indep, m_dep, test = "Chisq")

print(round(c(
  chisq_test_stat   = unname(cs$statistic),
  glm_pearson_stat  = chi2_glm,
  glm_deviance_stat = lrt[2, "Deviance"]
), 4))

print(round(c(
  chisq_test_p   = cs$p.value,
  glm_pearson_p  = p_pearson,
  glm_deviance_p = lrt[2, "Pr(>Chi)"]
), 4))



# ==============================================================================
# 11| One-way ANOVA: aov() vs. LOOCV ELPD model comparison
# ==============================================================================
set.seed(1)
n_per <- 40
df <- data.frame(
  group = factor(rep(c("A", "B", "C"), each = n_per)),
  y     = c(rnorm(n_per, mean = 0.0, sd = 1),
            rnorm(n_per, mean = 0.5, sd = 1),
            rnorm(n_per, mean = 1.2, sd = 1))
)

# 1. Classical one-way ANOVA (identical to anova(lm(y ~ 1), lm(y ~ group)))
fit_aov <- aov(y ~ group, data = df)
p_aov   <- summary(fit_aov)[[1]][1, "Pr(>F)"]

# 2. LOOCV ELPD comparing m0 (y ~ 1) vs. m1 (y ~ group)
n <- nrow(df)
d <- numeric(n)

for (i in seq_len(n)) {
  train <- df[-i, ]
  
  m0 <- lm(y ~ 1,     data = train)
  m1 <- lm(y ~ group, data = train)
  
  # Out-of-sample log-predictive density using MLE residual SD (takeaway_04)
  lp0 <- dnorm(df$y[i], mean = predict(m0, df[i, ]), sd = sqrt(mean(resid(m0)^2)), log = TRUE)
  lp1 <- dnorm(df$y[i], mean = predict(m1, df[i, ]), sd = sqrt(mean(resid(m1)^2)), log = TRUE)
  
  d[i] <- lp1 - lp0   # Pointwise ELPD difference (takeaway_05)
}

# p-value on the n predictive differences (two-sided: != 0, one-sided: m1 beats m0)
p_loocv_two     <- t.test(d)$p.value
p_loocv_greater <- t.test(d, alternative = "greater")$p.value

print(summary(fit_aov))
print(c(
  elpd_diff       = sum(d),
  se_elpd_diff    = sqrt(n) * sd(d),
  p_aov           = p_aov,
  p_loocv_two     = p_loocv_two,
  p_loocv_greater = p_loocv_greater
))