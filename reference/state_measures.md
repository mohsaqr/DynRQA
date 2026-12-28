# Recurrence by state

Recurrence by state describes the contribution of each state to the
recurrence of a categorical sequence. Every recurrent point belongs to
the state that recurs there, so that the recurrent points, and the
diagonal and vertical lines they form, can be attributed to states. The
measures attributed in this way are determinism, laminarity and trapping
time (Marwan et al. 2007).

`state_measures()` reports, for every unit of a categorical result and
every state, the number of recurrent points of the state and the share
of them that lie on diagonal and on vertical lines. The result indicates
which states account for the repeated stretches and which account for
the periods of staying in a state.

`state_recurrence()` is the same function under its full name.

## Usage

``` r
# S3 method for class 'dynrqa_states'
plot(x, unit = NULL, measure = "share", digits = 2L, ...)

state_measures(x, digits = 2L)

state_recurrence(x, digits = 2L)
```

## Arguments

- x:

  A categorical result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) or
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `state_measures()` returned.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the unit to draw. `NULL` (default) draws the first unit of
  the table.

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  column to draw, one of `"share"` (default), `"points"`,
  `"occurrences"`, `"DET"`, `"LAM"` and `"TT"`.

- digits:

  Number of decimals in the returned table. Default 2.

- ...:

  Not used.

## Value

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws one bar
per state of one unit, in the colour the state has in the recurrence
plot of the same fit, and returns `NULL` invisibly.

A data frame of class `dynrqa_table`, one row per unit and state, with
the unit columns of the result and

- `state`:

  character: the state.

- `occurrences`:

  integer: the number of positions at which the state occurs. For
  cross-recurrence results these are positions of the first sequence.

- `points`:

  integer: its recurrent points.

- `share`:

  numeric: `points` as a percentage of the recurrent points of the unit.
  It is `NA` when the unit has no recurrent point.

- `DET`, `LAM`:

  numeric: the percentage of the recurrent points of the state on
  diagonal and on vertical lines. They are `NA` for a state without a
  recurrent point.

- `TT`:

  numeric: the mean length of its vertical lines. It is `NA` without
  such a line.

## Details

For embedded data, a recurrent point belongs to the run of states that
starts there. The values of the states add up to those of the plot. The
`points` of all states sum to the recurrent points of the plot, and
their `DET` weighted by `points` equals the `DET` of the unit. The
minimum line lengths and the Theiler window are those of the fit.

## Conditions

- `dynrqa_bad_input`:

  `x` is a result for continuous data, is a
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md)
  result, which has no single state per position, or is not an RQA
  result.

## References

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

## See also

[`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
for how each state is reached.
[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
for the times between its occurrences.

## Examples

``` r
students <- subset(group_regulation_long, Group <= 2)
fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
state_measures(fit)
#>  unit actor     state occurrences points share    DET LAM TT
#>     1     1  cohesion           1      1  7.14 100.00   0 NA
#>     1     1 consensus           3      9 64.29  33.33   0 NA
#>     1     1   discuss           1      1  7.14 100.00   0 NA
#>     1     1 synthesis           1      1  7.14 100.00   0 NA
#>     1     1     adapt           1      1  7.14 100.00   0 NA
#>     1     1      plan           1      1  7.14 100.00   0 NA
#>     2     2      plan           1      1 11.11 100.00   0 NA
#>     2     2   emotion           2      4 44.44  50.00   0 NA
#>     2     2 consensus           1      1 11.11 100.00   0 NA
#>     2     2   discuss           1      1 11.11 100.00   0 NA
#> # ... 94 more rows: print(x, n = Inf) shows them all.
```
