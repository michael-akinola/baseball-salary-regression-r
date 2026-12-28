# Reading the expanded regression

Run `Rscript run.R` and then `Rscript inference.R` from the repository root. Both accept the same optional local input path.

## Residuals and uncertainty

The studentized Breusch–Pagan test gives 22.15 on 8 degrees of freedom (p < 0.01). The squared residuals vary systematically with the predictors. Use the HC3 columns in `results/inference.csv` for approximate 95% intervals under independent observations. HC3 adjusts uncertainty for unequal variance and leverage. It leaves fitted salaries unchanged.

The free-agent coefficient is −0.271. Its standard error rises from 0.105 to 0.133 under HC3, leaving the upper confidence limit close to zero. The estimate compares players with the same measured performance and eligibility. Contract timing and unmeasured differences limit interpretation.

The middle 90% of in-sample log residuals range from −0.723 to 0.849. Exponentiating gives observed salaries around 0.49 to 2.34 times the fitted geometric salary. These empirical quantiles describe this sample. They are unsuitable as prediction intervals. Use the residual and scale-location panels in `results/diagnostics.pdf` to inspect curvature and changing spread.

## Sensitivity to individual players

17 players exceed the Cook's distance screening threshold of 4/337. Juan Samuel has the largest value (0.166). All players remain in the analysis. Check unusual records against the source before considering any exclusions.

`results/influence.csv` ranks cases by Cook's distance. Leverage measures unusual predictor combinations, while externally studentized residuals measure unexpected outcomes. The largest absolute single-player shift in the free-agent coefficient is 0.067, so no single deletion reverses its sign. Joint deletions could have larger effects. See `results/variance-test.csv` for the variance test.
