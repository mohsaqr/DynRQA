# Measures of every surrogate of a surrogate test

A surrogate test compares an observed measure with its distribution over
surrogate sequences (Theiler et al. 1992; Schreiber & Schmitz 2000).
[`summary()`](https://rdrr.io/r/base/summary.html) of a
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
result condenses that distribution into a mean, a standard deviation and
a p-value. `surrogate_draws()` returns the distribution itself: the
value of each measure in each surrogate, with full precision, next to
the observed value.

## Usage

``` r
surrogate_draws(x, unit = NULL, measure = NULL, digits = 2L)
```

## Arguments

- x:

  A result of
  [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md).

- unit:

  Optional. Unit labels from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html), or row numbers.
  Default `NULL`, every unit.

- measure:

  Optional. Names of measures of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), such as
  `"DET"`. Default `NULL`, all thirteen.

- digits:

  The number of decimals shown when the table is printed. The values are
  stored unrounded. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per unit, measure and
surrogate, in the order of the units, of the measures and of the
surrogates, with the columns

- `unit`:

  character: the label of the unit.

- `measure`:

  character: the name of the measure.

- `draw`:

  integer: the number of the surrogate, from 1.

- `value`:

  numeric: the measure in that surrogate. It is `NA` when the measure is
  undefined in the surrogate; such a surrogate does not enter the null
  distribution of the measure.

- `observed`:

  numeric: the measure in the fit.

## Conditions

- `dynrqa_not_surrogate`:

  `x` is not a result of
  [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md).

- `dynrqa_unknown_unit`:

  A unit does not exist.

- `dynrqa_unknown_measure`:

  A measure is not one of the measures of the result.

## References

Schreiber, T., & Schmitz, A. (2000). Surrogate time series. *Physica D:
Nonlinear Phenomena, 142*(3-4), 346-382.
[doi:10.1016/S0167-2789(00)00043-9](https://doi.org/10.1016/S0167-2789%2800%2900043-9)

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.
[doi:10.1016/0167-2789(92)90102-S](https://doi.org/10.1016/0167-2789%2892%2990102-S)

## See also

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
for the test.

## Examples

``` r
students <- subset(group_regulation_long, Group <= 2)
fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
null <- surrogate(fit, method = "markov", iter = 19, seed = 1)
surrogate_draws(null, measure = "DET")
#>  unit measure draw value observed
#>     1     DET    1 57.14    57.14
#>     1     DET    2 57.14    57.14
#>     1     DET    3 57.14    57.14
#>     1     DET    4 57.14    57.14
#>     1     DET    5 57.14    57.14
#>     1     DET    6 57.14    57.14
#>     1     DET    7 57.14    57.14
#>     1     DET    8 57.14    57.14
#>     1     DET    9 57.14    57.14
#>     1     DET   10 57.14    57.14
#> # ... 370 more rows: print(x, n = Inf) shows them all.
surrogate_draws(null, unit = "3", measure = c("DET", "LAM"), digits = 3)
#>  unit measure draw  value observed
#>     3     DET    1 52.239   49.254
#>     3     DET    2 52.239   49.254
#>     3     DET    3 52.239   49.254
#>     3     DET    4 53.731   49.254
#>     3     DET    5 50.746   49.254
#>     3     DET    6 55.224   49.254
#>     3     DET    7 53.731   49.254
#>     3     DET    8 55.224   49.254
#>     3     DET    9 56.716   49.254
#>     3     DET   10 56.716   49.254
#> # ... 28 more rows: print(x, n = Inf) shows them all.
```
