source("R/models.R")
args <- commandArgs(trailingOnly = TRUE)
if (length(args) > 1L) stop("Usage: Rscript run.R [local-data-file]")
path <- if (length(args)) args[1] else "data/baseball.dat.txt"
if (!length(args) && !file.exists(path)) {
  dir.create("data", showWarnings = FALSE)
  tmp <- tempfile(tmpdir = "data")
  download.file("https://jse.amstat.org/datasets/baseball.dat.txt", tmp, mode = "wb")
  invisible(read_players(tmp))
  stopifnot(file.rename(tmp, path))
}
players <- read_players(path)
fits <- fit_models(players)
metrics <- t(vapply(fits, score, numeric(5)))
print(round(metrics, 4))

dir.create("results", showWarnings = FALSE)
write.csv(data.frame(model = rownames(metrics), metrics),
          "results/metrics.csv", row.names = FALSE)
fit <- fits$expanded
write.csv(data.frame(player = players$player, salary_thousands = players$salary,
                     loo_log_prediction = log(players$salary) - loo_errors(fit),
                     leverage = hatvalues(fit), cooks_distance = cooks.distance(fit)),
          "results/players.csv", row.names = FALSE)
capture.output(summary(fit), confint(fit), anova(fits$baseline, fit),
               sessionInfo(), file = "results/model.txt")
pdf("results/diagnostics.pdf", width = 10, height = 8)
par(mfrow = c(2, 2))
plot(fit, which = c(1, 2, 3, 5))
invisible(dev.off())
