# ==============================================================================
# Iterative Mixed-Model Building with Observation-Level LOOCV Log-Predictive
# Density (Keeping the Food Delivery Dataset sim_df)
# ==============================================================================

library(lme4)
library(ggplot2)
library(DHARMa)
set.seed(42)

# ------------------------------------------------------------------------------
# 1. RECREATE THE DATASET (same sim_df)
# ------------------------------------------------------------------------------
n_rest <- 15
n_cour <- 15
n_dish <- 15
n_obs  <- 550

rest_levels <- sprintf("R%02d", 1:n_rest)
cour_levels <- sprintf("C%02d", 1:n_cour)
dish_levels <- sprintf("D%02d", 1:n_dish)

w <- (1:15)^2

Restaurant <- factor(c(
  rep(rest_levels, each = 4),
  sample(rest_levels, n_obs - 60, replace = TRUE, prob = w)
), levels = rest_levels)

Courier <- factor(c(
  rep(cour_levels, times = 4),
  sample(cour_levels, n_obs - 60, replace = TRUE, prob = w)
), levels = cour_levels)

Dish <- factor(c(
  rep(c(dish_levels[-1], dish_levels[1]), times = 4),
  sample(dish_levels, n_obs - 60, replace = TRUE, prob = w)
), levels = dish_levels)

Red_Lights      <- c(rep(0:3, each = 15), rpois(n_obs - 60, lambda = 2))
Extra_Items <- c(rep(0:3, each = 15), rpois(n_obs - 60, lambda = 2))
Distance_km <- round(runif(n_obs, 0.5, 8.0), 2)

sim_df <- data.frame(Restaurant, Courier, Dish, Distance_km, Red_Lights, Extra_Items)

rest_int <- rnorm(n_rest, 0, 3.5); names(rest_int) <- rest_levels
cour_re  <- MASS::mvrnorm(
  n_cour, mu = c(0, 0),
  Sigma = matrix(c(2.0^2, 0.4 * 2.0 * 0.6, 0.4 * 2.0 * 0.6, 0.6^2), nrow = 2)
)
rownames(cour_re) <- cour_levels
dish_slope <- rnorm(n_dish, 0, 1.0); names(dish_slope) <- dish_levels

sim_df$Delivery_Time <- 10 +
  3.0 * sim_df$Distance_km +
  1.2 * sim_df$Red_Lights +
  1.5 * sim_df$Extra_Items +
  rest_int[as.character(sim_df$Restaurant)] +
  cour_re[as.character(sim_df$Courier), 1] +
  cour_re[as.character(sim_df$Courier), 2] * sim_df$Red_Lights +
  dish_slope[as.character(sim_df$Dish)] * sim_df$Extra_Items +
  rnorm(n_obs, mean = 0, sd = 1.5)


# ------------------------------------------------------------------------------
# 2. REUSABLE LOOCV LOG-PREDICTIVE DENSITY FUNCTIONS (works for lm & lmer)
# ------------------------------------------------------------------------------

# Computes observation-level LOOCV log-predictive density: log p(y_i | y_{-i})
# Uses warm starts (theta) for lmer to speed up refits without changing the optimum.
loocv_lpd <- function(model, data) {
  y        <- data[[all.vars(formula(model))[1]]]
  is_mer   <- inherits(model, "merMod")
  fit_call <- getCall(model)
  fit_call$data <- quote(train_df)
  if (is_mer) fit_call$start <- getME(model, "theta")
  
  sapply(seq_len(nrow(data)), function(i) {
    train_df <- data[-i, , drop = FALSE]
    fit_i    <- suppressMessages(suppressWarnings(eval(fit_call)))
    mu_i     <- if (is_mer) predict(fit_i, data[i, ], allow.new.levels = TRUE) else predict(fit_i, data[i, ])
    dnorm(y[i], mean = mu_i, sd = sigma(fit_i), log = TRUE)
  })
}

compare_loocv <- function(lpd1, lpd2) {
  diff_i    <- lpd2 - lpd1
  n         <- length(diff_i)
  elpd_diff <- sum(diff_i)
  se_diff   <- sqrt(n * var(diff_i))
  
  data.frame(
    Model     = c(deparse(substitute(lpd1)), deparse(substitute(lpd2))),
    ELPD_LOO  = c(sum(lpd1), sum(lpd2)),
    SE_ELPD   = c(sqrt(n * var(lpd1)), sqrt(n * var(lpd2))),
    ELPD_Diff = c(0, elpd_diff),
    SE_Diff   = c(0, se_diff),
    Z_Diff    = c(NA, elpd_diff / se_diff)
  )
}


# Looking at distance slope ----------------------------------------------------

# Intercept-only baseline:
m0    <- lm(Delivery_Time ~ 1, data = sim_df)
loo_0 <- loocv_lpd(m0, sim_df)

# Looking at intercept-only residuals against distance, it seems like distance
# has the same slope for all restaurants, couriers, etc. So we'll add it as a
# fixed effect for now:

ggplot(sim_df, aes(x = Distance_km, y = resid(m0))) +
  geom_point(alpha = 0.35, color = "steelblue") +
  geom_smooth(method = "lm", color = "#D55E00") +
  labs(
    title = "Step 1 Motivation: m0 Residuals vs. Distance_km",
    x = "Distance (km)", y = "m0 Residuals (min)"
  ) +
  theme_minimal()

