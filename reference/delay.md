# Choose the embedding delay by mutual information or autocorrelation

A time-delay embedding reconstructs the state of a system from one
observed series by combining values that lie a fixed delay apart. The
delay is chosen so that successive coordinates carry new information.
Fraser and Swinney (1986) proposed the first local minimum of the
average mutual information (AMI) between the series and itself shifted
in time. A simpler rule takes the first lag at which the autocorrelation
has decayed to zero or to 1/e (Kantz & Schreiber 2004).

`delay()` computes the AMI or the autocorrelation of every sequence at
the lags 0 to `lag_max` and returns the delay indicated by the rule. The
result provides the delay for each sequence, together with the curve
from which it was read.

The delay is used as `delay` in
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md). The
autocorrelation describes linear dependence and applies to continuous
data, whereas the AMI also covers nonlinear dependence and categorical
data.

`estimate_delay()` is the same function under its full name.

## Usage

``` r
delay(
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
  lag_max = 20L,
  bins = 16L,
  method = c("ami", "acf"),
  crossing = 0
)

estimate_delay(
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
  lag_max = 20L,
  bins = 16L,
  method = c("ami", "acf"),
  crossing = 0
)

# S3 method for class 'dynrqa_delay'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_delay'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_delay'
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

- type:

  Type of the data: `"auto"` (default), `"categorical"` or
  `"continuous"`. With `"auto"`, numeric input is treated as continuous
  and other input as categorical.

- lag_max:

  Largest lag; a positive integer. Default 20.

- bins:

  Number of bins of equal width for continuous data; an integer of 2 or
  more. Default 16.

- method:

  `"ami"` (default) for the first minimum of the average mutual
  information, or `"acf"` for the autocorrelation rule.

- crossing:

  For `method = "acf"`: the level to which the autocorrelation falls; a
  number below 1. Default 0.

- x, object:

  A `dynrqa_delay` result.

- digits:

  Number of decimals shown. Default 2.

- ...:

  Not used.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  sequence to draw, given as a label from the `unit` column or as its
  row number. Default: the first.

## Value

An object of class `dynrqa_delay`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per sequence, with the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow where they apply.

- `delay`:

  integer: the chosen delay. It is `NA` when the rule finds no delay up
  to `lag_max`.

- `ami` or `acf`:

  numeric: the AMI in nats or the autocorrelation at that delay, named
  after the method.

[`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)
and
[`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)
return the curve at every lag.
[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the curve
of one sequence against the lag and marks the chosen delay when there is
one. It returns `NULL` invisibly.

## Details

A delay is a guide for the embedding. A clear minimum of the AMI, or a
clear crossing of the autocorrelation, indicates a lag at which values
have become largely independent. A curve that keeps falling up to
`lag_max` gives no delay, and the result is then `NA` with a warning.

## Average mutual information

Continuous values are cut into `bins` bins of equal width over their
range, and categorical states serve as their own bins. At each lag the
pairs of a value and the value `lag` steps later are counted. Let
\\(p\_{ij}\\) be the joint distribution of these pairs, \\(p_i\\) the
distribution of their first values and \\(q_j\\) that of their second
values. The AMI is the empirical mutual information \$\$\sum\_{i,j}
p\_{ij} \log \frac{p\_{ij}}{p_i q_j}\$\$ with the natural logarithm
(Fraser & Swinney 1986). It is never negative, and it is 0 when the
values at one end of the pairs are all in one bin. The tseriesChaos and
nonlinearTseries packages use one marginal for both ends (a stationary
approximation); the two agree when the first and last `lag` values of
the series have the same distribution, and differ slightly otherwise.
The delay is the first lag at which the AMI stops decreasing, as in the
`timeLag()` function of nonlinearTseries. A pair with a missing value is
not an observation: the joint distribution and both marginals are
computed from the same complete pairs.

## Autocorrelation

With `method = "acf"`, the delay is the first lag at which the
autocorrelation is at or below `crossing`. The default gives the first
zero of the autocorrelation, and `crossing = exp(-1)` gives its decay to
1/e. The autocorrelation is computed by
[`stats::acf()`](https://rdrr.io/r/stats/acf.html). The rule agrees with
`timeLag()` in nonlinearTseries and, for the first zero, with the
`"ac_zero"` method of DelayEmbeddings.jl.

## Conditions

- `dynrqa_not_univariate`:

  A sequence has several variables.

- `dynrqa_constant_series`:

  A continuous sequence is constant.

- `dynrqa_bad_input`:

  The autocorrelation rule is asked for data that are not numeric, or
  another argument is invalid.

- `dynrqa_no_minimum`:

  This warning reports how many sequences have no delay.

The conditions for reading the data are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
strange attractors from mutual information. *Physical Review A, 33*(2),
1134-1140.
[doi:10.1103/PhysRevA.33.1134](https://doi.org/10.1103/PhysRevA.33.1134)

Kantz, H., & Schreiber, T. (2004). *Nonlinear time series analysis* (2nd
ed.). Cambridge University Press.
[doi:10.1017/CBO9780511755798](https://doi.org/10.1017/CBO9780511755798)

## See also

[`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)
and
[`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)
for the curves.
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
and
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
for the embedding dimension.
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) for
the radius.

## Examples

``` r
lag <- delay(sunspot.year, lag_max = 15)
lag
#>  unit delay  ami
#>     1     3 0.33
plot(lag)
```
