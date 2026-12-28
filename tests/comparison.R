source("R/models.R")
args <- commandArgs(trailingOnly = TRUE)
d <- read_players(if (length(args)) args[1] else "data/baseball.dat.txt")
read_result <- function(name) read.csv(paste0("results/comparison/", name, ".csv"))
p <- read_result("predictions")
s <- read_result("scores")
tuning <- read_result("tuning")
stopifnot(identical(d$player, p$player), max(abs(p$log_salary - log(d$salary))) < 1e-10,
          identical(sort(as.integer(table(p$fold))), c(67L, 67L, 67L, 68L, 68L)),
          nrow(s) == 6, setequal(s$method, c("mean", "ols", "ridge", "lasso", "elastic_net", "forest")),
          nrow(tuning) == 15, all(table(tuning$fold, tuning$method) == 1),
          all(tuning$lambda > 0), nrow(read_result("folds")) == 30)
for (k in 1:5) {
  test <- p$fold == k
  ref <- fit_models(d[!test, ])$expanded
  stopifnot(max(abs(p$ols[test] - predict(ref, d[test, ]))) < 1e-8,
            max(abs(p$mean[test] - mean(p$log_salary[!test]))) < 1e-8)
}
for (i in seq_len(nrow(s))) {
  e <- p[[s$method[i]]] - p$log_salary
  stopifnot(abs(s$rmse[i] - sqrt(mean(e^2))) < 1e-10,
            abs(s$mae[i] - mean(abs(e))) < 1e-10)
}
message("All held-out predictions and score checks passed.")
