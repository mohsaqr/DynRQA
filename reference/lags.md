# Lag-by-lag recurrence of a diagonal profile

A diagonal recurrence profile gives, for each lag, the percentage of
recurrent points on the corresponding diagonal of the cross-recurrence
plot (Wallot & Leonardi 2018). The shape of the profile indicates
whether the coupling between two sequences is concentrated at one lag or
spread over several.

`lags()` returns the full profile behind a
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
result, with one row per pair and lag.

`lag_recurrence()` is the same function under its full name.

## Usage

``` r
lags(x, unit = NULL, digits = 2L)

lag_recurrence(x, unit = NULL, digits = 2L)
```

## Arguments

- x:

  A `dynrqa_profile` result.

- unit:

  Optional. Pair labels from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html), or row numbers.
  Default `NULL`, every pair.

- digits:

  Number of decimals in the returned table. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per pair and lag, with the
columns

- `unit`:

  character: the label of the pair. The columns `team` and `group`
  follow when given, then `x` and `y`, the labels of the two sequences.

- `lag`:

  integer: the lag. Positive lags are `y` later than `x`.

- `recurrence`:

  numeric: the percentage of the points on that diagonal that are
  recurrent. It is `NA` for a lag that exceeds the length of the pair.

- `chance`:

  numeric: the recurrence rate of the whole plot, in percent. It is the
  same at every lag of a pair.

- `excess`:

  numeric: recurrence minus chance, in percentage points.

## Conditions

- `dynrqa_unknown_unit`:

  A pair does not exist.

## References

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.
[doi:10.3389/fpsyg.2018.02232](https://doi.org/10.3389/fpsyg.2018.02232)

## See also

[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
for the peak of each profile and its test.

## Examples

``` r
prof <- diagonal_profile(c("a", "b", "c", "a", "b", "c", "a", "b"),
  y = c("c", "a", "b", "c", "a", "b", "c", "a"),
  max_lag = 2, iter = 0
)
lags(prof)
#>   unit x y lag recurrence chance excess
#>  x ~ y x y  -2     100.00  32.81  67.19
#>  x ~ y x y  -1          0  32.81 -32.81
#>  x ~ y x y   0          0  32.81 -32.81
#>  x ~ y x y   1     100.00  32.81  67.19
#>  x ~ y x y   2          0  32.81 -32.81
```
