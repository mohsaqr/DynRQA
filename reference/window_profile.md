# Diagonal recurrence profiles in sliding windows

A windowed diagonal recurrence profile describes how the coupling
between two sequences develops over time. The profile is computed within
windows that move along the two sequences, so that changes in the
strength of the coupling and in the lag at which it is strongest become
visible (Coco & Dale 2014; Coco et al. 2021).

`window_profile()` computes the profile of every pair of sequences
within windows of `window` consecutive positions, moved forward by
`step` positions. The result provides the recurrence at each lag of each
window. Recurrence at lag \\(k\\) is the percentage of recurrent points
on diagonal \\(k\\) of the cross-recurrence plot of the window, and
positive lags represent `y` later than `x`.

Pairs are formed as in
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md). For the
profile of the whole pair and a test of its peak, use
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md).

## Usage

``` r
# S3 method for class 'dynrqa_window_profile'
plot(x, unit = NULL, digits = 2L, ...)

window_profile(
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
  window,
  step = NULL,
  max_lag = 10L,
  digits = 2L,
  non_recurrent = NULL
)
```

## Arguments

- x:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  table that `window_profile()` returned.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the pair to draw. `NULL` (default) draws the first pair of
  the table.

- digits:

  Number of decimals in the returned table. Default 2.

- ...:

  Not used.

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
  percent. Each pair receives the smallest radius that reaches it in the
  plot of its whole series. The radius is not reported.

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

- window:

  Window length in positions of the original series; an integer of 2 or
  more. It has no default.

- step:

  Distance between the starts of the full windows; a positive integer.
  Default: a fifth of `window`, rounded down, and at least 1.

- max_lag:

  Largest lag in steps; an integer of 0 or more. Default 10.

- non_recurrent:

  States of categorical data that never recur, as a vector of their
  names. Default `NULL`: every state recurs with itself. See the section
  on states that never recur.

## Value

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
recurrence of one pair in every window and lag as a grid, with the lag
of the highest recurrence of each window outlined, and returns `NULL`
invisibly.

A data frame of class `dynrqa_table`, one row per pair, window and lag,
with the columns

- `unit`:

  character: the label of the pair.

- `team`, `group`:

  character: present only when given. `group` is `NA` for a pair whose
  two sequences differ in group.

- `x`, `y`:

  character: the labels of the two sequences.

- `window`:

  integer: the number of the window within the pair.

- `start`, `end`:

  integer: the first and the last position of the window in the original
  series.

- `lag`:

  integer: the lag, up to `max_lag` on both sides or as far as the
  window reaches.

- `recurrence`:

  numeric: the percentage of the points on that diagonal that are
  recurrent.

## Details

The profiles of successive windows describe change within a pair. A
window holds fewer points than the whole pair, so that the recurrence at
a single lag is less stable within a window. Lags beyond the length of a
window are omitted. When the two sequences of a pair differ in length,
the windows cover the positions that both sequences have.

## Windows

The windows follow the `windowdrp()` function of crqa. Let \\(w\\) be
`window`, \\(m\\) be `embed` and \\(\tau\\) be `delay`.

Continuous series are normalized once, over the whole series, before the
windows are formed. A window is taken from the original series and
embedded afterwards, so that a window of \\(w\\) positions has \\(w -
(m - 1) \tau\\) points. `rescale` is applied within each window. With
`target_rr`, the radius is determined once for the whole pair and used
in every window.

For a pair of \\(n\\) positions, the full windows start at position 1
and then at every `step` positions, and the last of them starts at or
before position \\(n - w - 1\\). One further window runs from the
position after the last full window to position \\(n\\). It has at least
2 positions and at most one more than `step`. It is therefore shorter
than the full windows when `step` is small, and it can be longer than
them when `step` is large. It is omitted when it is too short to embed.
With `step` above `window`, the positions between two full windows
belong to no window. A pair shorter than \\(w + 2\\) positions has no
window.

`windowdrp()` returns one number per window, the mean of the profile of
the window as a fraction. This number equals the mean of `recurrence`
over the lags of a window, divided by 100.

## Conditions

- `dynrqa_window_too_long`:

  This error is raised when no pair has a window. A warning of the same
  class names the pairs that are too short for a window when other pairs
  have one.

- `dynrqa_constant_series`:

  This warning is given for a window whose distances are all zero or
  missing. Such a window cannot be rescaled, and its `recurrence` is
  `NA`.

The other conditions are those of
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md).

## References

Coco, M. I., & Dale, R. (2014). Cross-recurrence quantification analysis
of categorical and continuous time series: An R package. *Frontiers in
Psychology, 5*, 510.
[doi:10.3389/fpsyg.2014.00510](https://doi.org/10.3389/fpsyg.2014.00510)

Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
[doi:10.32614/RJ-2021-062](https://doi.org/10.32614/RJ-2021-062)

## See also

[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
for the profile of the whole pair and its test.
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
for the RQA measures in sliding windows.

## Examples

``` r
window_profile(mdeaths,
  y = fdeaths, target_rr = 10, normalize = "zscore",
  window = 24, step = 12, max_lag = 2
)
#>   unit x y window start end lag recurrence
#>  x ~ y x y      1     1  24  -2      13.64
#>  x ~ y x y      1     1  24  -1      17.39
#>  x ~ y x y      1     1  24   0      25.00
#>  x ~ y x y      1     1  24   1      17.39
#>  x ~ y x y      1     1  24   2       4.55
#>  x ~ y x y      2    13  36  -2       9.09
#>  x ~ y x y      2    13  36  -1      30.43
#>  x ~ y x y      2    13  36   0      50.00
#>  x ~ y x y      2    13  36   1      13.04
#>  x ~ y x y      2    13  36   2          0
#> # ... 15 more rows: print(x, n = Inf) shows them all.
```
