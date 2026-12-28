# Anisotropy: horizontal against vertical line structures

Anisotropy describes an asymmetry between the two sequences of a
cross-recurrence plot. A vertical line is a run of consecutive positions
of `y` that all recur with one position of `x`, which indicates that `y`
stays in a state that `x` passes through. A horizontal line represents
the reverse. When one sequence dwells in the shared states longer than
the other, the horizontal and vertical line structures differ, and the
plot is anisotropic (Cox et al. 2016).

`anisotropy()` compares the two line structures of every pair of a
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) result.
The result provides five ratios, each contrasting a measure of the
horizontal lines with the same measure of the vertical lines.

## Usage

``` r
anisotropy(x, digits = 2L)

# S3 method for class 'dynrqa_anisotropy'
plot(x, measure = "LAM", top = 20L, digits = 2L, ...)
```

## Arguments

- x:

  A result of
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `anisotropy()` returned.

- digits:

  Number of decimals in the returned table. Default 2.

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  measure whose anisotropy is drawn, one of `"LAM"` (default),
  `"points"`, `"TT"`, `"maxV"` and `"VENTR"`.

- top:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  number of pairs to draw, those with the largest absolute anisotropy.
  Default 20.

- ...:

  Not used.

## Value

A data frame of class `dynrqa_table`, one row per pair, with the unit
columns of the result and five ratios. The name that casnet gives each
ratio is added in parentheses.

- `points_anisotropy`:

  numeric: the ratio of the number of recurrent points on lines
  (`Nlines_ani`).

- `LAM_anisotropy`:

  numeric: the ratio of laminarity (`LAM_ani`).

- `TT_anisotropy`:

  numeric: the ratio of the mean line length (`MEAN_ani`).

- `maxV_anisotropy`:

  numeric: the ratio of the longest line (`MAX_ani`).

- `VENTR_anisotropy`:

  numeric: the ratio of the entropy of the line lengths (`ENT_ani`).

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
anisotropy of one measure for each pair, from -1 to 1, and returns
`NULL` invisibly.

## Details

Each ratio is \$\$\frac{H - V}{H + V},\$\$ where \\(V\\) is a measure of
the vertical lines of the plot of `x` against `y`, and \\(H\\) is the
same measure of the horizontal lines. The vertical measures are the
`LAM`, `TT`, `maxV` and `VENTR` of
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
together with the number of recurrent points on vertical lines. The
horizontal lines are the vertical lines of the plot with `x` and `y`
exchanged. Lines are counted from the `min_vert` of the analysis on both
sides.

A ratio ranges from -1 to 1. It is 0 when the two structures are equal.
It is positive when the horizontal lines dominate, which indicates that
`x` stays while `y` passes. It is negative when the vertical lines
dominate, which indicates that `y` stays while `x` passes.

The plot of one sequence against itself is symmetric, so that its
horizontal and vertical lines coincide and every ratio is 0. Such
results are refused.

## Undefined ratios

A side on which a measure is undefined enters as 0, as in casnet. A
ratio is `NA` when \\(H + V\\) is 0. For the first four ratios this
occurs when neither side has a line, and these ratios are 1 or -1 when
one side alone has a line. The entropy ratio is `NA` more often. The
entropy is also 0 on a side whose lines all have one length, so that the
ratio is `NA` whenever both sides have zero entropy, with or without
lines.

## Agreement with casnet

The five ratios are those that the `rp_measures()` function of the
casnet package returns with `anisotropyHV = TRUE`. casnet arranges the
plot the other way round, with its first series along the rows. For a
result with the sequences `x` and `y`, the ratios equal those of casnet
for `rp(y1 = y, y2 = x)`. They have the opposite sign of those for
`rp(y1 = x, y2 = y)`.

## Conditions

- `dynrqa_bad_input`:

  `x` is not a result of
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md).

## References

Cox, R. F. A., van der Steen, S., Guevara, M., de Jonge-Hoekstra, L., &
van Dijk, M. (2016). Chromatic and anisotropic cross-recurrence
quantification analysis of interpersonal behavior. In C. L. Webber, C.
Ioana, & N. Marwan (Eds.), *Recurrence plots and their quantifications:
Expanding horizons* (pp. 209-225). Springer.
[doi:10.1007/978-3-319-29922-8_11](https://doi.org/10.1007/978-3-319-29922-8_11)

## See also

[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
for lead and lag within a pair.
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) for the
vertical measures of each pair.

## Examples

``` r
x <- c("a", "a", "a", "b", "c", "a", "a", "b", "b", "c")
y <- c("a", "b", "c", "c", "c", "a", "b", "c", "c", "a")
pair <- cross(x, y = y)
anisotropy(pair)
#>   unit x y points_anisotropy LAM_anisotropy TT_anisotropy maxV_anisotropy VENTR_anisotropy
#>  x ~ y x y              0.31           0.31         -0.03               0            -0.02
```
