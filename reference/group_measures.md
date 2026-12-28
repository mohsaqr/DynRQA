# RQA measures by group

A summary by group describes the typical recurrence structure of the
sequences in each group. The measures are computed for each sequence and
then averaged, so that each unit contributes once. The sequences are
kept separate, because joining them would create recurrences across the
points where they meet.

`group_measures()` summarizes the measures of a result by group. For
each group and measure, the result provides the number of units, their
mean and standard deviation, together with a bootstrap confidence
interval of the mean.

To test the difference between two groups, use
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md).

## Usage

``` r
group_measures(
  x,
  group = "group",
  measures = c("RR", "DET", "L", "ENTR", "LAM", "TT"),
  iter = 1000L,
  ci = 0.95,
  block = c("auto", "actor", "none"),
  seed = NULL,
  digits = 2L,
  interval = c("percentile", "bca")
)

# S3 method for class 'dynrqa_groups'
plot(x, measure = NULL, digits = 2L, ...)
```

## Arguments

- x:

  A `dynrqa` result of any of the four analyses, or a
  [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
  result. For [`plot()`](https://rdrr.io/r/graphics/plot.default.html):
  the table that `group_measures()` returned.

- group:

  Name of the unit column to summarize by. Default `"group"`. The
  columns `actor`, `session` and `team` can also be used when the units
  have them. It cannot be `unit` or a measure.

- measures:

  Names of the measures to summarize, from the thirteen of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md); at least
  one, each named once. Default `RR`, `DET`, `L`, `ENTR`, `LAM` and
  `TT`.

- iter:

  Number of bootstrap resamples; a positive integer. Default 1000.

- ci:

  Confidence level of the interval; between 0 and 1. Default 0.95.

- block:

  Resampling unit: `"auto"` (default), `"actor"`, `"none"` or the name
  of a unit column, such as `"team"`. See *Details*.

- seed:

  Optional. Seed for the resamples; a single number. The random number
  state of the caller is restored afterwards.

- digits:

  Number of decimals in the returned table. Default 2.

- interval:

  `"percentile"` (default) or `"bca"`, the bias-corrected and
  accelerated interval of Efron (1987), as in
  [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md).

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  measure to draw. `NULL` (default) draws the first measure of the
  table.

- ...:

  Not used.

## Value

A data frame of class `dynrqa_table`, one row per group and measure,
with the columns

- `group`:

  character: the group. Groups appear in the order of their first unit.

- `measure`:

  character: the measure.

- `n`:

  integer: the units in which the measure is defined.

- `n_blocks`:

  integer: the independent blocks among them.

- `mean`, `sd`:

  numeric: the mean and the standard deviation of the measure over those
  units. The standard deviation is `NA` for a single unit.

- `lower`, `upper`:

  numeric: the bounds of the interval of the mean. They are `NA` where
  no interval is given.

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the mean
of one measure in each group with its interval and returns `NULL`
invisibly.

## Details

Units in which a measure is undefined do not enter the row of that
measure, and `n` reports the units used. The interval resamples
independent blocks. With `block = "auto"`, a block is a whole actor when
an actor contributes several units, and a single unit otherwise. With
`"actor"`, a block is always an actor, which requires units with an
`actor` column. With `"none"`, every unit is its own block. `block` can
also name a unit column, such as `"team"`, whose values are then the
blocks. The percentile interval follows the `boot.ci()` function of the
boot package (Davison & Hinkley 1997).

With fewer than three blocks, a percentile interval has at most three
distinct values. The interval is then `NA`, and the row is descriptive.
The interval is also `NA` for the pairs of a cross-recurrence result
under `block = "auto"`, because pairs that share an actor are not
independent.

## Sequences of unequal length

Recurrence measures depend on the size of the plot, so that sequences of
unequal length are not directly comparable (Thaikkandi & Sharika 2023).
A [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
result allows a comparison on windows of equal size. Each unit is then
first summarized by the mean of its windows, over the windows in which
the measure is defined, and the units are averaged as described above.
This approach rests on one preprint and has no reference implementation,
so that its rows are best read as descriptive.

## Conditions

- `dynrqa_missing_column`:

  The units have no column of the name given in `group` or `block`, or
  the result lacks one of the measures.

- `dynrqa_bad_input`:

  Any other invalid argument, including an empty or repeated `measures`.

- `dynrqa_no_interval`:

  This warning reports how many of the bias-corrected intervals could
  not be computed. This happens when the values do not vary or every
  bootstrap mean lies on one side of the estimate.

## References

Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
application*. Cambridge University Press.
[doi:10.1017/CBO9780511802843](https://doi.org/10.1017/CBO9780511802843)

Efron, B. (1987). Better bootstrap confidence intervals. *Journal of the
American Statistical Association, 82*(397), 171-185.
[doi:10.1080/01621459.1987.10478410](https://doi.org/10.1080/01621459.1987.10478410)

Thaikkandi, S., & Sharika, K. M. (2023). Analyzing time series of
unequal durations using multidimensional recurrence quantification
analysis (MdRQA): Validation and implementation using Python. *arXiv*,
2307.11675.
[doi:10.48550/arXiv.2307.11675](https://doi.org/10.48550/arXiv.2307.11675)

## See also

[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) to
test differences between the groups.
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
for equal-sized windows.
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
`group` argument.

## Examples

``` r
# Teams 1 to 100 are high achievers and 101 to 200 low: ten of each.
students <- subset(group_regulation_long, Group <= 10 | Group > 190)
fit <- rqa(students,
  actor = "Actor", action = "Action", time = "Time",
  group = "Achiever"
)
group_measures(fit, iter = 500, seed = 1)
#>  group measure   n n_blocks  mean    sd lower upper
#>   High      RR 100      100 29.63 17.35 26.17 33.28
#>   High     DET 100      100 61.76 18.85 58.21 65.58
#>   High       L 100      100  4.21  1.81  3.85  4.59
#>   High    ENTR 100      100  0.46  0.38  0.38  0.53
#>   High     LAM 100      100 28.80 28.46 22.96 34.75
#>   High      TT  69       69  2.32  0.65  2.18  2.48
#>    Low      RR 100      100 28.13 14.07 25.27 31.07
#>    Low     DET 100      100 63.80 16.34 60.83 67.09
#>    Low       L 100      100  4.64  2.30  4.25  5.08
#>    Low    ENTR 100      100  0.48  0.39  0.40  0.57
#>    Low     LAM 100      100 33.98 26.98 28.73 39.67
#>    Low      TT  75       75  2.40  0.73  2.25  2.57
```
