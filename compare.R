source("R/models.R")
source("R/compare.R")
args <- commandArgs(trailingOnly = TRUE)
d <- read_players(if (length(args)) args[1] else "data/baseball.dat.txt")
result <- compare_models(d)
dir.create("results/comparison", recursive = TRUE, showWarnings = FALSE)
for (name in names(result)) {
  write.csv(result[[name]], paste0("results/comparison/", name, ".csv"), row.names = FALSE)
}
capture.output(sessionInfo(), file = "results/comparison/session.txt")
print(result$scores, row.names = FALSE, digits = 5)
if (any(result$tuning$boundary)) message("Inspect boundary penalties before interpreting rankings.")
