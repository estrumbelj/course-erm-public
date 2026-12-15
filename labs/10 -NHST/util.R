vis_chi_sq <- function(sim_test, test_stat, conf_level = 0.95) {
  crit_val <- qchisq(conf_level, df = 1)
  x_max <- max(sim_test, test_stat, crit_val, na.rm = TRUE) * 1.05
  
  hist(
    sim_test, breaks = 40, freq = FALSE,
    xlim = c(0, x_max),
    main = expression(paste("Null Distribution of ", chi^2, " Under Fair Coin")),
    xlab = expression(chi^2 ~ "Statistic"),
    col = "lightgray", border = "white"
  )
  
  # Shade the critical (rejection) region: chi^2 >= crit_val
  usr <- par("usr")
  rect(
    xleft = crit_val, ybottom = 0,
    xright = usr[2],  ytop = usr[4],
    col = rgb(1, 0.5, 0, alpha = 0.15), border = NA
  )
  
  # Theoretical Chi-sq (df = 1) curve, critical cutoff, and observed statistic
  curve(dchisq(x, df = 1), from = 0.001, to = x_max, add = TRUE, col = "steelblue", lwd = 2)
  abline(v = crit_val,  col = "darkorange3", lwd = 2, lty = 3)
  abline(v = test_stat, col = "firebrick",   lwd = 2, lty = 2)
  
  legend(
    "topright",
    legend = c(
      "Theoretical Chi-sq (df = 1)",
      sprintf("%.0f%% critical cutoff (%.2f); shaded = reject H0", conf_level * 100, crit_val),
      sprintf("Observed statistic (%.2f)", test_stat)
    ),
    col = c("steelblue", "darkorange3", "firebrick"),
    lwd = 2, lty = c(1, 3, 2), bty = "n"
  )
}