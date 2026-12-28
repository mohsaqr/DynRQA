# Autocorrelation by lag

The autocorrelation of a series at a lag is the correlation between its
values and the values that many steps later. It describes linear
dependence, and its first zero or its decay to 1/e is a simple choice
for the embedding delay (Kantz & Schreiber 2004).

`autocorrelation()` returns the curves behind an
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) result
computed with the autocorrelation rule, with one row per sequence and
lag.

## Usage

``` r
autocorrelation(x, unit = NULL, digits = 2L)
```

## Arguments

- x:

  A `dynrqa_delay` result computed with `method = "acf"`.

- unit:

  Optional. Unit labels or row numbers. Default `NULL`, every sequence.

- digits:

  Number of decimals in the returned table. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per sequence and lag, with
the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow where they apply.

- `lag`:

  integer: the lag, from 0 to `lag_max`.

- `acf`:

  numeric: the autocorrelation, as
  [`stats::acf()`](https://rdrr.io/r/stats/acf.html) estimates it. It is
  `NA` at a lag beyond the series.

## Conditions

- `dynrqa_bad_input`:

  `x` was computed with `method = "ami"`.

- `dynrqa_unknown_unit`:

  A unit does not exist.

## References

Kantz, H., & Schreiber, T. (2004). *Nonlinear time series analysis* (2nd
ed.). Cambridge University Press.
[doi:10.1017/CBO9780511755798](https://doi.org/10.1017/CBO9780511755798)

## See also

[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) for the
delay chosen from the curve.
[`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)
for the nonlinear counterpart.

## Examples

``` r
lag <- delay(sunspot.year, method = "acf", lag_max = 10)
autocorrelation(lag)
#>  unit lag   acf
#>     1   0  1.00
#>     1   1  0.81
#>     1   2  0.45
#>     1   3  0.04
#>     1   4 -0.26
#>     1   5 -0.41
#>     1   6 -0.36
#>     1   7 -0.16
#>     1   8  0.14
#>     1   9  0.44
#>     1  10  0.61
```
