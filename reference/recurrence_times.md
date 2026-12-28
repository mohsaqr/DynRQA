# Recurrence times of each state

The recurrence time of a state, also called its return time, is the time
between two successive occurrences of the state. In the recurrence plot
these times correspond to the white vertical gaps between recurrent
points (Ngamga et al. 2012). For a stationary Markov chain, the mean
recurrence time of a state equals one over its stationary probability
(Kac 1947), and the spread of the recurrence times indicates how
regularly a state returns.

`recurrence_times()` summarizes the recurrence times of every state for
every unit of a categorical result of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) or
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). The result
provides the number of returns of each state, together with the mean,
median, standard deviation and range of its recurrence times.

## Usage

``` r
# S3 method for class 'dynrqa_times'
plot(x, unit = NULL, digits = 2L, ...)

recurrence_times(x, digits = 2L)
```

## Arguments

- x:

  A categorical result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) or
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `recurrence_times()` returned.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the unit to draw. `NULL` (default) draws the first unit of
  the table.

- digits:

  Number of decimals in the returned table. Default 2.

- ...:

  Not used.

## Value

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws, for each
state of one unit, the range from the shortest to the longest recurrence
time with the median marked, and returns `NULL` invisibly.

A data frame of class `dynrqa_table`, one row per unit and state, with
the unit columns of the result and

- `state`:

  character: the state.

- `occurrences`:

  integer: the number of positions at which the state occurs.

- `returns`:

  integer: the number of recurrence times, one fewer than the
  occurrences.

- `mean`, `median`, `sd`:

  numeric: the mean, the median and the standard deviation of the
  recurrence times. They are `NA` without a return, and the standard
  deviation also with a single return.

- `min`, `max`:

  integer: the shortest and the longest recurrence time. They are `NA`
  without a return.

## Details

Times are counted in positions of the series after embedding. A missing
position counts as time and is not an occurrence.

## Conditions

- `dynrqa_bad_input`:

  `x` is a result for continuous data, a cross-recurrence result (a
  state recurs within one sequence), or a
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md)
  result, which has no single state per position.

## References

Kac, M. (1947). On the notion of recurrence in discrete stochastic
processes. *Bulletin of the American Mathematical Society, 53*(10),
1002-1010.
[doi:10.1090/S0002-9904-1947-08927-8](https://doi.org/10.1090/S0002-9904-1947-08927-8)

Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
statistics. *Physical Review E, 85*, Article 026217.
[doi:10.1103/PhysRevE.85.026217](https://doi.org/10.1103/PhysRevE.85.026217)

## See also

[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
for the white vertical lines of the whole plot.
[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
for the recurrent points of each state.

## Examples

``` r
students <- subset(group_regulation_long, Group <= 2)
fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
recurrence_times(fit)
#>  unit actor     state occurrences returns mean median   sd min max
#>     1     1  cohesion           1       0   NA     NA   NA  NA  NA
#>     1     1 consensus           3       2 3.00   3.00 1.41   2   4
#>     1     1   discuss           1       0   NA     NA   NA  NA  NA
#>     1     1 synthesis           1       0   NA     NA   NA  NA  NA
#>     1     1     adapt           1       0   NA     NA   NA  NA  NA
#>     1     1      plan           1       0   NA     NA   NA  NA  NA
#>     2     2      plan           1       0   NA     NA   NA  NA  NA
#>     2     2   emotion           2       1 5.00   5.00   NA   5   5
#>     2     2 consensus           1       0   NA     NA   NA  NA  NA
#>     2     2   discuss           1       0   NA     NA   NA  NA  NA
#> # ... 94 more rows: print(x, n = Inf) shows them all.
```
