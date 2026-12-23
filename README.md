# MLB hitter salaries and contract eligibility

How much more variation in salary can a regression explain when it includes free-agent status and arbitration eligibility? In this historical MLB sample, adding those two variables increased adjusted R² from **0.6464 to 0.7925**.

[Read the original R notebook](Prediction_of_Baseball_Hitters_Salary_in_R.ipynb)

## Study design

The sample covers non-pitchers who played at least one MLB game in both 1991 and 1992. The analysis uses 1991 performance measures to model the natural logarithm of 1992 salary using ordinary least squares.

| Model | Predictors | R² | Adjusted R² |
| --- | --- | ---: | ---: |
| Baseline | Hits, runs batted in, walks, strikeouts, errors and free-agency eligibility | 0.6527 | 0.6464 |
| Expanded | Baseline plus 1991 free-agent status and arbitration eligibility | 0.7975 | 0.7925 |

The expanded model explains about 14.5 percentage points more of the observed variation in log salary. These figures describe in-sample fit. They do not establish a causal effect or measure performance on future seasons.

The notebook also examines multicollinearity and checks whether individual players disproportionately influence the estimates.

## Running the notebook

To view the saved results, open the notebook above. To rerun the analysis locally, start with R and Jupyter installed. In the R console, install the packages used by the notebook and register the kernel.

```r
install.packages(c(
  "IRkernel", "funModeling", "naniar", "nortest", "dplyr",
  "car", "faraway", "gvlma", "alr3", "MASS", "moments"
))
IRkernel::installspec(user = TRUE)
```

Open the notebook in Jupyter or VS Code, select the R kernel and run the cells in order.

**Reproducibility limits.** The import cell reads the [original Journal of Statistics Education dataset](http://www.amstat.org/publications/jse/datasets/baseball.dat.txt) over HTTP. Check that the endpoint returns the expected data table before running the analysis. Package versions are unpinned, and the historical data link and package availability have not been verified.

## Credits

Michael A. Akinola, with contributions from Adebukola C. Aladeyelu, Afeez A. Oladokun and Eniola E. Oladele.
