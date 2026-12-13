# Data

## Source

The **Car Price** dataset (205 cars × 26 attributes) — widely distributed as *Car Features and MSRP* / `CarPrice_Assignment.csv` on Kaggle.

**Kept locally, not published.** The raw file sits at `data/car_price.csv` in the working copy but is listed in `.gitignore`, so it is never committed or pushed. A fresh clone will not have it — supply it yourself with the commands below:

```bash
# Kaggle CLI, if you have it configured
kaggle datasets download -d hellbuoy/car-price-prediction
unzip car-price-prediction.zip
mv CarPrice_Assignment.csv data/car_price.csv
```

Origin, for attribution: Kaggle `hellbuoy/car-price-prediction` (and the many mirrors of the same table). The original collector of the data is not clearly documented, which is itself worth knowing before reusing it commercially. All results, tables and figures in the README come from this exact file (205 rows, 26 columns, no missing values).

## Schema

`data/car_price.csv` — comma-separated, 205 rows, no missing values, one row per car:

| Column | Type | Notes |
|---|---|---|
| `car_ID` | int | row id, dropped in cleaning |
| `CarName` | text | free-text `"brand model"` — the source of the `Brand` feature |
| `symboling` | int (-3…3) | insurance risk rating; treated as a factor |
| `fueltype` | text | `gas` / `diesel` |
| `aspiration` | text | `std` / `turbo` |
| `doornumber` | text | `two` / `four` → recoded to integer |
| `carbody` | text | convertible, hardtop, hatchback, sedan, wagon |
| `drivewheel` | text | `fwd` / `rwd` / `4wd` |
| `enginelocation` | text | `front` / `rear` |
| `wheelbase`, `carlength`, `carwidth`, `carheight` | float | inches |
| `curbweight` | int | pounds |
| `enginetype` | text | ohc, ohcf, ohcv, dohc, l, rotor |
| `cylindernumber` | text | `two`…`twelve` → recoded to integer |
| `enginesize` | int | cubic inches |
| `fuelsystem` | text | mpfi, 2bbl, 1bbl, 4bbl, idi, spdi, spfi |
| `boreratio`, `stroke`, `compressionratio` | float | engine geometry |
| `horsepower` | int | |
| `peakrpm` | int | |
| `citympg`, `highwaympg` | int | |
| **`price`** | float | **outcome**, USD |

## Known data quirks (handled in the analysis)

- **Brand spellings are dirty**: `maxda`, `porcshce`, `toyouta`, `vokswagen`, `vw`, `alfa-romero` all appear. **27 raw spellings collapse to 22 canonical brands** (21 dummies + baseline).
- **Numbers stored as words**: `cylindernumber` and `doornumber`.
- **Strong right skew** in `price` ($5k–$45k, few high-end cars) — this is why a `log(price)` specification is included.
- **Thin high-end coverage**: Porsche, Jaguar and Buick have very few rows, which is why their coefficient estimates are unstable even where significant.
- The report's brand-by-engine-location chart was drawn **before** the spelling fixes, so it still shows `toyouta` / `vokswagen` / `maxda` separately. That chart is deliberately **not** included in this repo's `figures/`; `figures/04_brand_effects.png` is the cleaned version.

## If you want to reproduce on other data

The pipeline is generic: a continuous price outcome, a handful of categorical spec fields, and one free-text name column to parse. Any vehicle-spec or product-attribute dataset with a price column will run it with minor column renaming.
