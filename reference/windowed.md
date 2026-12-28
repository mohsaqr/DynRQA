# RQA measures in sliding windows

Windowed recurrence quantification analysis describes how the dynamics
of a sequence change over its course. The measures are computed within
windows that move along the sequence, so that shifts in recurrence,
determinism or laminarity can be located in time (Webber & Zbilut 2005).

`windowed()` recomputes the measures of a result within windows of
`window` consecutive positions, moved forward by `step` positions, with
the settings of the fit. The result provides the thirteen measures of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for every
window of every unit.

The analysis applies to results of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) and
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). For diagonal
recurrence profiles within windows, use
[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md).

`window_rqa()` is the same function under its full name.

## Usage

``` r
windowed(x, window = 50L, step = NULL)

window_rqa(x, window = 50L, step = NULL)

# S3 method for class 'dynrqa_window'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_window'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_window'
plot(
  x,
  measure = "DET",
  unit = NULL,
  interval = FALSE,
  iter = 1000L,
  ci = 0.95,
  seed = NULL,
  digits = 2L,
  ...
)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) or
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). The methods
  take the result of this function.

- window:

  Window length in positions; an integer of 2 or more. Default 50.

- step:

  Distance between window starts; a positive integer. Default: a fifth
  of `window`, rounded down, and at least 1.

- digits:

  Number of decimals shown. Default 2.

- ...:

  Not used.

- object:

  A `dynrqa_window` result.

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  measure to draw. Default `"DET"`.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  units to draw, as labels from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html) or as their
  positions among the units that have a window. Default: all.

- interval:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): `TRUE`
  adds a bootstrap interval of the measure around the line of one unit,
  and a dashed line at the value of the whole series. Default `FALSE`.
  The lines of each window are resampled as
  [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
  resamples the lines of a plot, so the interval is defined for `DET`,
  `L`, `ENTR`, `LAM`, `TT` and `VENTR`. It shows how much a window's
  value can vary from the sampling of its lines alone; it is not a test
  between windows, which overlap.

- iter:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html) with
  `interval = TRUE`: the number of resamples of each window; a positive
  integer. Default 1000.

- ci:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html) with
  `interval = TRUE`: the level of the percentile interval, between 0
  and 1. Default 0.95.

- seed:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html) with
  `interval = TRUE`: optional seed of the resamples; a single number.
  The random number stream of the session is left as it was.

## Value

An object of class `dynrqa_window`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per unit and window, with the columns

- the unit columns:

  `unit` and the other columns that describe the unit, as in the result.

- `window`:

  integer: the number of the window within the unit.

- `start`, `end`:

  integer: the first and the last position of the window.

- the measures:

  the thirteen measures of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), from `RR`
  to `VENTR`, computed inside the window.

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
measure against the window centre, with one line per unit, named at its
end. With more than eight units it draws grey lines and their mean. With
`interval = TRUE` it draws one unit with its bootstrap interval. It
returns `NULL` invisibly.

## Details

Positions refer to the series after embedding, and without embedding
they are the original positions. The windows start at position 1 and
then at every `step` positions, as long as a full window fits. Positions
after the last full window belong to no window. For cross-recurrence
results a window covers the same positions of both sequences, over the
positions that both sequences have.

Each window uses the radius of its unit, also when the fit determined it
with `target_rr`, and the normalization of the whole series. `rescale`
is applied within each window. A window holds fewer points than the
whole sequence, so that its measures are less stable and depend on the
window length.

## Windows without a scale

With rescaling by the mean or the maximum, a window whose distances are
all zero or missing cannot be rescaled. Its measures are `NA`, and a
warning reports the number of such windows.

## Conditions

- `dynrqa_bad_input`:

  `x` is a joint result, or is not an RQA result.

- `dynrqa_window_too_long`:

  This error is raised when every unit is shorter than the window. A
  warning of the same class names the units that are too short when
  other units have a window. These units have no row.

- `dynrqa_constant_series`:

  This warning is described under *Windows without a scale*.

## References

Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification
analysis of nonlinear dynamical systems. In M. A. Riley & G. C. Van
Orden (Eds.), *Tutorials in contemporary nonlinear methods for the
behavioral sciences* (pp. 26-94). National Science Foundation.

## See also

[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
for diagonal profiles in sliding windows.
[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
for the drift of the whole plot.
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md),
which averages the windows of each unit.

## Examples

``` r
sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
trend <- windowed(sun, window = 60, step = 10)
trend
#>  unit window start end    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>     1      1     1  60 10.39 74.33     71   60 3.92 1.43  0.80 55.35 2.44    6  7.15 0.02  0.80
#>     1      2    11  70  7.94 76.22     55   60 3.96 1.32  0.82 38.81 2.31    4  9.59 0.02  0.69
#>     1      3    21  80  7.06 78.74     55   60 3.64 1.08  0.67 32.68 2.13    3 11.16 0.02  0.38
#>     1      4    31  90  6.39 74.78     41   60 4.20 1.24  0.69 26.09 2.07    3 11.71 0.02  0.25
#>     1      5    41 100  7.17 75.97     49   60 4.00 1.24  0.69 37.60 2.31    5 10.60 0.02  0.70
#>     1      6    51 110  8.11 76.03     57   60 3.89 1.26  0.71 46.58 2.57    5  9.37 0.02  0.99
#>     1      7    61 120  8.83 77.99     65   60 3.82 1.23  0.76 50.63 2.93    7  8.83 0.02  1.30
#>     1      8    71 130 10.44 77.66     69   60 4.23 1.53  0.79 67.02 3.15    7  7.44 0.02  1.44
#>     1      9    81 140 10.94 76.14     73   60 4.11 1.54  0.79 67.26 3.12    7  6.96 0.02  1.42
#>     1     10    91 150 11.50 78.26     83   60 3.90 1.46  0.75 67.15 3.09    7  6.81 0.02  1.41
#> # ... 13 more rows: summary() returns them all.
plot(trend, measure = "DET")
```
