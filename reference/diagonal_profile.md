# Diagonal recurrence profiles: lead and lag within pairs

The diagonal recurrence profile describes the timing of the coupling
between two sequences. Each diagonal of their cross-recurrence plot
corresponds to one lag, and the recurrence on a diagonal indicates how
often the second sequence repeats the first at that lag. The lag at
which the profile peaks indicates which sequence tends to follow the
other (Richardson & Dale 2005; Wallot & Leonardi 2018).

`diagonal_profile()` computes the profile of every pair of sequences for
the lags from `-max_lag` to `max_lag`. The result provides the peak of
each profile and the sequence that leads at the peak, together with a
surrogate test of the peak when `iter` is above 0.

Pairs are formed as in
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md). Use
[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
for the profile within sliding windows.

## Usage

``` r
diagonal_profile(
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
  max_lag = 10L,
  iter = 1000L,
  seed = NULL,
  non_recurrent = NULL
)

# S3 method for class 'dynrqa_profile'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_profile'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_profile'
plot(x, unit = NULL, digits = 2L, ...)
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
  percent. Each pair receives the smallest radius that reaches it in its
  own plot. The radius is not reported.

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

  Largest lag in steps; an integer of 0 or more. Default 10.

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

  A `dynrqa_profile` result.

- digits:

  Number of decimals shown. Default 2. p-values are shown unrounded.

- ...:

  Not used.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the pair
  to draw, as a label from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html) or as its row
  number. Default: the first.

## Value

An object of class `dynrqa_profile`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per pair, with the columns

- `unit`:

  character: the label of the pair.

- `team`, `group`:

  character: present only when given.

- `x`, `y`:

  character: the labels of the two sequences.

- `peak_lag`:

  integer: the lag with the largest excess. It is `NA`, with
  `peak_excess`, when no lag has overlap.

- `peak_excess`:

  numeric: the excess recurrence at that lag, in percentage points.

- `leader`:

  character: the sequence that leads at the peak. This is `x` for a
  positive lag and `y` for a negative one. It is `"none"` when the peak
  is at lag 0, has no excess or is undefined.

- `surrogates`:

  integer: the number of surrogates used, below `iter` when fewer are
  admissible. This column and the next two are present only when the
  test is run.

- `p`:

  numeric: the p-value of the peak.

- `p_adjusted`:

  numeric: `p` adjusted over the pairs by the method of Benjamini and
  Hochberg (1995).

[`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) returns
the full profile. [`print()`](https://rdrr.io/r/base/print.html) shows
the table of peaks and returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
profile of one pair with its chance level and peak. It returns `NULL`
invisibly.

## Details

Recurrence at lag \\(k\\) is the percentage of recurrent points on
diagonal \\(k\\), which pairs position \\(j\\) of `x` with position
\\(j + k\\) of `y`. Chance is the recurrence rate of the whole plot. It
represents the recurrence expected if the alignment of the two sequences
carried no information, and it is unchanged by any reordering of either
sequence. Excess is recurrence minus chance, in percentage points.

The peak is the lag with the largest excess. Among equal excesses the
lag closest to 0 is taken, and of two such lags the negative one. A peak
at a positive lag indicates that `y` follows `x`, so that `x` leads. A
peak at a negative lag indicates that `x` follows `y`. A peak describes
the timing of shared states. It does not establish that one sequence
influences the other.

## Surrogate test

The test examines whether the peak exceeds what the same two sequences
produce when their alignment is broken. For each surrogate, `y` is
circularly shifted by more than `max_lag` steps, which preserves the
structure of each sequence. The test statistic is the largest excess
over the lags. When a sequence admits at most `iter` distinct shifts,
each shift is used once and the test is exact. Otherwise `iter` distinct
shifts are drawn. The p-value is \\((b + 1) / (m + 1)\\) for \\(b\\) of
\\(m\\) surrogates at least as extreme (Phipson & Smyth 2010). A pair
too short to be shifted beyond `max_lag` has no surrogate, and its
p-value is `NA`.

## Conditions

- `dynrqa_no_pairs`:

  No team has two sequences.

- `dynrqa_short_for_surrogates`:

  This warning reports how many pairs are too short for the test.

The other conditions are those of
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md).

## References

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B, 57*(1), 289-300.
[doi:10.1111/j.2517-6161.1995.tb02031.x](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x)

Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
zero: Calculating exact p-values when permutations are randomly drawn.
*Statistical Applications in Genetics and Molecular Biology, 9*(1), 39.
[doi:10.2202/1544-6115.1585](https://doi.org/10.2202/1544-6115.1585)

Richardson, D. C., & Dale, R. (2005). Looking to understand: The
coupling between speakers' and listeners' eye movements and its
relationship to discourse comprehension. *Cognitive Science, 29*(6),
1045-1060.
[doi:10.1207/s15516709cog0000_29](https://doi.org/10.1207/s15516709cog0000_29)

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.
[doi:10.3389/fpsyg.2018.02232](https://doi.org/10.3389/fpsyg.2018.02232)

## See also

[`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) for the
profile at every lag.
[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
for profiles in sliding windows.
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
for team networks built from lagged recurrence.
[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
for another description of a pair.

## Examples

``` r
teams <- subset(group_regulation_long, Group <= 2)
prof <- diagonal_profile(teams,
  actor = "Actor", action = "Action",
  time = "Time", team = "Group", max_lag = 3,
  iter = 200, seed = 1
)
#> Warning: 45 pair(s) are too short for a circular shift beyond max_lag = 3: their p is NA.
prof
#>        unit team x  y peak_lag peak_excess leader surrogates         p p_adjusted
#>   1 | 1 ~ 2    1 1  2        1       54.17      1          0        NA         NA
#>   1 | 1 ~ 3    1 1  3       -2       17.47      3         19 0.8000000          1
#>   1 | 1 ~ 4    1 1  4        1       23.96      1          5 0.6666667          1
#>   1 | 1 ~ 5    1 1  5        2       91.67      1          0        NA         NA
#>   1 | 1 ~ 6    1 1  6       -3       23.33      6         11 0.6666667          1
#>   1 | 1 ~ 7    1 1  7       -1       25.00      7          0        NA         NA
#>   1 | 1 ~ 8    1 1  8        1       31.00      1         18 0.3684211          1
#>   1 | 1 ~ 9    1 1  9        0       25.00   none          0        NA         NA
#>  1 | 1 ~ 10    1 1 10        0       40.62   none          0        NA         NA
#>   1 | 2 ~ 3    1 2  3       -2        7.36      3         19 1.0000000          1
#> # ... 80 more rows: summary() returns them all.
plot(prof, unit = "1 | 1 ~ 2")
```
