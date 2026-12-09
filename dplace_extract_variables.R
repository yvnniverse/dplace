
###########
# How to compute missing values for parameters in D-PLACE (CLDF)
#
# Key idea (CLDF-specific):
#   In this dataset, "missing" usually means there is *no row at all* in ValueTable
#   for a given (society, variable) pair — not that Value == NA in an existing row.
#
# Table mapping in D-PLACE CLDF:
#   - LanguageTable: the “societies” / ethnolinguistic groups (unit of analysis), keyed by ID
#   - ParameterTable: the variables/parameters (what is measured), keyed by ID
#   - ValueTable: the coded observations, keyed by (Soc_ID, Var_ID)
#
# We will:
#   (1) pick the parameters of interest (gender-related)
#   (2) build the full set of society × parameter combinations that could exist
#   (3) mark which combinations actually appear in ValueTable
#   (4) summarise missingness per parameter

library(dplyr)
library(stringr)
library(tidyr)

# 1) List all “gender” parameters ---------------------------------------------
# ParameterTable holds metadata about each variable:
#   ID        = variable identifier (e.g., "EA078" or "B009")
#   category  = thematic grouping (we filter for categories containing "gender")
#   type      = measurement type (e.g., categorical vs continuous)
#
# This creates a small “lookup table” for the variables we care about.

params_tbl <- d$tables$ParameterTable %>% filter(str_detect(tolower(category), "gender")) %>%
  select(Var_ID = ID,Name,category,type)
params_tbl

# Optional sanity check:
# nrow(params_tbl)  # how many gender-related variables did we capture?


# 2) Build the society × parameter grid ---------------------------------------
# LanguageTable$ID is the society identifier used throughout D-PLACE.
# crossing() creates every possible combination of:
#   each society (Soc_ID) × each gender variable (Var_ID)
#
# This grid represents the "complete data matrix" we'd have if every society
# had every gender variable coded.

grid <- tidyr::crossing(
  Soc_ID = d$tables$LanguageTable$ID,
  Var_ID = params_tbl$Var_ID
)

# 3) Identify which values are observed ---------------------------------------
# ValueTable contains the *observations*. There can be multiple rows per
# society-variable pair (e.g., multiple sources/years), so we use distinct()
# to reduce to: "does at least one observation exist?"

observed <- d$tables$ValueTable %>%
  filter(Var_ID %in% params_tbl$Var_ID) %>%
  distinct(Soc_ID, Var_ID) %>%
  mutate(has_value = TRUE)

# 4) Compute missingness and join metadata ------------------------------------
# left_join(grid, observed) keeps all possible pairs and adds has_value where present.
# If a pair had no observation, has_value will be NA -> we convert to FALSE.
#
# Then we summarise by variable:
#   n_societies  = total societies in the grid (same for every variable)
#   n_observed   = societies that have at least one observation for that variable
#   n_missing    = societies without any observation row for that variable
#   pct_missing  = missing fraction

gender_missing <- grid %>%
  left_join(observed, by = c("Soc_ID", "Var_ID")) %>%
  mutate(has_value = if_else(is.na(has_value), FALSE, TRUE)) %>%
  group_by(Var_ID) %>%
  summarise(
    n_societies = n(),
    n_observed  = sum(has_value),
    n_missing   = n_societies - n_observed,
    pct_missing = n_missing / n_societies,
    .groups = "drop"
  ) %>%
  left_join(params_tbl, by = "Var_ID") %>%
  arrange(desc(pct_missing))

# 5) Save / inspect results ---------------------------------------------------
# Write the missingness table to disk so you can share it or use it downstream.
# (It will be saved in your current working directory; use getwd() to check.)
write.csv(gender_missing, "dplace_gender_variables_missing_values.csv")

# Optional: view the top few most-missing gender variables
# head(gender_missing, 20)

          