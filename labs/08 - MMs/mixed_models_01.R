library(DHARMa)
library(ggplot2)
library(lme4)

plot_shrinkage <- function(df, df_full, m_mixed) {
  # 1. Sample statistics (from df) and ground truth (from df_full)
  raw_means  <- tapply(df$Distance, df$Competition, mean, na.rm = TRUE)
  n_shots    <- tapply(df$Distance, df$Competition, length)
  true_means <- tapply(df_full$Distance, df_full$Competition, mean, na.rm = TRUE)
  
  # 2. Mixed-model estimates (aligned by competition name)
  mixed_est  <- coef(m_mixed)$Competition
  comp_names <- rownames(mixed_est)
  
  plot_df <- data.frame(
    Competition = comp_names,
    n           = as.numeric(n_shots[comp_names]),
    raw_mean    = as.numeric(raw_means[comp_names]),
    mixed_mean  = mixed_est[, "(Intercept)"],
    true_mean   = as.numeric(true_means[comp_names])
  )
  
  # Order competitions by ground truth mean
  plot_df$Competition <- factor(
    plot_df$Competition,
    levels = plot_df$Competition[order(plot_df$true_mean)]
  )
  
  grand_mean <- fixef(m_mixed)[["(Intercept)"]]
  
  # 3. Build shrinkage plot
  est_breaks <- c(
    "Sample raw mean (no pooling)",
    "Mixed model (partial pooling)",
    "Ground truth (df_full)"
  )
  
  p <- ggplot(plot_df, aes(y = Competition)) +
    geom_vline(xintercept = grand_mean, linetype = "dashed", color = "gray40") +
    geom_segment(
      aes(x = raw_mean, xend = mixed_mean, yend = Competition),
      arrow = arrow(length = grid::unit(0.18, "cm")),
      color = "gray50"
    ) +
    geom_point(
      aes(x = raw_mean,
          color = "Sample raw mean (no pooling)",
          shape = "Sample raw mean (no pooling)",
          size  = n),
      alpha = 0.85
    ) +
    geom_point(
      aes(x = mixed_mean,
          color = "Mixed model (partial pooling)",
          shape = "Mixed model (partial pooling)"),
      size = 3
    ) +
    geom_point(
      aes(x = true_mean,
          color = "Ground truth (df_full)",
          shape = "Ground truth (df_full)"),
      size = 3.5
    ) +
    scale_color_manual(
      name   = "Estimate",
      breaks = est_breaks,
      values = c(
        "Sample raw mean (no pooling)"  = "#D55E00",
        "Mixed model (partial pooling)" = "#0072B2",
        "Ground truth (df_full)"        = "#009E73"
      )
    ) +
    scale_shape_manual(
      name   = "Estimate",
      breaks = est_breaks,
      values = c(
        "Sample raw mean (no pooling)"  = 16,
        "Mixed model (partial pooling)" = 16,
        "Ground truth (df_full)"        = 18
      )
    ) +
    labs(
      title    = "Shrinkage vs. Ground Truth Competition Means",
      subtitle = "Dashed line = sample grand mean; arrows show shrinkage from sample mean to mixed-model estimate",
      x        = "Shot Distance",
      y        = "Competition",
      size     = "Sample shots (n)"
    ) +
    theme_minimal()
  
  plot(p)
}


# NOTE: We will assume that this is a representative sample of shots for each
# competition in the dataset. This is in fact not the case, because it was collected
# over a small number of games from each competition. But we will ignore that,
# because the structure of the data is the same as if it were a representative
# sample (the results we get, of course, will not be the same).

# Read & inspect the dataset ---------------------------------------------------
df_full <- read.csv("data/basketball.csv", sep = ";", stringsAsFactors = TRUE)
df      <- read.csv("data/basketball_sample.csv", sep = ";", stringsAsFactors = TRUE)
str(df)
head(df)

# We will be working on a smaller dataset that is a random sample from the full
# dataset with approximately the same proportion of shots per competition as the
# full dataset. The full dataset will be a proxy "ground" truth. While it still 
# has some uncertainty associated with the parameters of interest, the "mitakes"
# we make on the smaller dataset will be much larger and obvious.

# Pseudoreplication mistake ----------------------------------------------------
# First, we will focus on modeling shot distance. We will start with as simple
# intercept-only model.

# "Ground truth:"
mean(df_full$Distance)

# Fitting an intercept only model, we get an estimate of mean distance 4.43 +/- 0.27.
# This is more than 2 SE away from "ground truth", suggesting that we were either very
# unlucky with the sample or we are doing something wrong.
m_null <- lm(Distance ~ 1, data = df)
summary(m_null)

# If we look at the mean distance per competition, we can see that there seem to be
# large differences between competitions. In fact, the standard deviation between
# competitions is very large (0.79), much larger than the standard error of the mean.
tapply(df$Distance, df$Competition, mean)
tapply(df$Distance, df$Competition, length)
sd(tapply(df$Distance, df$Competition, mean))

