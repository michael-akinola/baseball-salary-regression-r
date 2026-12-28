# Fixed specifications from the historical notebook, plus a null benchmark.
read_players <- function(path) {
  fields <- c("salary", "average", "obp", "runs", "hits", "doubles",
              "triples", "homers", "rbi", "walks", "strikeouts", "steals",
              "errors", "eligible", "free_agent", "arb_eligible", "arbitrated", "player")
  d <- read.table(path, header = FALSE, quote = '"', comment.char = "",
                  col.names = fields, stringsAsFactors = FALSE, row.names = NULL)
  stopifnot(nrow(d) == 337L, identical(names(d), fields),
            all(vapply(d[1:17], is.numeric, logical(1))),
            all(is.finite(as.matrix(d[1:17]))), all(d$salary > 0),
            all(as.matrix(d[14:17]) %in% 0:1), !anyNA(d$player))
  d$player <- trimws(d$player)
  stopifnot(all(nzchar(d$player)))
  d
}

fit_models <- function(d) {
  baseline <- log(salary) ~ hits + rbi + walks + strikeouts + errors + eligible
  formulas <- list(null = log(salary) ~ 1, baseline = baseline,
                   expanded = update(baseline, . ~ . + free_agent + arb_eligible))
  lapply(formulas, function(f) lm(f, data = d, na.action = na.fail))
}

loo_errors <- function(fit) {
  # Exact leave-one-out residuals for ordinary least squares.
  h <- hatvalues(fit)
  stopifnot(fit$rank == length(coef(fit)), all(h < 1 - 1e-10))
  residuals(fit) / (1 - h)
}

score <- function(fit) {
  e <- loo_errors(fit)
  s <- summary(fit)
  c(r2 = s$r.squared, adjusted_r2 = s$adj.r.squared,
    loo_mae = mean(abs(e)), loo_rmse = sqrt(mean(e^2)),
    median_factor = exp(median(abs(e))))
}
