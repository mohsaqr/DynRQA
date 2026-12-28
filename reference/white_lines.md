# White vertical lines: times between recurrences

The white vertical lines of a recurrence plot describe how long a system
stays away from a state before returning to it. A white vertical line is
a run of non-recurrent points in one column, and its length is a
recurrence time of the plot (Marwan et al. 2007; Ngamga et al. 2012).
The distribution of these lengths characterizes the regularity of the
returns.

`white_lines()` summarizes the white vertical lines of each recurrence
plot of a result. The result provides their number, their mean and
longest length, together with the Shannon entropy of their lengths,
computed with the natural logarithm.

For the recurrence times of each state of a categorical sequence, use
[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md).

## Usage

``` r
# S3 method for class 'dynrqa_white'
plot(x, unit = NULL, digits = 2L, ...)

white_lines(x, border = c("drop", "keep"), min_white = 1L, digits = 2L)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `white_lines()` returned.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the unit to draw. `NULL` (default) draws the first unit of
  the table.

- digits:

  Number of decimals in the returned table. Default 2.

- ...:

  Not used.

- border:

  `"drop"` (default) omits the white lines that touch the edge of the
  plot, and `"keep"` counts them.

- min_white:

  Shortest white line that is counted; a positive integer. Default 1.

## Value

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
number of white vertical lines of each length in one unit, on a
logarithmic scale, with the mean length as a dashed line, and returns
`NULL` invisibly.

A data frame of class `dynrqa_table`, one row per unit, with the unit
columns of the result and

- `NWLINE`:

  integer: the number of white lines.

- `W`:

  numeric: their mean length.

- `maxW`:

  integer: the longest.

- `WENTR`:

  numeric: the Shannon entropy of their lengths.

`W`, `maxW` and `WENTR` are `NA` for a unit without a white line.

## Details

A white line that touches the top or bottom edge of the plot is cut off
by the end of the series, so that its true length is unknown.
Implementations treat such lines differently, and `border` selects the
treatment. The value `"drop"` omits them, as crqa does. The value
`"keep"` counts them at their visible length, as PyRQA and pyunicorn do.
A Theiler window set in the analysis makes the excluded points white, as
it does for the vertical lines of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
statistics. *Physical Review E, 85*, Article 026217.
[doi:10.1103/PhysRevE.85.026217](https://doi.org/10.1103/PhysRevE.85.026217)

## See also

[`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)
for the gaps of the plot at several scales.
[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
for the recurrence times of each state.
[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
for the recurrent lines.

## Examples

``` r
sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
white_lines(sun)
#>  unit NWLINE     W maxW WENTR
#>     1   3486 18.06  200  3.58
```
