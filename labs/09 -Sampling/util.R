# Toy dataset (we'll treat this function as a black box) -----------------------
faculties <- c(
  "Arts", "Economics", "CS", "Law", "Medicine",
  "CivilEng", "Architecture", "Biology", "Chemistry", "Physics",
  "Education", "SocialSci", "Theology", "Pharmacy", "Veterinary",
  "Music", "Theatre", "Maritime", "HealthSci", "Agriculture"
)
levels <- c("Undergrad", "Masters", "PhD")
sexes  <- c("Female", "Male")

N <- 20000

# Uneven faculty sizes (~3% to ~7.5% each, summing to 1.00)
raw_p_fac <- c(
  Arts = 7.5, Economics = 7.5, CS = 6.5, Law = 5.5, Medicine = 5.5,
  CivilEng = 5.0, Architecture = 3.5, Biology = 4.5, Chemistry = 4.5, Physics = 4.0,
  Education = 6.0, SocialSci = 6.5, Theology = 3.0, Pharmacy = 4.0, Veterinary = 3.5,
  Music = 3.0, Theatre = 3.0, Maritime = 3.5, HealthSci = 5.5, Agriculture = 4.0
)
p_fac <- raw_p_fac / sum(raw_p_fac)

# Faculty-specific sex shares (Female share varies realistically from 0.22 to 0.78)
p_female_fac <- c(
  Arts = 0.74, Economics = 0.52, CS = 0.22, Law = 0.62, Medicine = 0.66,
  CivilEng = 0.28, Architecture = 0.58, Biology = 0.64, Chemistry = 0.55, Physics = 0.30,
  Education = 0.78, SocialSci = 0.68, Theology = 0.45, Pharmacy = 0.72, Veterinary = 0.75,
  Music = 0.58, Theatre = 0.60, Maritime = 0.24, HealthSci = 0.74, Agriculture = 0.50
)

# Faculty-specific level mixes (Undergrad, Masters, PhD)
p_lvl_mat <- matrix(
  rep(c(0.62, 0.29, 0.09), each = 20),
  nrow = 20, ncol = 3,
  dimnames = list(faculties, levels)
)

p_lvl_mat["CS", ]       <- c(0.52, 0.36, 0.12)
p_lvl_mat["Medicine", ] <- c(0.78, 0.13, 0.09)
p_lvl_mat["Physics", ]  <- c(0.50, 0.34, 0.16)
p_lvl_mat["Law", ]      <- c(0.60, 0.32, 0.08)

generate_dataset <- function() {


  
  pop_grid <- expand.grid(
    faculty = faculties,
    level   = levels,
    sex     = sexes,
    stringsAsFactors = FALSE
  )
  
  raw_W <- mapply(function(f, l, s) {
    p_s <- if (s == "Female") p_female_fac[f] else (1 - p_female_fac[f])
    p_fac[f] * p_lvl_mat[f, l] * p_s
  }, pop_grid$faculty, pop_grid$level, pop_grid$sex)
  
  # Convert to exact integer population counts summing to N = 20,000
  W_norm <- raw_W / sum(raw_W)
  N_c <- floor(N * W_norm)
  rem <- N - sum(N_c)
  if (rem > 0) {
    top_idx <- order(N * W_norm - N_c, decreasing = TRUE)[seq_len(rem)]
    N_c[top_idx] <- N_c[top_idx] + 1
  }
  
  pop_grid$N_c <- N_c
  pop_grid$W_c <- pop_grid$N_c / N
  pop_grid$cell_id <- paste(pop_grid$faculty, pop_grid$level, pop_grid$sex, sep = "|")
  
  # Expand grid into individual-level population (N = 20,000)
  pop <- pop_grid[rep(seq_len(nrow(pop_grid)), pop_grid$N_c),
                  c("faculty", "level", "sex", "cell_id")]
  rownames(pop) <- NULL
  pop$student_id <- seq_len(N)
  
  pop$faculty <- factor(pop$faculty, levels = faculties)
  pop$level   <- factor(pop$level,   levels = levels)
  pop$sex     <- factor(pop$sex,     levels = sexes)
  
  # Target variable: Teaching Satisfaction (0-100 scale)
  # Between-faculty differences (SD ~ 7) + level/sex + subtle faculty*sex interaction
  fac_eff <- setNames(round(rnorm(20, mean = 68, sd = 7.5), 1), faculties)
  lvl_eff <- c(Undergrad = 0, Masters = 4, PhD = 9)
  sex_eff <- c(Female = -2, Male = 0)
  # Interaction: women in male-heavy STEM faculties report slightly higher satisfaction
  int_eff <- ifelse(p_female_fac[as.character(pop$faculty)] < 0.35 & pop$sex == "Female", 6, 0)
  
  pop$satisfaction <- fac_eff[as.character(pop$faculty)] +
    lvl_eff[as.character(pop$level)] +
    sex_eff[as.character(pop$sex)] +
    int_eff +
    rnorm(N, mean = 0, sd = 8)
  
  return (list(pop = pop, pop_grid = pop_grid, fac_eff = fac_eff))  
}

