# Daily step counts of one person

`step_data` contains the daily step count of one person on 861
consecutive days, from 2020-11-18 to 2023-03-28. The data form a single
continuous time series without missing days. `saqrsteps` is the same
dataset under its earlier name.

The dataset illustrates continuous recurrence quantification, in which a
radius, a normalization and an embedding are chosen by the analyst.

## Usage

``` r
step_data

saqrsteps
```

## Format

A data frame with 861 rows and 4 columns:

- `date`:

  Character calendar day, in the form `YYYY-MM-DD`.

- `Steps`:

  Numeric number of steps on that day, 120 to 25,096. Pass it as
  `value`.

- `Seq`:

  Integer day number, 1 to 861. Pass it as `order`.

- `ID`:

  Character identifier of the person, `"Saqr"` on every row.

An object of class `data.frame` with 861 rows and 4 columns.

## Source

Personal activity-tracker data of the package author, also distributed
with the tsnetworks package. `data-raw/saqrsteps.R` builds the dataset
from `saqrsteps.RDS` of that package, which is not part of this
repository.

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
analysis.
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) and
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) to
choose its settings.

## Examples

``` r
rqa(step_data,
  value = "Steps", order = "Seq",
  normalize = "zscore", target_rr = 5
)
#>  unit   n radius   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR
#>     1 861   0.07 5.01 13.01   1923  861 2.51 0.25  0.18 18.42 2.14    5  2.60   0  0.43
```
