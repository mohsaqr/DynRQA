# Recurrence quantification analysis of sequences

Recurrence quantification analysis (RQA) describes the temporal
structure of a sequence through the times at which it returns to states
it has visited before. The recurrence plot marks every pair of time
points at which the sequence is in the same state. Its recurrent points
form diagonal lines where a stretch of the sequence is repeated, and
vertical lines where the sequence stays in one state (Webber & Zbilut
1994; Marwan et al. 2007).

`rqa()` computes the recurrence measures of every sequence in `data`.
The recurrence rate describes how often states recur. Determinism
describes how much of the recurrence belongs to repeated stretches, and
laminarity and trapping time describe how much belongs to periods of
staying in a state. The result provides these measures for each
sequence, together with the distribution of line lengths from which they
are computed.

Categorical sequences recur where two states match. Continuous sequences
recur where two points lie within `radius` of each other, after an
optional time-delay embedding. For pairs of sequences, use
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md). For
several variables observed together, use
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md).

## Usage

``` r
rqa(
  data,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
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

# S3 method for class 'dynrqa'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa'
plot(
  x,
  type = c("recurrence", "lines", "metrics"),
  unit = NULL,
  measure = "DET",
  style = c("clean", "sequence", "states", "structure", "distance", "difference"),
  digits = 2L,
  point_size = 1,
  scale = c("rank", "linear"),
  breaks = NULL,
  colors = NULL,
  ...
)

# S3 method for class 'dynrqa_table'
print(x, digits = attr(x, "digits") %||% 2L, n = NULL, ...)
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

- group:

  Optional. Names of the columns to analyse by. Each sequence is divided
  into one sequence per group value. See *Groups*.

- time_threshold:

  Gap in seconds that starts a new sequence. Default 900.

- type:

  Type of the data: `"auto"` (default), `"categorical"` or
  `"continuous"`. With `"auto"`, numeric input is treated as continuous
  and other input as categorical. For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the view.
  `"recurrence"` (default) draws the recurrence plot of one unit,
  `"lines"` the distribution of line lengths and `"metrics"` one measure
  across the units, by group when there is one.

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

- x, object:

  A `dynrqa` result. For the
  [`print()`](https://rdrr.io/r/base/print.html) method of a
  `dynrqa_table`: a table returned by
  [`summary()`](https://rdrr.io/r/base/summary.html) or by a verb.

- digits:

  Number of decimals shown. Default 2. Exact zeros print as `0`, counts
  print without decimals, and p-values are shown unrounded. A printed
  table is never broken into blocks of columns.

- ...:

  Not used.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the unit
  to draw, as a label from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html) or as its row
  number. Default: the first unit. The view `"lines"` shows all units
  together by default.

- measure:

  For the view `"metrics"`: the measure to show. Default `"DET"`.

- style:

  The style of the recurrence plot: `"clean"` (default), `"sequence"`,
  `"states"`, `"structure"`, `"distance"` or `"difference"`. See
  *Recurrence plot styles*.

- point_size:

  For the view `"recurrence"`: the width of the symbol drawn for a
  recurrent point, in units of one point of the plot; a number of 1 or
  more. Default 1. Larger symbols keep a long series visible. They
  overlap, so that lines appear thicker than they are.

- scale:

  For the styles `"distance"` and `"difference"`: `"rank"` (default) or
  `"linear"`, the placing of the colour steps.

- breaks:

  For the styles `"distance"` and `"difference"`: the boundaries between
  the colour steps, in increasing order. Rank steps take percentages of
  all points, by default 5, 10, 25, 50, 75 and 90. Linear steps take
  positive values in the units of the plot, by default six equally
  spaced values, which give seven steps. The difference style applies
  them on both sides of zero.

- colors:

  For the styles `"distance"` and `"difference"`: two or more colours,
  from the smallest value to the largest. Default: `#0072B2`, `#56B4E9`
  and white for distance, and `#D33F6A`, white and `#4A6FE3` for
  difference.

