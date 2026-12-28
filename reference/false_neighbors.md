# False nearest neighbours by embedding dimension

The false nearest neighbours test examines whether an embedding has
enough dimensions. In an embedding of too few dimensions, points lie
close together because the attractor is projected onto too small a
space. Kennel, Brown and Abarbanel (1992) identify such neighbours by
taking, for each point, the nearest neighbour in \\(d\\) dimensions and
asking whether the two remain close when the next delay coordinate is
added. The percentage of false neighbours decreases as \\(d\\) grows,
and the embedding dimension is read off where the percentage reaches
zero or nearly so.

`false_neighbors()` applies the test to every continuous sequence at the
dimensions 1 to `dim_max`. The result provides the percentage of false
neighbours at each dimension, by each of the two criteria of the test
and by either.

The function reports the percentages and leaves the choice of a
dimension to the analyst. To have a dimension chosen by Cao's method,
which was proposed to avoid the tolerance settings of this test, use
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md).

## Usage

``` r
false_neighbors(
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
  rtol = 10,
  atol = 2,
  digits = 2L
)

# S3 method for class 'dynrqa_fnn'
plot(x, unit = NULL, ...)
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

  Largest dimension evaluated; a positive integer. Default 10.

- rtol:

  Tolerance of the first criterion; a positive number. Default 10.

- atol:

  Tolerance of the second criterion; a positive number. Default 2.

- digits:

  Number of decimals in the returned table. Default 2.

- x:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  table that `false_neighbors()` returned.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the unit to draw. `NULL` (default) draws the first unit of
  the table.

- ...:

  Not used.

## Value

A data frame of class `dynrqa_table`, one row per sequence and
dimension, with the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow where they apply.

- `dimension`:

  integer: the dimension, from 1 to `dim_max`.

- `neighbors`:

  integer: the number of points tested.

- `distance`:

  numeric: the percentage of false neighbours by the first test.

- `size`:

  numeric: the percentage by the second test.

- `fnn`:

  numeric: the percentage by either test.

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
percentage of false nearest neighbours of one unit against the dimension
and returns `NULL` invisibly.

## Details

The nearest neighbour is found by Euclidean distance. It is false when
either of two criteria is met:

- the added coordinate separates the two points by more than `rtol`
  times their distance in \\(d\\) dimensions (Kennel et al. 1992, Eq.
  4);

- their distance in \\(d + 1\\) dimensions exceeds `atol` times the
  standard deviation of the series (their Eq. 5).

The position of a point is excluded from its own neighbours, as is a
point at distance zero, for which the first ratio is undefined. A point
with no other neighbour is not tested, and a dimension in which no point
can be tested has `NA` percentages.

The standard deviation divides by \\(n\\). This follows nolitsa and
DelayEmbeddings.jl, with which the function agrees when they use no
Theiler window. Both criteria are unchanged by rescaling the series, and
the series is standardized before the distances are computed.

## Conditions

- `dynrqa_bad_input`:

  The data are not continuous, or hold a missing or infinite value.

- `dynrqa_not_univariate`:

  A sequence has several variables.

- `dynrqa_too_short`:

  A sequence has too few points for `dim_max` at this delay.

- `dynrqa_constant_series`:

  A sequence is constant.

The conditions for reading the data are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
embedding dimension for phase-space reconstruction using a geometrical
construction. *Physical Review A, 45*(6), 3403-3411.
[doi:10.1103/PhysRevA.45.3403](https://doi.org/10.1103/PhysRevA.45.3403)

## See also

[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
to choose a dimension by Cao's method.
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) for the
delay.

## Examples

``` r
false_neighbors(sunspot.year, delay = 3, dim_max = 6)
#>  unit dimension neighbors distance  size   fnn
#>     1         1       286    90.21 17.13 90.21
#>     1         2       283    38.16  9.54 38.16
#>     1         3       280     8.57  5.00  9.64
#>     1         4       277     2.89  6.14  6.86
#>     1         5       274     0.73  6.57  6.57
#>     1         6       271        0  8.12  8.12
```
