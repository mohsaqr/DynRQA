# Multidimensional recurrence quantification analysis

Multidimensional recurrence quantification analysis describes the joint
dynamics of several variables observed at the same time points. The
variables are treated as one multidimensional sequence, and a time point
recurs when the whole vector of values recurs. The measures then
characterize the group of variables as one system (Wallot et al. 2016).

`md()` computes the measures of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for such
sequences. With categorical data, a point recurs when every variable
repeats its state. With continuous data, it recurs when the distance
between the two vectors is at most `radius`.

One radius applies to the distance across all variables, so that
variables on different scales are best normalized. For a separate radius
for each variable, use
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md).

`md_rqa()` is the same function under its full name.

## Usage

``` r
md(
  data,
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

md_rqa(
  data,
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
  with variables in columns and time in rows, or a long log read with
  several `action` columns or with `team`.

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
  `team`, one column that is constant within a sequence. Teams are not
  divided, and a team whose members differ in group has `NA`.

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
per team or sequence, with the columns of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) and

- `members`:

  character: the variables of the unit, joined with commas.

- `n`:

  integer: the number of points of the analysed series.

## Details

The variables are taken from one of three sources. With `team`, the
members of each team are the variables, aligned by position. The
sequences of the members of a team are required to have equal length,
and they enter in full. With two or more `action` columns, the columns
are the variables of each sequence. A matrix or data frame without
`action` is read as one multivariate sequence, with variables in columns
and time in rows.

## Embedding parameters

The variables share one delay and one embedding dimension.
[`shared_embedding()`](https://pak.dynasite.org/DynRQA/reference/shared_embedding.md)
derives them from the estimates of the single variables. Without
embedding (`embed = 1`), the variables themselves are taken as the
coordinates of the phase space (Wallot et al. 2016).

## Circular variables

An angle, such as the relative phase of two rhythmic movements, has no
distance in the ordinary sense: 359 and 1 degree are close, although the
numbers are far apart. Such a variable is entered as two variables, its
cosine and its sine, which `md()` treats as one two-dimensional series
(Hall et al. 2023). The distance between two time points is then the
length of the chord between their angles, which is at most 2.

## Conditions

- `dynrqa_not_multivariate`:

  The input has a single variable.

- `dynrqa_unequal_lengths`:

  The members of a team differ in length.

The other conditions are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Hall, C., Kim, J. C., & Paxton, A. (2023). Multidimensional recurrence
quantification analysis of human-metronome phasing. *PLOS ONE, 18*(2),
e0279987.
[doi:10.1371/journal.pone.0279987](https://doi.org/10.1371/journal.pone.0279987)

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.
[doi:10.3389/fpsyg.2018.02232](https://doi.org/10.3389/fpsyg.2018.02232)

Wallot, S., Roepstorff, A., & Mønster, D. (2016). Multidimensional
recurrence quantification analysis (MdRQA) for the analysis of
multidimensional time-series: A software implementation in MATLAB and
its application to group-level data in joint action. *Frontiers in
Psychology, 7*, 1835.
[doi:10.3389/fpsyg.2016.01835](https://doi.org/10.3389/fpsyg.2016.01835)

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
measures and the methods.
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) for a
radius per variable.
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) for
pairs.

## Examples

``` r
# Four European stock indices as one 4-dimensional series.
stocks <- md(EuStockMarkets, radius = 0.1, normalize = "zscore")
summary(stocks)
#>  unit             members    n   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR
#>     1 DAX, SMI, CAC, FTSE 1860 1.23 89.88   6905 1860 5.52 2.21  0.54 93.98 7.07   53 73.27   0  2.69
plot(stocks)
```
