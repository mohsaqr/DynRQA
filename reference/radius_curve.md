# Recurrence rate at every radius

The recurrence rate of a continuous recurrence plot grows with the
radius, in steps at the pairwise distances of the points (Marwan 2011;
Kraemer et al. 2018).
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) picks
the smallest radius at which the rate reaches a target. `radius_curve()`
returns the whole curve: the recurrence rate at each step, for every
sequence, so that the chosen radius can be seen in the context of its
neighbours.

The recurrent cells are counted as in the fit: a cell inside a Theiler
window or with a missing value never recurs, and a distance is within a
radius up to the relative rounding margin of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md). The
denominator is every cell of the plot, as for `RR`. The recurrence rate
at the radius of
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) is
therefore the `RR` of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) with that
radius.

## Usage

``` r
radius_curve(x, unit = NULL, digits = 2L)
```

## Arguments

- x:

  A result of
  [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md).

- unit:

  Optional. Unit labels from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html), or row numbers.
  Default `NULL`, every unit.

- digits:

  The number of decimals shown when the table is printed. The values are
  stored unrounded. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per unit and distinct
recurrence plot, in the order of the units and of increasing radius.
Each row is at the smallest distance that gives the plot: distances
within the rounding margin of each other give the same plot and share
one row. The columns are

- `unit`:

  character: the label of the sequence.

- `radius`:

  numeric: the radius, a distance between two points after normalizing
  and rescaling.

- `recurrent`:

  integer: the number of cells within the radius.

- `cells`:

  numeric: the number of cells of the plot, Theiler window included, the
  denominator of the recurrence rate. A double, since it can exceed the
  integer range.

- `rr`:

  numeric: the recurrence rate, `100 * recurrent / cells`, in percent.

## Conditions

- `dynrqa_not_radius`:

  `x` is not a result of
  [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md).

- `dynrqa_unknown_unit`:

  A unit does not exist.

## References

Kraemer, K. H., Donner, R. V., Heitzig, J., & Marwan, N. (2018).
Recurrence threshold selection for obtaining robust recurrence
characteristics in different embedding dimensions. *Chaos, 28*(8),
085720. [doi:10.1063/1.5024914](https://doi.org/10.1063/1.5024914)

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.
[doi:10.1142/S0218127411029008](https://doi.org/10.1142/S0218127411029008)

## See also

[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) for
the chosen radius.

## Examples

``` r
r <- radius(c(0, 1, 3), target = 50)
radius_curve(r)
#>  unit radius recurrent cells     rr
#>     1      0         3  9.00  33.33
#>     1   1.00         5  9.00  55.56
#>     1   2.00         7  9.00  77.78
#>     1   3.00         9  9.00 100.00

r <- radius(sunspot.year,
  target = 5, embed = 2, delay = 3,
  normalize = "zscore"
)
radius_curve(r, digits = 3)
#>  unit radius recurrent     cells    rr
#>     1      0       286 81796.000 0.350
#>     1  0.003       288 81796.000 0.352
#>     1  0.004       290 81796.000 0.355
#>     1  0.006       294 81796.000 0.359
#>     1  0.008       296 81796.000 0.362
#>     1  0.013       300 81796.000 0.367
#>     1  0.015       302 81796.000 0.369
#>     1  0.018       304 81796.000 0.372
#>     1  0.020       310 81796.000 0.379
#>     1  0.023       312 81796.000 0.381
#> # ... 36557 more rows: print(x, n = Inf) shows them all.
```
