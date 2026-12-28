balanced_folds <- function(n, k) sample(rep_len(seq_len(k), n))

compare_models <- function(d, seed = 1992L) {
  set.seed(seed)
  # Only the fixed, numeric expanded inputs enter the design matrix.
  x <- as.matrix(d[c("hits", "rbi", "walks", "strikeouts", "errors",
                     "eligible", "free_agent", "arb_eligible")])
  y <- log(d$salary)
  outer <- balanced_folds(nrow(d), 5)
  alphas <- c(ridge = 0, lasso = 1, elastic_net = .5)
  grid <- 10^seq(2, -5, length.out = 100)
  pred <- matrix(NA_real_, nrow(d), 6,
                 dimnames = list(NULL, c("mean", "ols", names(alphas), "forest")))
  tuning <- list()
  for (k in 1:5) {
    test <- outer == k
    train <- !test
    a <- x[train, , drop = FALSE]
    b <- x[test, , drop = FALSE]
    response <- y[train]
    pred[test, "mean"] <- mean(response)
    ols <- lm.fit(cbind(1, a), response)
    pred[test, "ols"] <- cbind(1, b) %*% ols$coefficients

    # Share inner splits across penalties. Each fit standardizes its own training rows.
    inner <- balanced_folds(length(response), 5)
    for (method in names(alphas)) {
      cv <- glmnet::cv.glmnet(a, response, alpha = alphas[[method]],
                              foldid = inner, lambda = grid, standardize = TRUE,
                              type.measure = "mse")
      pred[test, method] <- as.numeric(predict(cv, newx = b, s = "lambda.min"))
      tuning[[length(tuning) + 1L]] <- data.frame(
        fold = k, method = method, lambda = cv$lambda.min,
        boundary = cv$lambda.min %in% range(grid))
    }
    forest <- randomForest::randomForest(x = a, y = response, ntree = 500,
                                         mtry = 2, nodesize = 5)
    pred[test, "forest"] <- predict(forest, b)
  }
  stopifnot(all(is.finite(pred)))
  err <- sweep(pred, 1, y)
  summarize <- function(e) {
    rmse <- sqrt(colMeans(e^2))
    data.frame(method = colnames(e), rmse = rmse, mae = colMeans(abs(e)),
               delta_vs_ols = rmse - unname(rmse["ols"]), row.names = NULL)
  }
  scores <- summarize(err)
  by_fold <- do.call(rbind, lapply(1:5, function(k) {
    data.frame(fold = k, summarize(err[outer == k, , drop = FALSE]))
  }))
  list(scores = scores[order(scores$rmse), ], folds = by_fold,
       predictions = data.frame(player = d$player, fold = outer, log_salary = y, pred),
       tuning = do.call(rbind, tuning))
}
