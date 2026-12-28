# Comparing salary predictions

Run from the repository root with R 4.x. Install dependencies once.

```sh
Rscript -e 'install.packages(c("glmnet", "randomForest"), repos="https://cloud.r-project.org")'
Rscript run.R
Rscript compare.R
Rscript tests/comparison.R
```

Each script accepts the same optional path to the original data. The comparison workflow also publishes the output directory as **salary-comparison**.

## Evaluation design

Seed 1992 assigns each player to one of five outer folds. All six methods predict each player exactly once using the other four folds. The benchmark predicts the training mean of log salary. All other methods use the expanded regression's eight inputs.

Ridge, lasso and elastic net use alpha values of 0, 1 and 0.5. Five inner folds shared across methods select the penalty with minimum mean squared error on a fixed log grid. Scaling occurs within glmnet fits. The forest uses 500 trees, two candidate predictors per split and minimum node size five. Forest settings were fixed in advance.

## Reading results/comparison

- **scores.csv** ranks pooled predictions by log RMSE. A negative delta means lower error than expanded OLS on the same folds. MAE gives less weight to large misses.
- **folds.csv** shows whether the advantage persists across splits. A small lead confined to one fold warrants caution.
- **predictions.csv** pairs each player with the held-out predictions on the natural log scale in thousands of dollars.
- **tuning.csv** records the chosen penalties. A boundary flag calls for checking a wider grid.
- **session.txt** records package and R versions.

Use the OLS score in this comparison for all relative claims. The main README uses leave-one-out validation and its scores are on different splits. A single partition cannot establish a stable winner. Selecting the best method on these results also introduces optimism. Test on another season before using a model for contract decisions.
