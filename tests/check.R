# Run after run.R from the repository root.
source("R/models.R")
args <- commandArgs(trailingOnly = TRUE)
d <- read_players(if (length(args)) args[1] else "data/baseball.dat.txt")
models <- fit_models(d)
actual <- t(vapply(models, score, numeric(5)))
expected <- rbind(c(0, 0, 1.0372, 1.1783, 3.0575),
                  c(.6527, .6464, .5862, .7092, 1.6931),
                  c(.7975, .7925, .4082, .5452, 1.3661))
stopifnot(all(abs(actual - expected) < 0.00005))
for (model in models) {
  errors <- loo_errors(model)
  for (i in c(1, 169, 337)) {
    refit <- lm(formula(model), data = d[-i, ])
    error <- log(d$salary[i]) - predict(refit, newdata = d[i, ])
    stopifnot(abs(errors[i] - error) < 1e-8)
  }
}
bad <- d
bad$salary[1] <- 0
tmp <- tempfile()
write.table(bad, tmp, row.names = FALSE, col.names = FALSE)
stopifnot(inherits(try(read_players(tmp), silent = TRUE), "try-error"))
unlink(tmp)
message("Model benchmarks, direct refits and invalid input checks passed.")
