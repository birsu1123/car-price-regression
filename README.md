# Car Price Regression — What Actually Drives a Car's Price?

**Multiple linear regression on 205 cars (26 attributes) to separate what genuinely moves price from what only looks like it does.**

MSc Business Analytics coursework (SMM634, Bayes Business School) — analysis, model selection and write-up are the group's; the raw dataset is public (see [`data/README.md`](data/README.md)).

---

## TL;DR

- A 33-parameter linear model explains **94.7% of price variance** (R² = .947, Adj. R² = .937), with a residual standard error of **$2,009** — large in absolute terms, but small against a price range of $5k–$45k.
- Two features dominate: **rear-mounted engine** (+$10,307, p < .001) and **body size** — car width alone is worth **+$925 per inch** (p < .001). Engine displacement and horsepower add a further $54 and $34 per unit.
- **Brand is worth real money, but only four brands**: BMW (+$9,459), Buick (+$8,836), Jaguar (+$6,691), Porsche (+$4,912) are individually significant; the other 17 are indistinguishable from the baseline once engineering specs are controlled for.
- Driver-side attributes (drive wheel, door count, fuel type) and `symboling` add nothing.
- **The model is heteroscedastic and right-skewed.** Log-transforming price fixes the diagnostics and turns coefficients into percentage premiums (BMW: **+44%**), which is the version I would publish.
- **Stepwise selection did not improve AIC** (3,732.7 vs 3,729.7 for the fuller model). The reduced model was kept for interpretability and low VIF — stated as a judgement call, not as an optimum.

---

## The question

Car prices are set by a mix of engineering, packaging and brand. This analysis asks which attributes carry a price signal once the others are controlled for — i.e. what a manufacturer is actually being paid for, and what a buyer is paying a premium for without getting hardware in return.

**Outcome:** `price` (continuous).
**Candidates:** 16 attributes plus a derived `Brand` field — engine size, horsepower, bore ratio, dimensions, weight, body style, drive wheel, engine location, fuel type, aspiration, doors, cylinders, `symboling`, and highway MPG.

## Data

| | |
|---|---|
| Observations | **205** cars |
| Raw columns | **26** (Kaggle *Car Price* dataset — **not redistributed**, see [`data/README.md`](data/README.md)) |
| Missing values | none |
| Outcome shape | strongly right-skewed; median well below mean, few $40k+ cars |

![Distribution of car price](figures/05_price_distribution.png)

Brand and model had to be parsed out of a single free-text `CarName` field. Raw data contained **27 distinct brand spellings** — duplicates like `maxda`, `porcshce`, `toyouta`, `vokswagen`/`vw`, `alfa-romero` — collapsed to **22 canonical brands** (21 dummies plus a baseline); cylinder and door counts were stored as words (`four`, `six`) and were recoded to integers. `car_ID` and `CarName` were then dropped.

## Method

1. **EDA** — missingness check (none), outcome distribution, correlation matrix against `price`.
2. **Correlation screening** — drop predictors with no linear relationship to price, and resolve redundant pairs on domain logic (`citympg` vs `highwaympg`, `curbweight` vs `enginesize`).
3. **Initial model** — all surviving candidates, 16 predictors + brand dummies.
4. **Multicollinearity** — GVIF on the initial fit showed `carlength` (4.60), `wheelbase` (3.83) and `curbweight` (5.91) above the danger line *(GVIF^(1/2·df))*; `curbweight`, `carlength` and `wheelbase` were removed in two steps. Final fit: every GVIF^(1/2·df) below **3.3**.
5. **Variable selection** — bidirectional stepwise (`stepAIC`) from the null model, scope = the reduced candidate set.
6. **Diagnostics** — residuals vs fitted, Q-Q, scale-location, residuals vs leverage, plus a refit on `log(price)` to check whether the violations were scale artefacts.

## Results

| Model | RSE | R² | Adj. R² | F | AIC |
|---|---|---|---|---|---|
| Initial (16 predictors + brand) | 1,954 | .9531 | .9402 | 73.9 | **3,729.7** |
| After VIF removals | 2,020 | .9489 | .9361 | 73.8 | 3,741.2 |
| **Final (stepwise, 33 params)** | **2,009** | **.947** | **.9368** | **92.6** | 3,732.7 |

The final model is significant overall, **F(33,171) = 92.6, p < .001**.

Read this table honestly rather than as a win: the **initial** model already had the best R² (.953), the best adjusted R² (.940) and the lowest AIC (3,729.7). Stepwise selection did not improve on it. What the final model buys is interpretability and usable inference — every VIF^(1/2·df) under 3.3, no redundant size terms competing with each other — at a cost of ~0.6pp of R². That is a defensible trade for an explanatory model, but it should be described as a trade, not as an optimum.

![Predicted vs actual](figures/01_predicted_vs_actual.png)

**What carries the price**

