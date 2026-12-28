# Cross-recurrence quantification analysis of pairs

Cross-recurrence quantification analysis describes the structure that
two sequences share. The cross-recurrence plot marks every pair of time
points at which the first sequence at one time and the second sequence
at another time are in the same state. Diagonal lines in this plot
represent stretches that the two sequences have in common, at the same
time or at a lag (Zbilut et al. 1998; Coco et al. 2021).

`cross()` computes the measures of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
cross-recurrence plot of every pair of sequences. The pair may be given
as two sequences, `data` and `y`. In a long log with `actor`, every pair
of sequences is analysed, within each team when `team` is given.

The analysis treats position `i` of each sequence as the same step. For
the lag at which two sequences repeat each other, use
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md).

`cross_rqa()` is the same function under its full name.

## Usage

``` r
cross(
  data,
  y = NULL,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
  team = NULL,
  time_threshold = 900,
  type = c("auto", "categorical", "continuous"),
  radius = NULL,
  target_rr = NULL,
  embed = 1L,
  delay = 1L,
  normalize = c("none", "unit", "zscore"),
  rescale = c("none", "mean", "max"),
  metric = c("euclidean", "maximum", "manhattan"),
  min_diag = 2L,
  min_vert = 2L,
  theiler = 0L,
  non_recurrent = NULL
)

cross_rqa(
  data,
  y = NULL,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
  team = NULL,
  time_threshold = 900,
  type = c("auto", "categorical", "continuous"),
  radius = NULL,
  target_rr = NULL,
  embed = 1L,
  delay = 1L,
  normalize = c("none", "unit", "zscore"),
  rescale = c("none", "mean", "max"),
  metric = c("euclidean", "maximum", "manhattan"),
  min_diag = 2L,
  min_vert = 2L,
  theiler = 0L,
  non_recurrent = NULL
)
```

## Arguments

- data:

  Sequence data: a long event log, a wide data frame or matrix with one
  sequence per row, a list of sequences, a vector or time series, or a
  sequence object of the tna, Nestimate or TraMineR packages.

- y:

  Optional. A second sequence, when `data` is a single sequence.
  `action`, `value` and `team` are then left as `NULL`.

- actor, session:

  Names of the columns identifying the sequences of a long log. In wide
  data, `actor` names a column that labels the rows.

- action, value:

  Name of the column holding the states or values of a long log. The two
  arguments are equivalent, and one of them is given.

- time:

  Optional. Name of the column of event times. It orders the events and,
  without `session`, separates sequences at long gaps.

- order:

  Optional. Name of a column giving the order of the events. It takes
  the place of `time` for ordering.

- group:

  Optional. Name of one column that is constant within a sequence, such
  as a condition. It is returned with the results and does not divide
  the sequences. A pair whose two sequences differ in group has `NA`.

- team:

  Optional. Name of the column identifying teams. It is constant within
  an actor and requires `actor`. Pairs are formed within teams.

- time_threshold:

  Gap in seconds that starts a new sequence. Default 900.

- type:

  Type of the data: `"auto"` (default), `"categorical"` or
  `"continuous"`. With `"auto"`, numeric input is treated as continuous
  and other input as categorical.

- radius:

  Recurrence threshold for continuous data; a number of 0 or more. Two
  points recur when their distance is at most `radius`. Left as `NULL`
  for categorical data.

- target_rr:

  For continuous data, an alternative to `radius`: a recurrence rate in
  percent. Each unit receives the smallest radius that reaches it.

- embed, delay:

  Dimension and delay of the time-delay embedding; positive integers.
  Default 1.

- normalize:

  For continuous data: `"none"` (default), `"unit"` for the unit
  interval or `"zscore"` for mean 0 and standard deviation 1.

- rescale:

  For continuous data: `"none"` (default), `"mean"` or `"max"`. The
  distances are divided by their mean or by their maximum before they
  are compared with the radius.

- metric:

  `"euclidean"` (default), `"maximum"` or `"manhattan"`: the distance
  between two points of continuous data.

- min_diag, min_vert:

  Minimum numbers of points in a diagonal and in a vertical line;
  positive integers. Default 2.

- theiler:

  Theiler window; an integer of 0 or more. Default 0, which keeps every
  point of the plot.

- non_recurrent:

  States of categorical data that never recur, as a vector of their
  names. Default `NULL`: every state recurs with itself. See the section
  on states that never recur.

## Value

A `dynrqa` object. See
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for its
methods. [`summary()`](https://rdrr.io/r/base/summary.html) has one row
per pair, with the columns of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) and

- `unit`:

  character: the pair, written `"a ~ b"`. With `team`, the team and
  `" | "` come first. Two sequences given directly are `"x ~ y"`.

- `team`:

  character: the team. Present only with `team`.

