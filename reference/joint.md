# Joint recurrence quantification analysis

Joint recurrence quantification analysis describes the times at which
several variables recur together. Each variable has its own recurrence
plot, and the joint recurrence plot marks the pairs of time points that
are recurrent in every one of them (Romano et al. 2004; Marwan et al.
2007). Each variable keeps its own radius or its own target recurrence
rate, so that variables on different scales contribute on equal terms.

`joint()` computes the measures of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
joint recurrence plot of several variables observed at the same time
points. The result provides these measures for each unit, together with
the radius of each variable for continuous data.

For one radius applied to the distance across all variables, use
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). For
categorical data the two analyses coincide, because a joint recurrence
is then a repeat of the whole vector of states.

`joint_rqa()` is the same function under its full name.

## Usage

``` r
joint(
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

joint_rqa(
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

  Variables observed at the same time points: a matrix or data frame
  with variables in columns and time in rows, a long log read with
  several `action` columns or with `team`, or the first of two sequences
  when `y` is given.

- y:

  Optional. A second sequence of the same length as `data`. The two
  sequences form the two variables of the joint plot. `action`, `value`
  and `team` are then left as `NULL`.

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

  Optional. With several `action` columns, each sequence is divided into
  one sequence per group value, as in
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md). With
  `team`, one column that is constant within a sequence, and teams are
  not divided.

- team:

  Optional. Name of the column identifying teams. It is constant within
  an actor and requires `actor`. The members of a team are its
  variables.

- time_threshold:

  Gap in seconds that starts a new sequence. Default 900.

- type:

  Type of the data: `"auto"` (default), `"categorical"` or
  `"continuous"`. With `"auto"`, numeric input is treated as continuous
  and other input as categorical.

- radius:

  For continuous data: one radius for every variable, or one per
  variable in the order of the columns; numbers of 0 or more. A vector
  of any other length is an error, in every unit. For categorical data
  recurrence is exact matching: `NULL` or a single 0.

- target_rr:

  For continuous data, an alternative to `radius`: a recurrence rate in
  percent that the plot of each variable reaches separately, as Romano
  et al. (2004) fix the recurrence rate of each subsystem. The
  recurrence rate of the joint plot is at most that of any one variable.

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
per unit, with the columns of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) and

- `members`:

  character: the variables of the unit, joined with commas.

- `n`:

  integer: the number of points of the analysed series.

- `radii`:

  character: the radius of each variable, to four significant digits,
  joined with commas. Present only for continuous data.

## Details

The variables are taken from one of four sources: two sequences given as
`data` and `y`, the members of each team, two or more `action` columns,
or a matrix or data frame with variables in columns and time in rows.
The variables of a unit are required to have the same length, and they
enter in full. Each variable is normalized, embedded and rescaled
separately.

With `y`, each of `data` and `y` is read as
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) reads
it: a vector is one variable, and a matrix or data frame with several
rows has its variables in columns and time in rows. Every column of both
sides is a variable of the joint plot. A side with one variable is
labelled `x` or `y`; the columns of a side with several are labelled
`x_<name>` or `y_<name>`, with the column name or else the column
number.
[`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md)
lists the radius of each variable.

## Conditions

- `dynrqa_not_multivariate`:

  The input has a single variable.

- `dynrqa_unequal_lengths`:

  The two sequences, or the members of a team, differ in length.

- `dynrqa_bad_radius_length`:

  `radius` has neither one value nor one per variable of a unit.

The other conditions are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004).
Multivariate recurrence plots. *Physics Letters A, 330*(3-4), 214-223.
[doi:10.1016/j.physleta.2004.07.066](https://doi.org/10.1016/j.physleta.2004.07.066)

## See also

[`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md)
for the radius of each variable.
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) for one radius
across the variables.
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) for the
cross-recurrence of two sequences.
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
measures and the methods.

## Examples

``` r
# Four stock indices: each recurs within its own 5 percent of distances.
markets <- joint(EuStockMarkets, target_rr = 5, normalize = "zscore")
summary(markets)
#>  unit             members    n                              radii   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV  RATIO DIV VENTR
#>     1 DAX, SMI, CAC, FTSE 1860 0.03585, 0.04197, 0.03515, 0.05795 0.41 75.30   2627 1860 4.04 1.56  0.54 84.62 3.96   30 184.80   0  1.88
plot(markets)
```
