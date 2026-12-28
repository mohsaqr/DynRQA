# Team synchrony networks from lagged recurrence

A synchrony network describes who follows whom in a team. Lagged
recurrence between two sequences indicates how often one member repeats
the states of another a few steps later (Wallot & Leonardi 2018).
Computed for every ordered pair of members, it represents the team as a
directed weighted network.

`sync_network()` builds one such network per team. The edge from member
`i` to member `j` describes how much more often `j` repeats `i` within 1
to `max_lag` steps than chance. Its weight is the largest excess
recurrence over those lags, in percentage points, as defined in
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md).
The result provides the edges with their lags, together with a surrogate
test of each edge when `iter` is above 0.

The analysis treats position `i` of the sequence of each member as the
same step. Without `team`, all sequences form one network.

## Usage

``` r
sync_network(
  data,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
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
  max_lag = 5L,
  iter = 1000L,
  seed = NULL,
  non_recurrent = NULL
)

# S3 method for class 'dynrqa_sync'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_sync'
summary(object, table = c("edges", "nodes"), digits = 2L, ...)

# S3 method for class 'dynrqa_sync'
plot(x, team = NULL, type = c("network", "heatmap"), digits = 2L, ...)
```

## Arguments

- data:

  Sequence data: a long event log, a wide data frame or matrix with one
  sequence per row, a list of sequences, a vector or time series, or a
  sequence object of the tna, Nestimate or TraMineR packages.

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

- team:

  Optional. Name of the column identifying teams. It is constant within
  an actor and requires `actor`. For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the team to
  draw, given as a label or as its position. Default: the first.

- time_threshold:

  Gap in seconds that starts a new sequence. Default 900.

- type:

  Type of the data: `"auto"` (default), `"categorical"` or
  `"continuous"`. For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): `"network"`
  (default) or `"heatmap"`. See *Plots*.

- radius:

  Recurrence threshold for continuous data; a number of 0 or more. Two
  points recur when their distance is at most `radius`. Left as `NULL`
  for categorical data.

- target_rr:

  For continuous data, an alternative to `radius`: a recurrence rate in
  percent. Each ordered pair of members receives the smallest radius
  that reaches it in its own plot. The radius is not reported.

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

- max_lag:

  Largest lag in steps; a positive integer. Default 5.

- iter:

  Maximum number of surrogates for the test. Default 1000. A value of 0
  omits the test.

- seed:

  Optional. Seed for the surrogates; a single number. The random number
  state of the caller is restored afterwards.

- non_recurrent:

  States of categorical data that never recur, as a vector of their
  names. Default `NULL`: every state recurs with itself. See the section
  on states that never recur.

- x, object:

  A `dynrqa_sync` result.

- digits:

  Number of decimals shown. Default 2. p-values are shown unrounded.

- ...:

  For the network plot: further arguments for
  [`cograph::splot()`](https://sonsoles.me/cograph/reference/splot.html),
  which take precedence over the style. Otherwise not used.

- table:

  For [`summary()`](https://rdrr.io/r/base/summary.html): `"edges"`
  (default) for one row per directed edge, or `"nodes"` for one row per
  member.

## Value

An object of class `dynrqa_sync`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`. The table of edges has one row per directed
edge, self-loops included, with the columns

- `team`:

  character: the team. Present only with `team`.

- `from`, `to`:

  character: the member who leads and the member who follows.

- `weight`:

  numeric: the excess recurrence at the best lag, in percentage points.

- `lag`:

  integer: that lag, from 1 to `max_lag`. When no lag has overlap, as
  for a follower with one position, the peak is undefined: `weight`,
  `lag` and `recurrence` are `NA` and the edge has no test.

- `recurrence`, `chance`:

  numeric: the recurrence at that lag and the recurrence rate of the
  whole plot, in percent.

- `surrogates`:

  integer: the number of surrogates used. All admissible ones are used
  when there are at most `iter`. This column and the next two are
  present only when the test is run.

- `p`, `p_adjusted`:

  numeric: the p-value of the edge and its adjustment within the team.

The table of nodes has one row per member: `team` when given, `member`,
`n` (the number of points of the series) and `RR` (the recurrence rate
of the member's own sequence, in percent). `RR` is the `chance` of the
member's self-loop, so with `target_rr` it uses the same calibrated
radius.

[`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md)
returns the network of one team.
[`print()`](https://rdrr.io/r/base/print.html) shows the table of edges
and returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws one team
and returns `NULL` invisibly.

## Details

An edge describes the timing of shared states between two members. It
does not establish that one member influences the other. The self-loop
of a member is the same quantity for the member repeating their own
earlier states, and it is retained in the network.

## Surrogate test

Each edge is tested against surrogates that leave the recurrence rate
unchanged. For an edge between two members, the sequence of the follower
is circularly shifted by more than `max_lag` steps. Each member then
keeps their own structure, and the alignment between the two is broken.
For a self-loop the sequence is shuffled, which removes its sequential
structure. p-values are adjusted by the method of Benjamini and Hochberg
(1995) within each team. An edge whose sequence is too short to be
shifted beyond `max_lag` has no surrogate, and its p-value is `NA`.

## Plots

The network plot draws one team with the `splot()` function of the
cograph package, which is required for this view. It uses the style
described in
[`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md)
and adds a key below the plot. The heatmap draws the weight matrix in
base graphics, with the values printed in it.

## Conditions

- `dynrqa_missing_suggest`:

  The network plot is asked for without the cograph package.

- `dynrqa_unknown_unit`:

  A team does not exist.

- `dynrqa_short_for_surrogates`:

  This warning reports how many edges are too short for the test.

The other conditions are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B, 57*(1), 289-300.
[doi:10.1111/j.2517-6161.1995.tb02031.x](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x)

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.
[doi:10.3389/fpsyg.2018.02232](https://doi.org/10.3389/fpsyg.2018.02232)

## See also

[`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md)
for the network of one team.
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
for the profile of each pair over negative and positive lags.
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) for the
measures of each pair.

## Examples

``` r
teams <- subset(group_regulation_long, Group <= 2)
sync <- sync_network(teams,
  actor = "Actor", action = "Action",
  time = "Time", team = "Group", max_lag = 3,
  iter = 200, seed = 1
)
#> Warning: 72 edge(s) involve sequences too short for a circular shift beyond max_lag = 3: their p is NA.
sync
#>  team from to weight lag recurrence chance surrogates         p p_adjusted
#>     1    1  1  -5.21   2      16.67  21.88        200 0.9900498          1
#>     1    1  2  54.17   1      66.67  12.50          0        NA         NA
#>     1    1  3   9.13   1      25.00  15.87         19 0.9000000          1
#>     1    1  4  23.96   1      37.50  13.54          5 0.1666667          1
#>     1    1  5  91.67   2     100.00   8.33          0        NA         NA
#>     1    1  6   8.33   1      25.00  16.67         11 0.7500000          1
#>     1    1  7  -8.33   1          0   8.33          0        NA         NA
#>     1    1  8  31.00   1      50.00  19.00         18 0.1052632          1
#>     1    1  9 -25.00   1          0  25.00          0        NA         NA
#>     1    1 10  23.96   1      33.33   9.38          0        NA         NA
#> # ... 190 more rows: summary() returns them all.
plot(sync, team = "1", type = "heatmap")

if (requireNamespace("cograph", quietly = TRUE)) {
  plot(sync, team = "1")
}
```