# This suggest that we should not be treating the distances as independent.
# If we don't take into account the hierarchical nature of the data, we overestimate
# the number of independent samples/information we have (pseudoreplication).

# A possible solution is to add a fixed effect for Competition. One of the competitions
# will be the reference competition and will go into the intercept.

m_comp <- lm(Distance ~ Competition, data = df)
summary(m_comp)

# The summary of coefficients reveals that we have both very large variability within
# each competition and between competitions. If we don't model by competition,
# instead lumping all the samples together, the uncertainty in mean distance will be,
# with a large-enough sample, reduce to an arbitrarily small number, obscuring the
# differences between competitions. Once we split it by competition, we immediately
# realize that with a larger sample, only the within-competition uncertainty can be reduced,
# while the differences between competitions will stabilize, but remain.

# Now let's explore if it is sensible to model competition with a random effect,
# instead of a fixed effect.
#
# i) It is reasonable to model these competitions as representative sample from
# all competitions. In particular, if we want to be able to predict the mean for
# a new competition.
#
# ii) We assume that competitions are similar and we want to use information
# from other competitions to inform the mean of each competition, especially
# when the number of samples per competition is small. Similarly, this is useful
# when the number of competitions is large. In that case, a mixed model is very
# similar to regularization in machine learning - by modeling coefficients as
# beta_i ~ N(0, sigma^2_competition), we are putting a squared (L2) penalty 
# on their deviations from 0.

# The model shows the estimate of between-competition variability in mean Distance
# of 0.43 and a similar residual standard error as the intercept model (2.7).
m_mixed <- lmer(Distance ~ 1 + (1 | Competition), data = df)
summary(m_mixed)

# This mixed-model characteristic of regularization (shrinkage towards the mean; 
# partial pooling) is illustrated in the plot below. Compared to the fixed-effect
# model (orange), the mixed effect model estimated means (blue) are pulled
# toward the grand mean across competitions. The smaller the sample size, the
# larger the shrinkage towards the mean.
#
# If we look at the ground truth estimates (green diamonds), SLO1 and NBA means
# are pulled in the right direction, while the U16 and U14 competition means are pulled
# in the wrong direction. On average, if the competitions are similar, this will
# result in a better model:
plot_shrinkage(df, df_full, m_mixed)

# On the full dataset, we can also observe shrinkage, but it is very small, 
# because we already have a very large sample size for every competition.
# A mixed model (partial pooling) is a compromise between complete pooling
# (treating all competitions as the same => lower uncertainty, but obscuring differences)
# and no pooling (fixed effect for competition => modeling differences, 
# but not sharing information and resulting in higher uncertainty). That is,
# we rely on pooled information when the sample size is small and put increasingly
# more weight on the competition mean, when the sample size grows.
m_mixed_f <- lmer(Distance ~ 1 + (1 | Competition), data = df_full)
plot_shrinkage(df_full, df_full, m_mixed_f)

# Let's also diagnose our mixed model:

# The standard inspection of the distribution of residuals reveals that the 
# residuals are not distributed according to the assumed distribution (Gaussian MM).
# It seems to be wider in the middle and a bit skewed:
sim_res <- simulateResiduals(fittedModel = m_mixed, plot = TRUE)

# If that is not clear from the QQ plot, we can always plot a histogram of distance.
# We can see that it in fact has two modes:
hist(df$Distance)

#In general, this indicates that we are mixing two different regimes. It could be 
# that the two regimes are differences between competitions, but basketball knowledge
# tells us that the shots are either close to the basket or 3pt shots (there are fewer
# midrange shots in modern basketball). So, this is not a difference between competitions
# as much as it is a characteristic of basketball:
ggplot(df, aes(x = Distance)) +
  geom_histogram(bins = 30, fill = "steelblue", color = "white") +
  facet_wrap(~ Competition) +
  labs(
    title = "Distribution of Shot Distance by Competition",
    x = "Distance",
    y = "Count"
  ) +
  theme_minimal()

# Note that checking residuals separately for each competition doesn't show any problems
# - the sample sizes are too small to indicate any issue with certainty:
plotResiduals(sim_res, form = df$Competition)

# The plot() diagnostic for leverage/outliers works for lm() and glm(), but
# not mixed models! Finally, there are some moderately influential points, but nothing 
# really bad:
cd <- cooks.distance(m_mixed)
plot(cd, type = "h", ylab = "Cook's distance", main = "Influential Shots")
abline(h = 4 / nrow(df), col = "red", lty = 2)

# NOTE: We will not be dealing with the non-Gaussian residuals in this lab. First,
# it is important to understand the consequences: if the sample size is big enough,
# the estimates and standard errors will be fine. What will be affected are predictive
# intervals (when predicting new observations), as we misunderstand their distribution.
# To deal with the issue, we need to transform distance or use a suitable generalized
# mixed model.

# We can also test within-group uniformity AND between-group homogeneity of variance:
testCategorical(sim_res, catPred = df$Competition)

