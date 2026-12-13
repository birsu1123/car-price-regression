# Required R packages for analysis/car_price_analysis.qmd
# Run once:  source("analysis/packages.R")

pkgs <- c(
  "tidyverse",     # dplyr, ggplot2, stringr, readr
  "broom",         # tidy() coefficient tables
  "car",           # vif() — GVIF for factors
  "MASS",          # stepAIC()
  "fastDummies"    # dummy encoding (used for exploratory dummies)
)

installed <- rownames(installed.packages())
to_install <- setdiff(pkgs, installed)
if (length(to_install)) install.packages(to_install)

invisible(lapply(pkgs, library, character.only = TRUE))
cat("R packages ready:", paste(pkgs, collapse = ", "), "\n")
