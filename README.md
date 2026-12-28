# MLB hitter salaries and contract eligibility

How much does contract status help explain a player's salary? Adding free-agent status and arbitration eligibility reduced leave-one-out prediction error by **23.1%** on the log scale. Both models already include free-agency eligibility.

The study covers 337 non-pitchers who played in both 1991 and 1992. It relates 1991 performance and contract indicators to the natural log of 1992 salary measured in thousands of US dollars.

## Results

| Model | Adjusted R² | Held-out MAE | Held-out RMSE | Median error factor |
| --- | ---: | ---: | ---: | ---: |
| Mean log salary | 0.0000 | 1.0372 | 1.1783 | 3.06× |
| Baseline | 0.6464 | 0.5862 | 0.7092 | 1.69× |
| Expanded | 0.7925 | 0.4082 | 0.5452 | 1.37× |

The baseline uses hits, runs batted in, walks, strikeouts, errors and free-agency eligibility. The expanded model adds two indicators for free-agent status and arbitration eligibility.

**What does 1.37× mean?** For half the players, the larger of predicted and actual salary was at most about 1.37 times the smaller. For a $1 million salary, that factor corresponds to a prediction between roughly $730,000 and $1.37 million.

Adjusted R² measures fit on the full sample. MAE and RMSE use log units. Each prediction excludes the corresponding player from estimation. For ordinary least squares, dividing each residual by one minus its leverage gives exactly the error from leaving that row out. The tests compare this shortcut with explicit refits.

These specifications come from the original analysis of this same cohort. Validation holds the formulas fixed and cannot account for prior variable selection. Contract information may be unavailable before negotiations. The results describe historical associations and do not establish causality or performance in later seasons.

## Do more flexible models improve prediction?

The [model comparison](docs/comparison.md) benchmarks ridge, lasso, elastic net and random forest against expanded OLS and a mean predictor using shared five-fold splits. This optional analysis requires two additional packages.

## Reproduce with base R

Run from the repository root with R 4.x. No additional packages are required.

```sh
Rscript run.R
Rscript tests/check.R
```

The first run downloads [Watnik's data](https://jse.amstat.org/datasets/baseball.dat.txt) from the Journal of Statistics Education and caches it in `data/baseball.dat.txt`. See the [codebook](https://jse.amstat.org/datasets/baseball.txt) for field definitions and sources. For offline use, supply the same local file path to both commands as an argument.

| Generated file | Contents |
| --- | --- |
| `results/metrics.csv` | Full precision model comparison |
| `results/players.csv` | Held-out log predictions, leverage and Cook's distance for the expanded model |
| `results/model.txt` | Expanded coefficients, confidence intervals, nested F-test and R environment |
| `results/diagnostics.pdf` | Residual, normal Q–Q, scale-location and leverage plots |

[Model code](R/models.R) · [Validation checks](tests/check.R) · [Original notebook](Prediction_of_Baseball_Hitters_Salary_in_R.ipynb)

## How reliable are the coefficient estimates?

Run `Rscript inference.R` after the main analysis. The [diagnostic guide](docs/inference.md) explains why uncertainty varies across players and how individual observations affect the estimates.

## Historical notebook

The notebook preserves the initial exploratory work and saved results. Its legacy HTTP import may fail. Use the scripts above for the current analysis.

In the R console, install the packages used by the notebook and register the kernel.

```r
install.packages(c(
  "IRkernel", "funModeling", "naniar", "nortest", "dplyr",
  "car", "faraway", "gvlma", "alr3", "MASS", "moments"
))
IRkernel::installspec(user = TRUE)
```

Open the notebook in Jupyter or VS Code, select the R kernel and run the cells in order.

## Credits

Michael A. Akinola, with contributions from Adebukola C. Aladeyelu, Afeez A. Oladokun and Eniola E. Oladele.