- `x`, `y`:

  character: the labels of the two sequences.

- `n_x`, `n_y`:

  integer: the numbers of points of the two analysed series.

## Details

The plot has the second sequence, `y`, in its rows and the first, `x`,
in its columns. The vertical measures `LAM`, `TT`, `maxV` and `VENTR`
therefore describe runs of `y` that repeat one state of `x`. `RR` and
`DET` do not depend on the order of the pair.
[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
compares the two directions.

Sequences of unequal length give a rectangular plot, and both sequences
enter in full. A cross-recurrence plot has no line of identity. A
Theiler window of `w` still excludes the pairs of positions that are
fewer than `w` steps apart.

## Multidimensional cross-recurrence

Two tables given as `data` and `y`, with the same variables in columns
and time in rows, give multidimensional cross-recurrence (Wallot 2019).
A point of the plot is then recurrent when the whole vector of `data` at
one time is close to the whole vector of `y` at another. Variables are
matched by position, so that the columns of the two tables are expected
in the same order. A table with a single row is read as one sequence
written across its columns, as in wide data. In a long log, several
`action` columns give the same analysis for every pair of actors.

## Conditions

- `dynrqa_no_pairs`:

  No team has two sequences.

- `dynrqa_bad_grouping`:

  The group or the team changes within a sequence.

- `dynrqa_bad_input`:

  `data` and `y` are not one sequence each, or differ in their number of
  variables.

The other conditions are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
[doi:10.32614/RJ-2021-062](https://doi.org/10.32614/RJ-2021-062)

Wallot, S. (2019). Multidimensional cross-recurrence quantification
analysis (MdCRQA): a method for quantifying correlation between
multivariate time-series. *Multivariate Behavioral Research, 54*(2),
173-191.
[doi:10.1080/00273171.2018.1512846](https://doi.org/10.1080/00273171.2018.1512846)

Zbilut, J. P., Giuliani, A., & Webber, C. L. (1998). Detecting
deterministic signals in exceptionally noisy environments using
cross-recurrence quantification. *Physics Letters A, 246*(1-2), 122-128.
[doi:10.1016/S0375-9601(98)00457-5](https://doi.org/10.1016/S0375-9601%2898%2900457-5)

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
measures and the methods.
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
for lead and lag within pairs.
[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
to compare the two directions of a pair.
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) for
joint recurrence.

## Examples

``` r
# Every pair of students within two teams.
teams <- subset(group_regulation_long, Group <= 2)
pairs <- cross(teams,
  actor = "Actor", action = "Action",
  time = "Time", team = "Group"
)
pairs
#>        unit team x  y n_x n_y    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>   1 | 1 ~ 2    1 1  2   8   7 12.50 57.14      1    4 4.00    0    NA     0   NA   NA  4.57 0.25    NA
#>   1 | 1 ~ 3    1 1  3   8  26 15.87 42.42      7    2 2.00    0    NA 12.12 2.00    2  2.67 0.50     0
#>   1 | 1 ~ 4    1 1  4   8  12 13.54 61.54      4    2 2.00    0    NA 15.38 2.00    2  4.54 0.50     0
#>   1 | 1 ~ 5    1 1  5   8   3  8.33     0      0   NA   NA   NA    NA     0   NA   NA     0   NA    NA
#>   1 | 1 ~ 6    1 1  6   8  18 16.67 45.83      5    3 2.20 0.50  0.72 37.50 3.00    5  2.75 0.33  0.64
#>   1 | 1 ~ 7    1 1  7   8   3  8.33     0      0   NA   NA   NA    NA     0   NA   NA     0   NA    NA
#>   1 | 1 ~ 8    1 1  8   8  25 19.00 42.11      7    3 2.29 0.60  0.86 26.32 2.00    2  2.22 0.33     0
#>   1 | 1 ~ 9    1 1  9   8   2 25.00     0      0   NA   NA   NA    NA     0   NA   NA     0   NA    NA
#>  1 | 1 ~ 10    1 1 10   8   4  9.38 66.67      1    2 2.00    0    NA     0   NA   NA  7.11 0.50    NA
#>   1 | 2 ~ 3    1 2  3   7  26 12.64 39.13      4    3 2.25 0.56  0.81  8.70 2.00    2  3.10 0.33     0
#> # ... 80 more rows: summary() returns them all.
plot(pairs, unit = "1 | 1 ~ 2")


# Two sequences given directly.
cross(c("a", "b", "a", "c", "a", "b"),
  y = c("b", "a", "b", "a", "c", "a")
)
#>   unit x y n_x n_y    RR   DET NRLINE maxL    L ENTR rENTR LAM TT maxV RATIO  DIV VENTR
#>  x ~ y x y   6   6 38.89 64.29      3    5 3.00 0.64  0.92   0 NA   NA  1.65 0.20    NA
```