- n:

  For the [`print()`](https://rdrr.io/r/base/print.html) method of a
  `dynrqa_table`: the number of rows printed. Default `NULL`: every row
  of a table of up to 20 rows, and the first 10 of a longer one.
  `n = Inf` prints every row.

## Value

An object of class `dynrqa`. It holds the measures of every unit, the
line-length distribution, the prepared sequences and the settings.
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) return
the same class, and the methods below apply to all four.
[`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
returns any table of the object by name.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per unit, with the columns

- `unit`:

  character: the label of the unit.

- `actor`, `session`, `group`:

  character: what the unit is. Each is present only where it applies.
  The same holds for `team`, `x`, `y` and `members` in the other
  analyses.

- `n`:

  integer: the number of points of the series after embedding. Pairs
  have `n_x` and `n_y`.

- `radius`:

  numeric: the radius used. Present only with `target_rr`.

- `RR`:

  numeric: recurrence rate, the percentage of points of the plot that
  are recurrent.

- `DET`:

  numeric: determinism, the percentage of recurrent points on diagonal
  lines.

- `NRLINE`, `maxL`, `L`:

  the number, the longest and the mean length of the diagonal lines.

- `ENTR`:

  numeric: Shannon entropy (natural log) of the diagonal line lengths.

- `rENTR`:

  numeric: `ENTR` divided by the log of the number of distinct line
  lengths, as in crqa. It is `NA` with fewer than two distinct lengths.

- `LAM`:

  numeric: laminarity, the percentage of recurrent points on vertical
  lines.

- `TT`, `maxV`:

  trapping time, which is the mean length of the vertical lines, and the
  longest vertical line.

- `RATIO`:

  numeric: `DET` divided by `RR` (Webber & Zbilut 1994).

- `DIV`:

  numeric: divergence, one over `maxL`.

- `VENTR`:

  numeric: Shannon entropy (natural log) of the vertical line lengths.

Printing the result or its table starts with the column names. By
default, [`print()`](https://rdrr.io/r/base/print.html) shows every row
up to 20 rows. For longer tables it shows the first 10 rows followed by
the number left. An empty table shows only the column names.
[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws one view
per call and returns `NULL` invisibly.

## Details

The measures follow Marwan et al. (2007) and the crqa package (Coco et
al. 2021). A diagonal line is a run of recurrent points parallel to the
main diagonal, and a vertical line is a run of recurrent points in one
column. A line enters the measures when it has at least `min_diag` or
`min_vert` points. The recurrence rate is expressed as a percentage of
all points of the plot. A measure is `NA` when the plot holds nothing
for it to summarize, as for a plot without recurrent points or without
lines.

The measures depend on the radius, the embedding, the minimum line
lengths and the length of the sequence. They describe a sequence under
the chosen settings, and comparisons between sequences are clearest when
the settings and the lengths are similar.
[`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
examines how a result changes with the settings.

Each analysed sequence is called a unit in the results. In the other
analyses of the package a unit is a pair of sequences or a team.

## The line of identity

Each point of a sequence recurs with itself, which gives the main
diagonal of the plot, the line of identity. `rqa()` keeps this line by
default. A Theiler window of `w` excludes every pair of time points
fewer than `w` steps apart, so that a window of 1 excludes the line of
identity. While the line of identity is kept, it is the longest diagonal
line, and the divergence `DIV` equals one over the length of the
sequence. With a Theiler window of 1, `DIV` describes the other lines.

## Embedding and radius

When `normalize` is set, each variable is normalized before the
distances are computed. With `embed` above 1, a point of the embedded
sequence consists of `embed` values spaced `delay` steps apart. For
categorical data such a point is the run of `embed` states. With
`target_rr`, each sequence receives the smallest radius that reaches the
requested recurrence rate, as in
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md).

A distance that exceeds the radius by rounding error alone is treated as
within it, so that the result does not depend on the unit of the data.
For example, 1.1 - 0.9 is stored as slightly more than 0.2. The
tolerance is a relative difference of about 1.5e-8.

## Input

A long event log is a data frame in which `action` or `value` names the
column of states or values. The events are ordered by the `order` column
when it is given, and by `time` otherwise. When neither is given, the
events keep the order of the rows. One sequence is formed for each
combination of `actor` and `session`. When `time` is given without
`session`, a gap longer than `time_threshold` seconds starts a new
sequence, and the resulting sequences are numbered in a `session`
column. Times may be POSIXct, Date, numeric seconds or text that can be
read as a date-time.