# LOOCV comparison confirms that this is a better model:
m1    <- lm(Delivery_Time ~ 1 + Distance_km, data = sim_df)
loo_1 <- loocv_lpd(m1, sim_df)
compare_loocv(loo_0, loo_1)

# NOTE: We are using leave-one-delivery-out. Maybe leave-one-restaurant or
# leave-one-courier out would be more appropriate, depending on context.

# Looking at restaurants -------------------------------------------------------

# Plotting the current best model's residuals by restaurant, we can see that 
# there are big differences between restaurants. We'll assume that we are interested
# in general understanding (predicting for new restaurants) and that this is just a 
# sample of restaurants - therefore, a random effect. A fixed effect for restaurants
# would also be justified, for example, if these are all the restaurants.

ggplot(data.frame(Restaurant = sim_df$Restaurant, resid = resid(m1)),
       aes(x = reorder(Restaurant, resid, FUN = median), y = resid)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_boxplot(fill = "steelblue", alpha = 0.7) +
  labs(
    title = "Step 2 Motivation: m1 Residuals by Restaurant",
    x = "Restaurant (sorted by median residual)", y = "m1 Residuals (min)"
  ) +
  theme_minimal()

# Again, LOOCV confirms that the new model is better:
m2    <- lmer(Delivery_Time ~ 1 + Distance_km + (1 | Restaurant), data = sim_df)
loo_2 <- loocv_lpd(m2, sim_df)
compare_loocv(loo_1, loo_2)

# Looking at number of red lights ----------------------------------------------

# The couriers seem to differ in both baseline delivery and slope againts the
# number of red lights:
ggplot(data.frame(Red_Lights = sim_df$Red_Lights, Courier = sim_df$Courier, resid = resid(m2)),
       aes(x = Red_Lights, y = resid, color = Courier)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_point(alpha = 0.25, size = 1.2) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.8) +
  labs(
    title = "Step 3 Motivation: m2 Residuals vs. Red Lights by Courier",
    subtitle = "Couriers differ both at Red_Lights = 0 (intercept) and in steepness (slope)",
    x = "Red Lights", y = "m2 Residuals (min)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

# We consider a fixed slope on red lights first, but a random intercept on courier:
m3a    <- lmer(Delivery_Time ~ 1 + Distance_km + Red_Lights +
                 (1 | Restaurant) + (1 | Courier), data = sim_df)
loo_3a <- loocv_lpd(m3a, sim_df)
compare_loocv(loo_2, loo_3a)

# What about a random slope on red lights instead? It looks a little better:
m3b    <- lmer(Delivery_Time ~ 1 + Distance_km + Red_Lights +
                 (1 | Restaurant) + (1 + Red_Lights | Courier), data = sim_df)
loo_3b <- loocv_lpd(m3b, sim_df)
compare_loocv(loo_3a, loo_3b)


# What about the extra items? --------------------------------------------------

# m3b residuals vs. Extra_Items colored by Dish:
ggplot(data.frame(Extra_Items = sim_df$Extra_Items, Dish = sim_df$Dish, resid = resid(m3b)),
       aes(x = Extra_Items, y = resid, color = Dish)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_point(alpha = 0.25, size = 1.2) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.8) +
  labs(
    title = "Step 4 Motivation: m3b Residuals vs. Extra_Items by Dish",
    subtitle = "Lines cluster near 0 when Extra_Items = 0, then fan out by Dish",
    x = "Extra Items", y = "m3b Residuals (min)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

# The model assuming that extra items have same slope for all dishes:
m4    <- lmer(Delivery_Time ~ 1 + Distance_km + Red_Lights + Extra_Items +
                (1 | Restaurant) + (1 + Red_Lights | Courier), data = sim_df)
loo_4 <- loocv_lpd(m4, sim_df)
compare_loocv(loo_3b, loo_4)

# But the by-dish random slope for extra items is even better:
m_full <- lmer(Delivery_Time ~ 1 + Distance_km + Red_Lights + Extra_Items +
                 (1 | Restaurant) + (1 + Red_Lights | Courier) + (0 + Extra_Items | Dish),
               data = sim_df)
loo_full <- loocv_lpd(m_full, sim_df)
compare_loocv(loo_4, loo_full)

# Some diagnostics -------------------------------------------------------------

# No particularly influential points:
cd <- cooks.distance(m_full)
plot(cd, type = "h", ylab = "Cook's distance")


# Basic diagnostics look fine:
sim_res <- simulateResiduals(fittedModel = m_full, n = 1000, plot = TRUE)

# We can test for each categorical variable
testCategorical(sim_res, catPred = sim_df$Restaurant)
testCategorical(sim_res, catPred = sim_df$Courier)
testCategorical(sim_res, catPred = sim_df$Dish)

# We can also do it for the numerical/continuous predictors:
plotResiduals(sim_res, form = sim_df$Distance_km)
plotResiduals(sim_res, form = sim_df$Red_Lights)
plotResiduals(sim_res, form = sim_df$Extra_Items)
