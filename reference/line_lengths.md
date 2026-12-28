# Line-length distribution of an RQA result

The line measures of recurrence quantification analysis summarize two
distributions: the lengths of the diagonal lines and the lengths of the
vertical lines of the recurrence plot (Marwan et al. 2007). The
distributions show what a single measure condenses, such as whether a
mean line length reflects many short lines or a few long ones.

`line_lengths()` returns both distributions for the units of a result,
tabulated by length. Runs shorter than the minimum line length are
included and flagged, so that the table gives the full distribution
behind `DET`, `L`, `ENTR`, `LAM` and `TT`.

## Usage

``` r
line_lengths(x, unit = NULL, type = c("all", "diagonal", "vertical"))
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md).

- unit:

  Optional. Unit labels from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html), or row numbers.
  Default `NULL`, every unit.

- type:

  `"all"` (default), `"diagonal"` or `"vertical"`.

## Value

A data frame of class `dynrqa_table`, one row per unit, line type and
length that occurs, with the columns

- `unit`:

  character: the label of the unit.

- `type`:

  character: `"diagonal"` or `"vertical"`.

- `length`:

  integer: the length of the run, from 1.

- `count`:

  integer: the number of runs of that length.

- `counted`:

  logical: whether the length reaches the minimum line length and so
  enters the line measures.

A unit without a recurrent point has no row.

## Conditions

- `dynrqa_unknown_unit`:

  A unit does not exist.

## References

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
measures.
[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
for the white vertical lines.
[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md),
which resamples these lists.

## Examples

``` r
fit <- rqa(c("a", "b", "a", "b", "a", "c", "a", "b"))
line_lengths(fit)
#>  unit     type length count counted
#>     1 diagonal      1     4   FALSE
#>     1 diagonal      2     4    TRUE
#>     1 diagonal      3     2    TRUE
#>     1 diagonal      8     1    TRUE
#>     1 vertical      1    26   FALSE
line_lengths(fit, type = "diagonal")
#>  unit     type length count counted
#>     1 diagonal      1     4   FALSE
#>     1 diagonal      2     4    TRUE
#>     1 diagonal      3     2    TRUE
#>     1 diagonal      8     1    TRUE
```
