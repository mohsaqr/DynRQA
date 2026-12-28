# Sensitivity of RQA measures to their settings

A sensitivity analysis examines how far a recurrence result depends on
the settings chosen by the analyst. The radius, the embedding, the
minimum line lengths and the Theiler window all influence the measures,
and a conclusion is better supported when it holds across a range of
plausible values (Marwan et al. 2007; Wallot 2017).

`varied()` repeats the analysis of a result over a grid of alternative
settings. The grid contains every combination of the values given for
the radius or the target recurrence rate, the embedding, the minimum
line lengths and the Theiler window. The result provides the measures of
every unit under each combination.

The data and the remaining settings are those of the fit. For change
along a sequence under fixed settings, use
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md).

`sensitivity_rqa()` is the same function under its full name.

## Usage

``` r
varied(
  x,
  radius = NULL,
  target_rr = NULL,
  embed = NULL,
  delay = NULL,
  min_diag = NULL,
  min_vert = NULL,
  theiler = NULL
)

sensitivity_rqa(
  x,
  radius = NULL,
  target_rr = NULL,
  embed = NULL,
  delay = NULL,
  min_diag = NULL,
  min_vert = NULL,
  theiler = NULL
)

# S3 method for class 'dynrqa_sensitivity'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_sensitivity'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_sensitivity'
plot(x, measure = "DET", log = FALSE, ...)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). For
  the methods: a `dynrqa_sensitivity` result.

- radius, target_rr:

  Optional. Vectors of the values to try, for continuous data. One of
  the two can be varied. Default `NULL`, the value used in `x`.

- embed, delay, min_diag, min_vert, theiler:

  Optional. Vectors of the values to try. Default `NULL`, the value used
  in `x`. At least one setting is varied.

- digits:

  Number of decimals shown. Default 2.

- ...:

  Not used.

- object:

  A `dynrqa_sensitivity` result.

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  measure to draw. Default `"DET"`.

- log:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): draw the
  logarithm to base 10 of the setting and of the measure (default
  `FALSE`). On these axes Webber and Zbilut (2005) look for the first
  minimum of the determinism over the radius. Values of 0 have no
  logarithm and are left out.

## Value

An object of class `dynrqa_sensitivity`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per setting and unit, with the columns

- `setting`:

  integer: the number of the combination of settings.

- the varied settings:

  one column for each argument that was given, named after it, with the
  value used in that setting.

- the unit columns:

  `unit` and the other columns that describe the unit, as in the result.

- the measures:

  the thirteen measures of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), from `RR`
  to `VENTR`.

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the mean
of a measure over the units against the first varied setting. It draws
one labelled line per value of a second varied setting, or one per group
when a single setting is varied. It returns `NULL` invisibly.

## Details

The type of the data, the normalization, the rescaling and the metric
are taken from the fit. Varying `radius` fixes the radius at each value
given. Varying `target_rr` determines the radius of each unit for each
recurrence rate given. When neither is varied, a result fitted with
`target_rr` has the radius of each unit determined again in every
setting, and a result fitted with `radius` keeps that radius. For a
joint result, a value of `radius` applies to every variable, and with a
target the radius of each variable is determined again whenever the
Theiler window changes. Each row equals a fresh fit with its settings.

## Conditions

- `dynrqa_bad_input`:

  `x` is not an RQA result, no setting is given, the radius and the
  target recurrence rate are both given, either is given for categorical
  data, or a grid vector holds a value that is not valid for its setting
  (e.g. `embed = 1.9`, a negative `theiler`, a missing value). Every
  value is checked before the grid is built.

- `dynrqa_too_short`:

  A sequence is too short for an embedding in the grid.

A value that is not valid raises the conditions of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

Wallot, S. (2017). Recurrence quantification analysis of processes and
products of discourse: A tutorial in R. *Discourse Processes, 54*(5-6),
382-405.
[doi:10.1080/0163853X.2017.1297921](https://doi.org/10.1080/0163853X.2017.1297921)

Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification
analysis of nonlinear dynamical systems. In M. A. Riley & G. C. Van
Orden (Eds.), *Tutorials in contemporary nonlinear methods for the
behavioral sciences* (pp. 26-94). National Science Foundation.

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
settings.
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) and
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) to
choose them.
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
for change along the sequence.

## Examples

``` r
sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
grid <- varied(sun,
  radius = c(0.2, 0.3, 0.4, 0.5),
  min_diag = c(2, 3)
)
grid
#>  setting radius min_diag unit    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR
#>        1   0.20        2    1  4.11 64.47    719  288 3.05 1.11  0.62 32.38 2.41    6 15.70   0  0.83
#>        2   0.30        2    1  7.46 74.71   1465  288 3.15 1.35  0.56 49.05 2.63    7 10.02   0  1.07
#>        3   0.40        2    1 11.01 80.39   2201  288 3.33 1.51  0.61 64.07 2.75    8  7.30   0  1.17
#>        4   0.50        2    1 14.85 83.51   2851  288 3.61 1.68  0.59 75.75 2.87    9  5.63   0  1.28
#>        5   0.20        3    1  4.11 38.99    285  288 4.66 1.10  0.68 32.38 2.41    6  9.49   0  0.83
#>        6   0.30        3    1  7.46 51.49    747  288 4.26 1.29  0.56 49.05 2.63    7  6.91   0  1.07
#>        7   0.40        3    1 11.01 59.79   1261  288 4.33 1.45  0.60 64.07 2.75    8  5.43   0  1.17
#>        8   0.50        3    1 14.85 64.97   1709  288 4.68 1.67  0.60 75.75 2.87    9  4.38   0  1.28
plot(grid, measure = "DET")
```
