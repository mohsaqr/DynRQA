# Choose the embedding dimension by Cao's method

The embedding dimension is the number of delayed values that represent
one state of a system. Cao (1997) determines it from the change in the
distance between nearest neighbours when a dimension is added. The
statistic \\(E1(d)\\) stops changing once the dimension \\(d\\) is large
enough to unfold the dynamics. A second statistic, \\(E2(d)\\),
distinguishes deterministic from random data, for which it stays near 1
at every dimension.

`embedding()` computes these statistics for every continuous sequence at
the dimensions 1 to `dim_max` and returns the dimension at which
\\(E1\\) saturates. The result provides the dimension for each sequence,
together with the statistics at every dimension.

The dimension is used as `embed` in
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md). For the
false nearest neighbours test, whose tolerance settings Cao's method was
proposed to avoid, use
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md).

`estimate_embedding()` is the same function under its full name.

## Usage

``` r
embedding(
  data,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
  time_threshold = 900,
  delay = 1L,
  dim_max = 10L,
  threshold = 0.95,
  max_change = 0.1,
  metric = c("maximum", "euclidean")
)

estimate_embedding(
  data,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
  time_threshold = 900,
  delay = 1L,
  dim_max = 10L,
  threshold = 0.95,
  max_change = 0.1,
  metric = c("maximum", "euclidean")
)

# S3 method for class 'dynrqa_embedding'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_embedding'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_embedding'
plot(x, unit = NULL, digits = 2L, ...)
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
  into one sequence per group value, as in
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

- time_threshold:

  Gap in seconds that starts a new sequence. Default 900.

- delay:

  Embedding delay, for example from
  [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md); a
  positive integer. Default 1.

- dim_max:

  Largest dimension evaluated; an integer of 3 or more. Default 10.

- threshold:

  Level of \\(E1\\) that is treated as saturated. Default 0.95.

- max_change:

  Largest relative change of \\(E1\\) that is treated as stable; a
  positive number. Default 0.1.

- metric:

  `"maximum"` (default), as in Cao (1997), or `"euclidean"`.

- x, object:

  A `dynrqa_embedding` result.

- digits:

  Number of decimals shown. Default 2.

- ...:

  Not used.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  sequence to draw, given as a label from the `unit` column or as its
  row number. Default: the first.

## Value

An object of class `dynrqa_embedding`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per sequence, with the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow where they apply.

- `dimension`:

  integer: the chosen dimension. It is `NA` when \\(E1\\) does not
  saturate below `dim_max`.

- `E1`:

  numeric: \\(E1\\) at that dimension.

[`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md)
returns the four statistics at every dimension.
[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws \\(E1\\)
and \\(E2\\) of one sequence against \\(d\\) and names the chosen
dimension in the title. It returns `NULL` invisibly.

## Details

\\(E(d)\\) is the mean ratio of the distance between a point and its
nearest neighbour in \\(d + 1\\) dimensions to their distance in \\(d\\)
dimensions. \\(E^\*(d)\\) is the mean distance between the values that
follow a point and its nearest neighbour. The two statistics are the
ratios \$\$E1(d) = \frac{E(d + 1)}{E(d)}, \qquad E2(d) = \frac{E^\*(d +
1)}{E^\*(d)}.\$\$

The chosen dimension is the first \\(d\\) at which \\(E1(d)\\) reaches
`threshold` and changes by less than `max_change`, in relative terms, at
\\(d + 1\\). This is the rule of the `estimateEmbeddingDim()` function
of nonlinearTseries. Each sequence is z-scored first, as there. When
\\(E1\\) does not saturate below `dim_max`, the dimension is `NA` with a
warning.

## Agreement with other software

Distances use the maximum norm, as in Cao (1997), for the neighbour
search and for the separation in \\(d + 1\\) dimensions. With
`metric = "euclidean"`, the Euclidean distance is used for both.
nonlinearTseries 0.3.1 searches neighbours by Euclidean distance and
measures the separation with the maximum norm, so that its \\(E\\)
agrees with this function at \\(d = 1\\). \\(E\\) and \\(E^\*\\) equal
the statistics of NeuroKit2's `complexity_dimension()` with the method
`"afn"` and no Theiler window. Under the maximum norm two neighbours are
often equally near, because delay vectors share coordinates. The earlier
point is then used, and other implementations may choose the other one.

## Conditions

- `dynrqa_bad_input`:

  The data are not continuous or hold a missing value.

- `dynrqa_not_univariate`:

  A sequence has several variables.

- `dynrqa_too_short`:

  A sequence is too short for `dim_max` at this delay.

- `dynrqa_no_dimension`:

  This warning reports how many sequences have no dimension.

The conditions for reading the data are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Cao, L. (1997). Practical method for determining the minimum embedding
dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.
[doi:10.1016/S0167-2789(97)00118-8](https://doi.org/10.1016/S0167-2789%2897%2900118-8)

Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
embedding dimension for phase-space reconstruction using a geometrical
construction. *Physical Review A, 45*(6), 3403-3411.
[doi:10.1103/PhysRevA.45.3403](https://doi.org/10.1103/PhysRevA.45.3403)

## See also

[`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md)
for the statistics at every dimension.
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
for the test of Kennel et al. (1992).
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) for the
delay.

## Examples

``` r
dims <- embedding(sunspot.year, delay = 3)
dims
#>  unit dimension   E1
#>     1         7 0.97
plot(dims)
```
