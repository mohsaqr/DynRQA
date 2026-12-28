# Recurrence trend: paling of the plot away from the main diagonal

The trend of a recurrence plot describes how recurrence changes with the
time distance between two points. It is the slope of the recurrence on a
diagonal against the distance of that diagonal from the main diagonal. A
value near zero indicates that states recur as often at long time
distances as at short ones. A negative value indicates that recurrence
fades with the time distance, as it does for a drifting, non-stationary
series (Webber & Zbilut 1994; Marwan et al. 2007).

`recurrence_trend()` computes the trend of each unit of a result. For
cross-recurrence plots the result provides one trend on each side of the
main diagonal.

## Usage

``` r
# S3 method for class 'dynrqa_trend'
plot(x, unit = NULL, digits = 2L, ...)

recurrence_trend(x, border = NULL, digits = 2L)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `recurrence_trend()` returned.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the unit to draw. `NULL` (default) draws the first unit of
  the table.

- digits:

  Number of decimals in the returned table. Default 2.

- ...:

  Not used.

- border:

  Optional. Number of outermost diagonals omitted; an integer of 0 or
  more. By default a tenth of the positions on the side along which the
  lag runs, rounded, as in crqa.

## Value

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
recurrence rate of each diagonal of one unit against its distance from
the main diagonal, with the fitted line whose slope is `TREND`, and
returns `NULL` invisibly. The diagonals left out by `border` are drawn
as open circles.

A data frame of class `dynrqa_table`, one row per unit, with the unit
columns of the result and

- `diagonals`:

  integer: the number of diagonals in the regression.

- `TREND`:

  numeric: the trend. It is `NA` when fewer than two diagonals are left.

- `diagonals_negative`, `TREND_negative`:

  the same for the negative lags. Present only for cross-recurrence
  results.

## Details

`TREND` is the least-squares slope of the recurrence of a diagonal on
its distance from the main diagonal, multiplied by 1000. Let \\(RR_k\\)
be the percentage of recurrent points on diagonal \\(k\\), which pairs
position \\(j\\) of `x` with position \\(j + k\\) of `y`. In the plot of
one series of length \\(n\\), this diagonal has \\(n - k\\) points. With
\\(K\\) the last diagonal used, \$\$TREND = 1000 \frac{\sum\_{k} (k -
\bar{k}) (RR_k - \overline{RR})} {\sum\_{k} (k - \bar{k})^2}, \quad k =
1, \ldots, K.\$\$ The unit is percent recurrence per 1000 steps of time
distance.

The outermost diagonals hold few points, so that their recurrence is
noisy, and they are omitted. `border` is the number omitted, so that
\\(K\\) is \\(n - 1\\) minus `border`. A Theiler window set in the
analysis removes the diagonals within it, and the regression then starts
at the diagonal whose number equals the Theiler window. `TREND` is `NA`
when fewer than two diagonals remain.

A cross-recurrence plot is not symmetric and therefore has one trend on
each side of the main diagonal (Marwan et al. 2007). `TREND` refers to
the positive lags, at which `y` is later than `x`, as in
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md).
`TREND_negative` refers to the negative lags, at which `x` is later than
`y`. For the plot of one series against itself the two are equal, and
`TREND` alone is returned.

## Agreement with other software

`TREND` equals the trend returned by the `wincrqa()` function of crqa.
It is 100000 times the trend of the
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) function of
nonlinearTseries, which regresses fractions and applies no factor of
1000. A second definition is in use. sRQA and RecurrenceAnalysis.jl
centre the lags half a step away from their mean, which gives a
different value from the same diagonals. This definition is not
implemented.

## References

Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
[doi:10.32614/RJ-2021-062](https://doi.org/10.32614/RJ-2021-062)

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.
[doi:10.1152/jappl.1994.76.2.965](https://doi.org/10.1152/jappl.1994.76.2.965)

## See also

[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
for the recurrence of each diagonal near the main one.
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
for change along the sequence.

## Examples

``` r
sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
recurrence_trend(sun)
#>  unit diagonals TREND
#>     1       259 -2.56
recurrence_trend(sun, border = 50)
#>  unit diagonals TREND
#>     1       238 -2.39
```