Wide data hold one sequence per row. Sequence objects of the tna,
Nestimate and TraMineR packages are read directly, and the column
arguments do not apply to them. The supported classes are `tna`,
`group_tna`, `tna_seq_data`, `tna_data`, `netobject`, `netobject_group`,
`nestimate_data` and `stslist`.

## Missing values

Missing values are retained. A missing value within a sequence remains a
position at which nothing recurs, so that the time axis is unchanged and
lines end there. Trailing missing values in a row of wide data are
treated as padding and removed. Normalization uses the observed values.
A sequence without any observed value is omitted with a warning.

## States that never recur

Some states are not meant to match themselves. In a communication log,
silence at two moments is not a repeated behaviour, yet it fills the
plot with recurrent points and raises `RR` and the line measures
(Landfair et al. 2026). In a pair of coded sequences, only the state
under study may be of interest (Duong et al. 2024). `non_recurrent`
names such states. Their positions are kept and treated as missing
values: nothing recurs there, lines end there, and the time axis is
unchanged. This is the treatment that replaces every such position by a
value that occurs only once. The tables and plots show these positions
as missing.

A consequence is that a stretch of such a state and a stretch without
any repeated state both lower the measures, and the result does not
separate them. Every named state must occur in the data. The argument
applies to categorical data only.

In [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) a time
point never recurs when every variable is in one of the named states,
for example when no member of a team speaks. In
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) the
states are set aside in each variable separately.

## Groups

`group` divides each sequence into one sequence per group value, so that
a single call analyses every group. For example, `group = "year"`
analyses each year of a series of several years separately. A group that
is constant within a sequence, such as an experimental condition, labels
the sequence without dividing it. The group value is returned in the
`group` column, with several columns joined by `" / "`. It is added to
the unit label when a sequence was divided.

Each resulting sequence is normalized separately and, with `target_rr`,
receives its own radius. A fixed `radius` without normalization applies
the same absolute distance to every sequence (Marwan 2011). A group
value that returns after another value within a sequence is refused,
because its two runs are not adjacent in time. A `session` column that
numbers the runs resolves this. In wide data, `group` names one column
that labels the rows.
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
summarizes the measures by group.

## Recurrence plot styles

The default view of
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
recurrence plot of one unit. The `"clean"` style shows the recurrent
points in one colour. The `"sequence"` style adds the sequence along
both axes, as state tiles for categorical data and as a line for a
continuous series. Tiles are labelled with the first three letters of
their state for sequences of up to 40 positions. The `"states"` style
additionally colours each recurrent point by the state that recurs
there, and applies to categorical data. Both styles name the states in a
key. A state has the same colour in every unit of a fit and in the plots
of its tables: the colours follow the frequency of the states over the
whole fit, the most frequent state first, and repeat after nine states.

The `"structure"` style colours each recurrent point by the structure it
belongs to: a diagonal line of at least `min_diag` points, a vertical
line of at least `min_vert` points, both, or neither (an isolated
point). These are the points that `DET` and `LAM` count, and the key
gives the share of the recurrent points of each kind. Because a point on
both kinds of line is shown once, the share of diagonal lines plus the
share of both equals `DET`.

Two further styles apply to continuous data and colour every point of
the plot, so that the display does not depend on the radius. The
`"distance"` style shows the distance between the two time points in
units of the radius, with close pairs dark and distant pairs white. It
corresponds to the unthresholded recurrence plot (Marwan et al. 2007).
The `"difference"` style shows the value on the horizontal axis minus
the value on the vertical axis, with blue for higher, red for lower and
white for equal values. It applies to one variable without embedding.
The difference display is specific to this package and has no
counterpart in the recurrence literature, and it is best read as a
picture of the data. Both styles use discrete colour steps with a key,
and points with a missing value are grey.

`scale` determines where the colour steps fall. Rank steps fall at
shares of all points, which keeps a few extreme values from dominating
the display. The key gives the share of points at or below each
boundary. This share is the recurrence rate that the corresponding
distance would produce as a radius, and with tied values it can differ
from the percentage requested. Linear steps fall at values, so that
colour is proportional to the distance or difference. Rank steps are a
display choice of this package. The choice of steps affects the display
and leaves the measures unchanged. By default the closest distance step
has the colour of the recurrence plot.

## Conditions

Conditions are classed. Every error also inherits from `dynrqa_error`.

- `dynrqa_missing_column`:

  A named column is not in `data`.

