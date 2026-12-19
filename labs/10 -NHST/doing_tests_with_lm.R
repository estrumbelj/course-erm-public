# ==============================================================================
# Doing common statistical tests with lm()
# ==============================================================================

# ------------------------------------------------------------------------------
# Example 1: Two-sample t-test (comparing means of two groups)
#-------------------------------------------------------------------------------
# BASIC IDEA: Comparing two means is the same as estimating the additive difference
# of being in the other group as opposed to being in the reference group.
  
# Compare mpg for automatic (am = 0) vs manual (am = 1)
t_res  <- t.test(mpg ~ am, data = mtcars, var.equal = TRUE)
lm_res <- lm(mpg ~ am, data = mtcars)

c(
  diff_t_test = unname(t_res$estimate[2] - t_res$estimate[1]),
  slope_lm    = unname(coef(lm_res)["am"]),
  abs_t_test  = abs(unname(t_res$statistic)),
  abs_t_lm    = abs(coef(summary(lm_res))["am", "t value"]),
  p_t_test    = t_res$p.value,
  p_lm        = coef(summary(lm_res))["am", "Pr(>|t|)"]
)

# ------------------------------------------------------------------------------
# Example 2: Pearson correlation
#-------------------------------------------------------------------------------
# BASIC IDEA: The amount of linear dependency (what Pearson's coef. measures)
# is just the slope of the best linear fit. Of course, we have to normalize that
# to get from the slope (covariance) to the normalized covariance (correlation).
# We do this by multiplying with the ratio of the standard deviations.
# Or, we can standardize the variables beforehand, achieving the same thing.

# Correlate mpg weight and hp (a non-linear relationship, it seems)
plot(mtcars$mpg, mtcars$hp, cex = 2, pch = 15)
  
cor_p <- cor.test(mtcars$mpg, mtcars$hp, method = "pearson")
lm_p  <- lm(scale(hp) ~ scale(mpg), data = mtcars)

c(
  r_cor_test = unname(cor_p$estimate),
  r_lm_slope = unname(coef(lm_p)[2]),
  t_cor_test = unname(cor_p$statistic),
  t_lm       = coef(summary(lm_p))[2, "t value"],
  p_cor_test = cor_p$p.value,
  p_lm       = coef(summary(lm_p))[2, "Pr(>|t|)"]
)



# ------------------------------------------------------------------------------
# Example 3: Spearman correlation
#-------------------------------------------------------------------------------
# BASIC IDEA: Non-parametric (monotonic) Spearman correlaton is just Pearson
# correlation on ranked data (removing the effect of distance, keeping the order).

# Correlate car weight and qsec
cor_s <- cor.test(mtcars$mpg, mtcars$hp, method = "spearman", exact = FALSE)
lm_s  <- lm(scale(rank(hp)) ~ scale(rank(mpg)), data = mtcars)

c(
  rho_cor_test = unname(cor_s$estimate),
  rho_lm_slope = unname(coef(lm_s)[2]),
  p_cor_test   = cor_s$p.value,
  p_lm         = coef(summary(lm_s))[2, "Pr(>|t|)"]
)

# ------------------------------------------------------------------------------
# Example 4: ANOVA (generalization of t-test to 3 or more groups)
#-------------------------------------------------------------------------------
# BASIC IDEA: Testing if at least one group has a different mean is the same
# as fitting a lm() with group membership as a categorical predictor and asking
# if that model is better than the intercept-only model (= same mean for all).
# If group membership contributes significantly to model fit, then at least one
# of the means must carry some information. If all means were the same, an
# intercept-only model would be as good.

# Traditional ANOVA
aov_fit <- aov(mpg ~ factor(cyl), data = mtcars)
summary(aov_fit)

# Linear Model (exact same model under the hood!)
lm_fit <- lm(mpg ~ factor(cyl), data = mtcars)
anova(lm_fit)

# Verify that aov(), anova(lm()), and summary(lm()) give identical F & p-values
aov_tab <- summary(aov_fit)[[1]]
lm_tab  <- anova(lm_fit)
lm_f    <- summary(lm_fit)$fstatistic # c(value, numdf, dendf)
lm_p    <- pf(lm_f["value"], lm_f["numdf"], lm_f["dendf"], lower.tail = FALSE)

c(
  F_aov        = aov_tab[1, "F value"],
  F_anova_lm   = lm_tab[1, "F value"],
  F_summary_lm = unname(lm_f["value"]),
  p_aov        = aov_tab[1, "Pr(>F)"],
  p_anova_lm   = lm_tab[1, "Pr(>F)"],
  p_summary_lm = unname(lm_p)
)
