# Choose the recurrence threshold for a target recurrence rate

The radius of a continuous recurrence plot is the distance within which
two points are treated as recurrent, and the recurrence measures depend
on it. Fixing the recurrence rate, and deriving the radius from it,
keeps the measures comparable across sequences and across embedding
dimensions (Marwan 2011; Kraemer et al. 2018).

`radius()` finds, for every continuous sequence, the smallest radius at
which the recurrence rate reaches `target` percent. The result provides
the radius for each sequence, together with the recurrence rate that it
achieves.

The verbs that take `radius` also take `target_rr`, which applies the
same rule to each unit within the call.

`choose_radius()` is the same function under its full name.

## Usage

``` r
radius(
  data,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
  time_threshold = 900,
  target = 5,
  embed = 1L,
  delay = 1L,
  normalize = c("none", "unit", "zscore"),
  rescale = c("none", "mean", "max"),
  metric = c("euclidean", "maximum", "manhattan"),
  theiler = 0L
)

choose_radius(
  data,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
  time_threshold = 900,
  target = 5,
  embed = 1L,
  delay = 1L,
  normalize = c("none", "unit", "zscore"),
  rescale = c("none", "mean", "max"),
  metric = c("euclidean", "maximum", "manhattan"),
  theiler = 0L
)

# S3 method for class 'dynrqa_radius'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_radius'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_radius'
plot(x, unit = NULL, digits = 2L, log = FALSE, ...)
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
  into one sequence per group value. Each resulting sequence is
  normalized separately and receives its own radius.

- time_threshold:

  Gap in seconds that starts a new sequence. Default 900.

- target:

  Target recurrence rate in percent; above 0 and at most 100. Default 5.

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

- theiler:

  Theiler window; an integer of 0 or more. Default 0, which keeps every
  point of the plot.

- x, object:

  A `dynrqa_radius` result.

- digits:

  Number of decimals shown. Default 2.

- ...:

  Not used.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  sequence to draw, given as a label from the `unit` column or as its
  row number. Default: the first.

- log:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): draw the
  logarithm to base 10 of the radius and of the recurrence rate (default
  `FALSE`). See the section on the scaling region. Distances of 0 have
  no logarithm and are left out.

## Value

An object of class `dynrqa_radius`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per sequence, with the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow where they apply.

- `target`:

  numeric: the recurrence rate asked for, in percent.

- `radius`:

  numeric: the smallest radius that reaches it, in the units of the
  distances after normalizing and rescaling.

- `RR`:

  numeric: the recurrence rate achieved at that radius, in percent.

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
recurrence rate of one sequence as a function of the radius and marks
the chosen radius. It returns `NULL` invisibly.

## Details

The radius is an order statistic of the pairwise distances. The
distances are those of the points of the plot that enter the analysis,
which include the line of identity unless a Theiler window excludes it.
The radius is the smallest distance at which the share of all points of
the plot reaches the target, which corresponds to a quantile of type 1
in [`stats::quantile()`](https://rdrr.io/r/stats/quantile.html). Tied
distances can raise the achieved recurrence rate above the target, and
the `RR` column reports the rate achieved.

## Scaling region

Webber and Zbilut (2005) advise a radius within the range in which the
logarithm of the recurrence rate grows linearly with the logarithm of
the radius, at a low recurrence rate, and possibly at the first minimum
of the determinism over the radius. `plot(x, log = TRUE)` draws the
first curve on these axes, and
`plot(varied(fit, radius = ...), log = TRUE)` the second. The range is
read from the plot: the functions do not select it, because the
literature gives no rule for where the linear part begins and ends.

## Conditions

- `dynrqa_bad_input`:

  The data are not continuous. Categorical recurrence is exact matching
  and has no radius.

- `dynrqa_target_unreachable`:

  A Theiler window or missing values leave too few points of the plot to
  reach the target.

The other conditions are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Kraemer, K. H., Donner, R. V., Heitzig, J., & Marwan, N. (2018).
Recurrence threshold selection for obtaining robust recurrence
characteristics in different embedding dimensions. *Chaos, 28*(8),
085720. [doi:10.1063/1.5024914](https://doi.org/10.1063/1.5024914)

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.
[doi:10.1142/S0218127411029008](https://doi.org/10.1142/S0218127411029008)

Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification
analysis of nonlinear dynamical systems. In M. A. Riley & G. C. Van
Orden (Eds.), *Tutorials in contemporary nonlinear methods for the
behavioral sciences* (pp. 26-94). National Science Foundation.

## See also

[`radius_curve()`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md)
for the recurrence rate at every radius.
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), whose
`target_rr` applies the same rule.
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) and
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
for the embedding.

## Examples

``` r
r <- radius(sunspot.year,
  target = 5, embed = 2, delay = 3,
  normalize = "zscore"
)
r
#>  unit target radius   RR
#>     1   5.00   0.35 5.00
plot(r)


# On logarithmic axes, to look for the linear scaling region
plot(r, log = TRUE)


# The same rule inside one call.
rqa(sunspot.year, target_rr = 5, embed = 2, delay = 3, normalize = "zscore")
#>  unit   n radius   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR
#>     1 286   0.35 5.00 58.53    801  286 2.99 1.08  0.47 42.49 2.26    5 11.71   0  0.64
```
