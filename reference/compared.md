# Compare RQA measures between groups

A group comparison examines whether the recurrence measures of the
sequences in one group differ from those in another. Each measure is
summarized by its group means, and the difference between two means is
described by its size, its uncertainty and a test against random
assignment of the sequences to the groups.

`compared()` compares each measure between every pair of groups of a
result fitted with `group`. For each measure and pair of groups, the
result provides the group means and their difference with a bootstrap
confidence interval, together with Hedges' g (Hedges 1981) and a
permutation test of the difference.

The comparison treats the units as the observations. When an actor
contributes several units, whole actors are resampled and relabelled, so
that the intervals and the test respect the nesting. For the mean of
each group with its interval, use
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md).

`compare_rqa()` is the same function under its full name.

## Usage

``` r
compared(
  x,
  group = "group",
  measures = c("RR", "DET", "L", "ENTR", "LAM", "TT"),
  iter = 1000L,
  ci = 0.95,
  block = c("auto", "actor", "none"),
  seed = NULL,
  interval = c("percentile", "bca")
)

compare_rqa(
  x,
  group = "group",
  measures = c("RR", "DET", "L", "ENTR", "LAM", "TT"),
  iter = 1000L,
  ci = 0.95,
  block = c("auto", "actor", "none"),
  seed = NULL,
  interval = c("percentile", "bca")
)

# S3 method for class 'dynrqa_comparison'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_comparison'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_comparison'
plot(x, digits = 2L, ...)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) that
  was fitted with `group`. For the methods: a `dynrqa_comparison`
  result.

- group:

  Name of the unit column that defines the groups. Default `"group"`. It
  cannot be `unit` or a measure.

- measures:

  Names of the measures to compare, from the thirteen of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md); at least
  one, each named once. Default `RR`, `DET`, `L`, `ENTR`, `LAM` and
  `TT`.

- iter:

  Number of bootstrap resamples and maximum number of relabellings; a
  positive integer. Default 1000.

- ci:

  Confidence level of the intervals; between 0 and 1. Default 0.95.

- block:

  Resampling unit: `"auto"` (default), `"actor"`, `"none"` or the name
  of a unit column, such as `"team"`. See *Confidence intervals*.

- seed:

  Optional. Seed for the resamples and relabellings; a single number.
  The random number state of the caller is restored afterwards.

- interval:

  `"percentile"` (default) or `"bca"`, the bias-corrected and
  accelerated interval.

- digits:

  Number of decimals shown. Default 2. p-values are shown unrounded.

- ...:

  Not used.

- object:

  A `dynrqa_comparison` result.

## Value

An object of class `dynrqa_comparison`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per measure and pair of groups, with
the columns

- `measure`:

  character: the measure.

- `group_a`, `group_b`:

  character: the two groups, in alphabetical order.

- `n_a`, `n_b`:

  integer: the units of each group in which the measure is defined.

- `n_blocks_a`, `n_blocks_b`:

  integer: the independent blocks among those units. `NA` when pairs
  share participants and no block column is named.

- `mean_a`, `mean_b`:

  numeric: the group means.

- `difference`:

  numeric: the mean of group a minus the mean of group b.

- `ci_lower`, `ci_upper`:

  numeric: the bootstrap interval of the difference.

- `g`:

  numeric: Hedges' g, the difference over the pooled standard deviation
  with the small-sample correction. It is `NA` when the pooled standard
  deviation is 0.

- `g_lower`, `g_upper`:

  numeric: the bootstrap interval of g.

- `effect_size`:

  numeric: the difference divided by the standard deviation of the
  relabelled differences. This is the effect size of the permutation
  tests in the Nestimate and tna packages.

- `permutations`:

  integer: the number of relabellings used.

- `p`:

  numeric: the permutation p-value.

- `p_adjusted`:

  numeric: `p` adjusted over all rows.

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws Hedges' g
with its interval for every row. The marker is filled where the adjusted
p-value is below .05. It returns `NULL` invisibly.

## Details

Units in which a measure is undefined do not enter the comparison of
that measure. An example is `TT` for a unit without vertical lines. The
columns `n_a` and `n_b` report the units used. When a group has fewer
than two such units, the comparison reports the means without an
interval or a test.

A difference between groups describes the units analysed. Recurrence
measures depend on the length of a sequence, so that groups whose
sequences differ in length can differ in a measure for that reason.

## Confidence intervals

The intervals come from a bootstrap stratified by group, in which blocks
are drawn with replacement within each group. With `block = "auto"`, a
block is an actor with all of its units when an actor has several units,
and a single unit otherwise. With `"actor"`, a block is always an actor,
which requires units with an `actor` column. With `"none"`, a block is
always a single unit. `block` can also name a unit column, such as
`"team"`, whose values are then the blocks. The group is required to be
constant within a block. The columns `n_blocks_a` and `n_blocks_b`
report the independent blocks, and the interval and the test need at
least two blocks in each group: two units of one block count once. The
percentile interval follows the `boot.ci()` function of the boot package
(Davison & Hinkley 1997).

The alternative is the bias-corrected and accelerated interval of Efron
(1987), which adjusts the percentile interval for bias and skewness of
the bootstrap distribution. It is computed as in `boot.ci()`, with
jackknife influence values over the resampled blocks. It is `NA` when it
cannot be computed. This occurs when every bootstrap replicate lies on
one side of the estimate, when the data do not vary, or when leaving one
block out leaves a group too small for the statistic. Hedges' g requires
two units per group.

## Pairs that share a participant

The pairs of a
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) result
are not independent when they share a participant, as the pairs within a
team do. Under `block = "auto"` or `"none"` the independent unit is then
unknown, so that the comparison gives the means, the difference and
Hedges' g, but no interval and no test: `ci_lower`, `ci_upper`,
`g_lower`, `g_upper`, `effect_size`, `p`, `p_adjusted`, `n_blocks_a` and
`n_blocks_b` are `NA`, with a warning of class `dynrqa_dependent_units`.
Naming a unit column in `block`, such as `block = "team"`, tests at the
level of its blocks. The column is taken as the caller's statement of
the independent unit: its blocks should hold every pair of a
participant.

## Permutation test

The test relabels the blocks. Its p-value is two-sided and equals
\\((b + 1) / (m + 1)\\) for \\(b\\) of \\(m\\) relabellings whose
absolute difference is at least the observed one. When the two groups
admit at most `iter` distinct relabellings, each is used once and the
test is exact. The exact p-value equals that of the exact
`oneway_test()` of the coin package. p-values are adjusted over all rows
of the table by the method of Benjamini and Hochberg (1995).

## Conditions

- `dynrqa_missing_column`:

  The units have no column of the name given in `group` or `block`, or
  the result lacks one of the measures. The first is the case for a
  result fitted without groups.

- `dynrqa_no_pairs`:

  That column has fewer than two groups.

- `dynrqa_bad_grouping`:

  The group changes within a block.

- `dynrqa_bad_input`:

  Any other invalid argument, including an empty or repeated `measures`.

- `dynrqa_dependent_units`:

  This warning reports that pairs share participants and that no
  interval or test is given.

- `dynrqa_no_interval`:

  This warning reports how many of the bias-corrected intervals could
  not be computed.

## References

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B, 57*(1), 289-300.
[doi:10.1111/j.2517-6161.1995.tb02031.x](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x)

Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
application*. Cambridge University Press.
[doi:10.1017/CBO9780511802843](https://doi.org/10.1017/CBO9780511802843)

Efron, B. (1987). Better bootstrap confidence intervals. *Journal of the
American Statistical Association, 82*(397), 171-185.
[doi:10.1080/01621459.1987.10478410](https://doi.org/10.1080/01621459.1987.10478410)

Hedges, L. V. (1981). Distribution theory for Glass's estimator of
effect size and related estimators. *Journal of Educational Statistics,
6*(2), 107-128.
[doi:10.3102/10769986006002107](https://doi.org/10.3102/10769986006002107)

## See also

[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
for the mean of each group with its interval.
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
for tests within one unit.

## Examples

``` r
# Teams 1 to 100 are high achievers and 101 to 200 low: ten of each.
students <- subset(group_regulation_long, Group <= 10 | Group > 190)
fit <- rqa(students,
  actor = "Actor", action = "Action", time = "Time",
  group = "Achiever"
)
cmp <- compared(fit, iter = 500, seed = 1)
cmp
#>  measure group_a group_b n_a n_b n_blocks_a n_blocks_b mean_a mean_b difference ci_lower ci_upper     g g_lower g_upper effect_size permutations         p p_adjusted
#>       RR    High     Low 100 100        100        100  29.63  28.13       1.49    -2.80     6.31  0.09   -0.19    0.37        0.67          500 0.5309381  0.6371257
#>      DET    High     Low 100 100        100        100  61.76  63.80      -2.04    -6.61     3.11 -0.12   -0.38    0.18       -0.83          500 0.4311377  0.6371257
#>        L    High     Low 100 100        100        100   4.21   4.64      -0.43    -1.01     0.19 -0.21   -0.47    0.09       -1.51          500 0.1417166  0.6287425
#>     ENTR    High     Low 100 100        100        100   0.46   0.48      -0.02    -0.11     0.08 -0.04   -0.30    0.21       -0.30          500 0.7684631  0.7684631
#>      LAM    High     Low 100 100        100        100  28.80  33.98      -5.18   -12.64     2.14 -0.19   -0.47    0.07       -1.30          500 0.2095808  0.6287425
#>       TT    High     Low  69  75         69         75   2.32   2.40      -0.08    -0.30     0.16 -0.12   -0.45    0.23       -0.70          500 0.4910180  0.6371257
plot(cmp)
```