- `dynrqa_bad_grouping`:

  A group value returns within a sequence.

- `dynrqa_bad_time`:

  The times cannot be read.

- `dynrqa_missing_radius`:

  Continuous data have neither a radius nor a target recurrence rate.

- `dynrqa_target_unreachable`:

  The target recurrence rate exceeds the share of points of the plot
  that can recur.

- `dynrqa_too_short`:

  A sequence is too short to embed, or no sequence has an observed
  value.

- `dynrqa_constant_series`:

  A constant sequence is normalized or rescaled.

- `dynrqa_no_sequences`:

  A sequence object carries no sequence data.

- `dynrqa_unknown_unit`:

  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) is asked for
  a unit that does not exist.

- `dynrqa_bad_input`:

  Any other invalid argument, including a plot style that the data do
  not support.

- `dynrqa_empty_sequence`:

  This warning is given when sequences without an observed value were
  omitted.

## References

Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
[doi:10.32614/RJ-2021-062](https://doi.org/10.32614/RJ-2021-062)

Duong, S., Davis, T. J., Bachman, H. J., Votruba-Drzal, E., & Libertus,
M. E. (2024). Exploring dynamic structures of dyadic conversations using
categorical cross recurrence quantification analysis: A tutorial. *The
Quantitative Methods for Psychology, 20*(2), 121-136.
[doi:10.20982/tqmp.20.2.p121](https://doi.org/10.20982/tqmp.20.2.p121)

Landfair, J. T., Peel, M. A., Johnson, C. J., Amazeen, P. G., & Cooke,
N. J. (2026). Applications of categorical recurrence quantification
analysis to communications in teams: Lessons learned and best practices.
*Journal of Cognitive Engineering and Decision Making*.
[doi:10.1177/15553434261494809](https://doi.org/10.1177/15553434261494809)

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.
[doi:10.1142/S0218127411029008](https://doi.org/10.1142/S0218127411029008)

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.
[doi:10.1152/jappl.1994.76.2.965](https://doi.org/10.1152/jappl.1994.76.2.965)

## See also

[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) for
pairs. [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) for
several variables.
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) and
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) to
choose the settings.
[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
and
[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
for the lines of the plot.
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
and
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
for groups.
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
and
[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
for tests and intervals.

## Examples

``` r
# One auto-RQA per student in the first 20 teams.
students <- subset(group_regulation_long, Group <= 20)
fit <- rqa(students,
  actor = "Actor", action = "Action", time = "Time",
  group = "Achiever"
)
fit
#>  unit actor group  n    RR    DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>     1     1  High  8 21.88  57.14      1    8  8.00    0    NA     0   NA   NA  2.61 0.12    NA
#>     2     2  High  7 18.37  77.78      1    7  7.00    0    NA     0   NA   NA  4.23 0.14    NA
#>     3     3  High 26 19.82  49.25     15   26  4.40 1.25  0.90 11.94 2.00    2  2.48 0.04     0
#>     4     4  High 12 16.67  50.00      1   12 12.00    0    NA 25.00 2.00    2  3.00 0.08     0
#>     5     5  High  3 33.33 100.00      1    3  3.00    0    NA     0   NA   NA  3.00 0.33    NA
#>     6     6  High 18 37.04  71.67     31   18  2.77 0.75  0.54 75.00 3.00    5  1.94 0.06  0.64
#>     7     7  High  3 33.33 100.00      1    3  3.00    0    NA     0   NA   NA  3.00 0.33    NA
#>     8     8  High 25 25.76  42.86     21   25  3.29 0.50  0.46 31.06 2.00    2  1.66 0.04     0
#>     9     9  High  2 50.00 100.00      1    2  2.00    0    NA     0   NA   NA  2.00 0.50    NA
#>    10    10  High  4 25.00 100.00      1    4  4.00    0    NA     0   NA   NA  4.00 0.25    NA
#> # ... 190 more rows: summary() returns them all.
plot(fit, type = "metrics", measure = "DET")


# A continuous series: yearly sunspot numbers, embedded in 2 dimensions.
sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
summary(sun)
#>  unit   n   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR
#>     1 288 7.46 74.71   1465  288 3.15 1.35  0.56 49.05 2.63    7 10.02   0  1.07
plot(sun)
```
