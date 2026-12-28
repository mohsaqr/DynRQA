# Bootstrap confidence intervals for the measures of one recurrence plot

A bootstrap of the line structures describes the stability of the line
measures of a single recurrence plot. The method resamples the lines of
the plot and recomputes the measures from each resample (Schinkel et al.
2009; first proposed by Marwan et al. 2008). Marwan (2011) names this
resampling of line structures as one way to obtain confidence intervals
and advises against deriving them by shuffling the data.

`bootstrapped()` applies the method to each unit of a result. The plot
is reduced to two lists, the lengths of its diagonal lines and the
lengths of its vertical lines, in which single recurrent points count as
lines of length 1. Each list is drawn again with replacement, with as
many lines as it holds. The result provides the observed value of each
measure, together with the percentile interval of `iter` resamples.

For a test against a null hypothesis, use
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md).

`bootstrap_rqa()` is the same function under its full name.

## Usage

``` r
bootstrapped(
  x,
  measures = c("DET", "L", "LAM", "TT"),
  iter = 1000L,
  ci = 0.95,
  seed = NULL,
  digits = 2L
)

bootstrap_rqa(
  x,
  measures = c("DET", "L", "LAM", "TT"),
  iter = 1000L,
  ci = 0.95,
  seed = NULL,
  digits = 2L
)

# S3 method for class 'dynrqa_bootstrap'
plot(x, measure = NULL, digits = 2L, ...)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `bootstrapped()` returned.

- measures:

  Names of the measures to bootstrap, each given once, from `"DET"`,
  `"L"`, `"ENTR"`, `"LAM"`, `"TT"` and `"VENTR"`. Default `DET`, `L`,
  `LAM` and `TT`, the four of Schinkel et al. (2009).

- iter:

  Number of bootstrap resamples; a positive integer. Default 1000.

- ci:

  Confidence level of the intervals; between 0 and 1. Default 0.95.

- seed:

  Optional. Seed for the resamples; a single number. The random number
  state of the caller is restored afterwards.

- digits:

  Number of decimals in the returned table. Default 2.

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  measure to draw. `NULL` (default) draws the first measure of the
  table.

- ...:

  Not used.

## Value

A data frame of class `dynrqa_table`, one row per unit and measure, with
the unit columns of the result and

- `measure`:

  character: the measure.

- `observed`:

  numeric: its value in the fit. `DET` and `LAM` are percentages, as in
  [`summary()`](https://rdrr.io/r/base/summary.html).

- `lower`, `upper`:

  numeric: the bounds of the percentile interval at level `ci`. They are
  `NA` when no resample defines the measure, as for a plot without
  recurrent points.

- `resamples`:

  integer: the number of resamples in which the measure was defined. A
  resample without a line that reaches the minimum length has no `L`,
  `TT` or entropy and is left out.

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
observed value of one measure with its interval, one row per unit, and
returns `NULL` invisibly.

## Details

The intervals describe the stability of a measure given the lines of the
plot. A line is treated as one independent observation. In the plot of
one series against itself, every diagonal line appears twice, once in
each triangle, and neighbouring lines are dependent. The intervals are
therefore a lower bound on the uncertainty, as in the reference. They do
not include the uncertainty of the embedding or of the radius.

The entropies are plug-in estimates. They are biased downwards in a
resample, because a resample holds at most the lengths of the plot.
Their intervals are correspondingly low and are offered with that
caveat.

## Available measures

The method applies to measures that are a function of a list of line
lengths. These are `DET`, `L` and `ENTR` from the diagonal list, and
`LAM`, `TT` and `VENTR` from the vertical list. `RR` is not a property
of the lines. `maxL`, `maxV` and `DIV` are extremes. The bootstrap is
not consistent for extremes (Bickel & Freedman 1981), and a resample
cannot exceed the observed value. These four measures are unavailable.

## The line of identity

Without a Theiler window, which is the default of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), the plot of
a series against itself keeps its main diagonal as one diagonal line of
the length of the series. A resample contains that line zero, one, two
or more times, and each copy adds the whole series length to `DET` and
`L`. Their intervals then largely reflect how often that one line was
drawn. The reference program requires a Theiler window, and a fit with a
window of 1 or more is recommended before bootstrapping.
`bootstrapped()` uses the fit as it is and gives a warning.
Cross-recurrence plots have no line of identity and are unaffected.

## Agreement with the reference program

The measures are recomputed as in rqaci, the reference program of
Schinkel et al. (2009). The share measures divide by the points of the
resample. `DET` is the number of points on drawn diagonal lines that
reach the minimum length, divided by the number of points on all drawn
diagonal lines. `LAM` is the same for the vertical list. `L` and `TT`
are the mean length of the drawn lines that reach the minimum. The
minimum line lengths and the Theiler window are those of the fit.

Two conventions differ from rqaci. The percentile rule is that of the
`boot.ci()` function of the boot package (Davison & Hinkley 1997), which
is used throughout this package, whereas rqaci uses the `prctile`
function of MATLAB. The two bounds differ by less than the gap between
two neighbouring resampled values. A resample in which a measure is
undefined is omitted here, and `resamples` reports the number that
remain, whereas rqaci keeps it and returns no upper bound.

## Conditions

- `dynrqa_bad_measure`:

  `measures` names a measure that is not a function of the line lengths,
  or names one twice.

- `dynrqa_bad_input`:

  Any other invalid argument.

- `dynrqa_line_of_identity`:

  This warning is given when the result was fitted without a Theiler
  window and is not a cross-recurrence result.

## References

Bickel, P. J., & Freedman, D. A. (1981). Some asymptotic theory for the
bootstrap. *The Annals of Statistics, 9*(6), 1196-1217.
[doi:10.1214/aos/1176345637](https://doi.org/10.1214/aos/1176345637)

Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
application*. Cambridge University Press.
[doi:10.1017/CBO9780511802843](https://doi.org/10.1017/CBO9780511802843)

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.
[doi:10.1142/S0218127411029008](https://doi.org/10.1142/S0218127411029008)

Marwan, N., Schinkel, S., & Kurths, J. (2008). Significance for a
recurrence based transition analysis. *Proceedings of the International
Symposium on Nonlinear Theory and its Applications (NOLTA2008)*,
Budapest, 412-415.

Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
bounds of recurrence-based complexity measures. *Physics Letters A,
373*(26), 2245-2250.\
[doi:10.1016/j.physleta.2009.04.045](https://doi.org/10.1016/j.physleta.2009.04.045)

## See also

[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
for the lists that are resampled.
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
for a test against surrogate data.
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
for groups of units.

## Examples

``` r
sun <- rqa(sunspot.year,
  target_rr = 5, normalize = "zscore", theiler = 1
)
bootstrapped(sun, iter = 200, seed = 1)
#>  unit measure observed lower upper resamples
#>     1     DET    21.76 20.09 23.62       200
#>     1       L     2.25  2.20  2.30       200
#>     1     LAM    22.34 20.76 24.15       200
#>     1      TT     2.20  2.16  2.25       200
bootstrapped(sun, measures = c("ENTR", "VENTR"), iter = 200, seed = 1)
#>  unit measure observed lower upper resamples
#>     1    ENTR     0.62  0.53  0.70       200
#>     1   VENTR     0.54  0.45  0.61       200
```
