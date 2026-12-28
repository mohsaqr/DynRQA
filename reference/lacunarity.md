# Recurrence lacunarity

Lacunarity describes how unevenly a pattern fills space (Allain &
Cloitre 1991; Plotnick et al. 1996). A pattern whose points are spread
evenly has the same number of points in every box and a low lacunarity,
whereas a pattern with dense regions and wide gaps has a high one.
Applied to a recurrence plot over several box sizes, lacunarity
characterizes the heterogeneity of the recurrences at each time scale,
and it requires no minimum line length (Braun et al. 2021).

`lacunarity()` computes the lacunarity of each recurrence plot of a
result for one or more box sizes. The result provides the lacunarity and
the normalized lacunarity at each box size, together with the number of
boxes on which they are based.

`recurrence_lacunarity()` is the same function under its full name.

## Usage

``` r
lacunarity(x, box = NULL, digits = 2L)

recurrence_lacunarity(x, box = NULL, digits = 2L)

# S3 method for class 'dynrqa_lacunarity'
plot(x, unit = NULL, ...)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `lacunarity()` returned.

- box:

  Optional. Box sizes: positive integers, each given once. By default
  the powers of two from 2 up to one fifth of the shorter side of the
  plot of each unit, so that every size has at least 25 boxes. A plot
  with a side below 20 receives the size 2.

- digits:

  Number of decimals in the returned table. Default 2.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  labels of the units to draw. `NULL` (default) draws every unit of the
  table; with more than eight, the units are drawn in grey with their
  mean in black.

- ...:

  Not used.

## Value

A data frame of class `dynrqa_table`, one row per unit and box size,
with the unit columns of the result and

- `box`:

  integer: the box size.

- `boxes`:

  integer: the number of boxes that fit the plot.

- `lacunarity`:

  numeric: the lacunarity. It is `NA` when the box is larger than the
  plot, so that no box fits. It is also `NA` when the covered part of
  the plot has no recurrent point.

- `normalized`:

  numeric: the normalized lacunarity. It is `NA` in those cases and when
  every covered point is recurrent.

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws
`lacunarity` against the box size, one line per unit, and returns `NULL`
invisibly.

## Details

The plot is divided into square boxes with sides of `box` points, which
do not overlap and start at the first point of the plot. Rows and
columns that remain at the end are not covered. Let \\(c\\) be the
number of recurrent points in a box. Lacunarity is \$\$\Lambda =
\frac{\overline{c^2}}{\bar{c}^2} = 1 +
\frac{\mathrm{var}(c)}{\bar{c}^2}\$\$ with means over the boxes and the
population variance (Braun et al. 2021, Eq. 3). The normalized
lacunarity (their Eq. 4) also uses the lacunarity \\(\Lambda_c\\) of the
complement of the plot, in which recurrent and non-recurrent points are
exchanged. It is \$\$2 - \left( \frac{1}{\Lambda} + \frac{1}{\Lambda_c}
\right).\$\$ The normalized lacunarity is 0 when every box holds the
same number of points, and it increases towards 1. This is the static
box counting of the Python package RECLAC 1.0.0, which this function
reproduces.

The plot is the one described by the analysis in `x`, so that its
radius, embedding and Theiler window apply. A Theiler window makes the
excluded points non-recurrent, and the line of identity belongs to the
plot unless a Theiler window excludes it. A cross-recurrence plot of two
sequences of unequal length is covered by boxes along each side
separately.

## References

Allain, C., & Cloitre, M. (1991). Characterizing the lacunarity of
random and deterministic fractal sets. *Physical Review A, 44*(6),
3552-3558.
[doi:10.1103/PhysRevA.44.3552](https://doi.org/10.1103/PhysRevA.44.3552)

Braun, T., Unni, V. R., Sujith, R. I., Kurths, J., & Marwan, N. (2021).
Detection of dynamical regime transitions with lacunarity as a
multiscale recurrence quantification measure. *Nonlinear Dynamics,
104*(4), 3955-3973.
[doi:10.1007/s11071-021-06457-5](https://doi.org/10.1007/s11071-021-06457-5)

Plotnick, R. E., Gardner, R. H., Hargrove, W. W., Prestegaard, K., &
Perlmutter, M. (1996). Lacunarity analysis: A general technique for the
analysis of spatial patterns. *Physical Review E, 53*(5), 5461-5468.
[doi:10.1103/PhysRevE.53.5461](https://doi.org/10.1103/PhysRevE.53.5461)

## See also

[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
and
[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
for the line structures of the plot.

## Examples

``` r
sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
lacunarity(sun)
#>  unit box boxes lacunarity normalized
#>     1   2 20736       6.57       0.86
#>     1   4  5184       2.83       0.65
#>     1   8  1296       1.49       0.33
#>     1  16   324       1.23       0.18
#>     1  32    81       1.12       0.11
lacunarity(sun, box = c(5, 10, 20))
#>  unit box boxes lacunarity normalized
#>     1   5  3249       2.30       0.57
#>     1  10   784       1.27       0.22
#>     1  20   196       1.12       0.10
```