| Predictor | Estimate | p |
|---|---|---|
| Rear engine location | **+$10,307** | < .001 |
| Brand: BMW | **+$9,459** | < .001 |
| Brand: Buick | +$8,836 | < .001 |
| Brand: Jaguar | +$6,691 | .001 |
| Brand: Porsche | +$4,912 | .033 |
| Engine size (per unit) | +$53.55 | < .001 |
| Horsepower (per hp) | +$34.10 | .001 |
| Car width (per inch) | +$925 | < .001 |
| Hatchback body | −$3,800 | < .001 |
| Bore ratio | −$2,278 | .032 |
| Turbo aspiration | +$914 | .060 |

![Coefficient plot](figures/03_coefficient_plot.png)

![Estimated brand effects](figures/04_brand_effects.png)

Three readings that matter more than the individual p-values:

- **Size beats badge.** A one-inch wider car is worth $925 with no brand change; the cumulative effect of packaging (width, engine size, horsepower) explains more of the price spread than brand does. Luxury names are then paid *on top* of that.
- **The premium is concentrated, not general.** Only BMW, Buick, Jaguar and Porsche clear significance. Reading "Audi +$1,879" or "Renault −$1,907" as real brand effects would be overreading noise — their confidence intervals cross zero.
- **Body style is a discount, not a driver.** Relative to the reference body, hatchback/hardtop/sedan/wagon are all $3.3k–$3.8k cheaper once size and engine are held constant — i.e. the premium body type here is the one left out (convertible).

## Diagnostics and the log model

![Diagnostic plots](figures/02_diagnostics.png)

The residual plots show mild non-linearity and **variance that grows with fitted price** (scale-location): a few high-price cars (17, 75, 67) pull the upper tail. Rather than delete them, price was log-transformed and the whole pipeline re-run:

| Log(price) model | RSE | R² | Adj. R² | AIC |
|---|---|---|---|---|
| Initial | .1171 | .9575 | .946 | −250.4 |
| After VIF removals | .1261 | .9499 | .9373 | −228.2 |
| Final | .1258 | .9499 | .9376 | −229.9 |

![Log model diagnostics](figures/06_log_diagnostics.png)

The Q-Q plot tightens, the scale-location trend flattens and leverage points lose their pull — the transformation, not variable pruning, was what the diagnostics wanted. Coefficients become proportional: BMW **+44%** (e^0.364 − 1), rear engine location **+52%**, car width **+6.3% per inch**, hatchback **−20%**. For pricing work this is the more useful specification, and it keeps the same story as the level model.

## Limitations

- **n = 205, unevenly spread.** Jaguar, Buick and Porsche are represented by a handful of cars each, so the exact premium estimates for those brands are unstable even where significant.
- **Stepwise AIC is not a free lunch.** The selection was run once on the full sample; with 205 rows the chosen subset can be sample-specific. Repeated cross-validation of the selection step, not just of the model, is what would test that.
- **Omitted variables.** No age, mileage, condition, safety equipment or interior technology — the model prices hardware, not depreciation or provenance. Some of what the brand dummies pick up may be these unobserved quality differences.
- **Collinearity removed by deletion.** Dropping `curbweight`/`carlength`/`wheelbase` costs information; the remaining size terms absorb part of their effect, which inflates the size coefficients relative to a dimension-free model.
- **No causal claim.** These are conditional associations in a used-car sample, not willingness-to-pay estimates.

## Where I would take it next

1. **Composite indices instead of deletions** — a "vehicle size" score (width, length, weight) and a "performance" score (engine size, horsepower) via PCA, so collinearity is handled without throwing information away.
2. **Interactions the physics implies** — engine size × turbo, brand × body style, horsepower × weight. The additive specification is probably leaving fit on the table.
3. **Validate the selection, not just the fit** — repeated k-fold CV with the stepwise step inside each fold, reporting the spread of chosen subsets.
4. **Convert to a pricing artefact** — publish the log model with percentage premiums and prediction intervals, since that is what a pricing or residual-value team would actually consume.

## Repository structure

```
car-price-regression/
├── analysis/
│   ├── car_price_analysis.qmd   # full Quarto analysis (R)
│   └── packages.R               # required R packages
├── figures/                     # key charts exported for this README
├── data/
│   └── README.md                # dataset source, schema, access notes
└── README.md
```

## Running it

```r
# once
source("analysis/packages.R")

# render the analysis
quarto::quarto_render("analysis/car_price_analysis.qmd")
```

The dataset is not redistributed with this repo. Place it at `data/car_price.csv` (source and schema in [`data/README.md`](data/README.md)), then render. Runtime is seconds; the heavy dependencies are `car` (VIF) and `tidyverse`.

## Credits

Group coursework (4-person team) for SMM634 *Analytics for Business*, MSc Business Analytics, Bayes Business School (City, University of London). Lecturer: Rosalba Radice.

*Maintainer's note: add one line here stating your own contribution before publishing — e.g. "My contribution: cleaning, VIF treatment and the log-transformed specification."*
