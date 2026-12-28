source("R/models.R")
args <- commandArgs(trailingOnly = TRUE)
d <- read_players(if (length(args)) args[1] else "data/baseball.dat.txt")
fit <- fit_models(d)$expanded
x <- model.matrix(fit)
n <- nrow(x)
p <- ncol(x)
e <- residuals(fit)

# Koenker's studentized Breusch-Pagan statistic, including an intercept.
aux <- lm(I(e^2) ~ x[, -1, drop = FALSE])
stat <- n * summary(aux)$r.squared
bp <- data.frame(statistic = stat, df = p - 1,
                 p_value = pchisq(stat, p - 1, lower.tail = FALSE))

# Each row is beta(full) - beta(without i). Their cross-product is HC3.
delta <- sweep(x %*% summary(fit)$cov.unscaled, 1, loo_errors(fit), "*")
se <- sqrt(diag(crossprod(delta)))
b <- coef(fit)
margin <- qt(.975, df.residual(fit)) * se
out <- data.frame(term = names(b), estimate = b, classical_se = sqrt(diag(vcov(fit))),
                  hc3_se = se, lower = b - margin, upper = b + margin,
                  max_abs_change = apply(abs(delta), 2, max),
                  sensitive_player = d$player[apply(abs(delta), 2, which.max)])
cook <- cooks.distance(fit)
players <- data.frame(player = d$player, fitted_log = fitted(fit), residual = e,
                      observed_to_fitted = exp(e), studentized = rstudent(fit),
                      leverage = hatvalues(fit), cook = cook, review = cook > 4/n)

# Historical data regression checks and independent case deletion checks.
stopifnot(abs(stat - 22.1513082) < 1e-6, sum(players$review) == 17,
          abs(se["free_agent"] - .13311096) < 1e-7)
for (i in unique(c(1, which.max(cook), which.max(hatvalues(fit))))) {
  refit <- lm(formula(fit), data = d[-i, ])
  stopifnot(max(abs(b - coef(refit) - delta[i, ])) < 1e-8)
}
dir.create("results", showWarnings = FALSE)
write.csv(bp, "results/variance-test.csv", row.names = FALSE)
write.csv(out, "results/inference.csv", row.names = FALSE)
write.csv(players[order(-cook), ], "results/influence.csv", row.names = FALSE)
print(bp)
print(out)
