# Radius of each variable of a joint recurrence analysis

In joint recurrence quantification analysis each variable has its own
recurrence plot and its own radius (Romano et al. 2004). The radius is
given by the user or chosen so that the plot of the variable reaches a
target recurrence rate. `joint_radii()` lists these radii for the units
of a result of
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md), with
full precision.

## Usage

``` r
joint_radii(x, unit = NULL, digits = 2L)
```

## Arguments

- x:

  A result of
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) on
  continuous data.

- unit:

  Optional. Unit labels from the `unit` column of
  [`summary()`](https://rdrr.io/r/base/summary.html), or row numbers.
  Default `NULL`, every unit.

- digits:

  The number of decimals shown when the table is printed. The values are
  stored unrounded. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per unit and variable, in
the order of the units and of the variables, with the columns

- `unit`:

  character: the label of the unit.

- `variable`:

  character: the label of the variable, its column name or else its
  column number, as in the `members` column of
  [`summary()`](https://rdrr.io/r/base/summary.html).

- `radius`:

  numeric: the radius of the variable, in the distances after `rescale`.

- `scale`:

  numeric: the number the distances of the variable were divided by
  (`rescale`); 1 without rescaling.

- `target_rr`:

  numeric: the recurrence rate in percent the radius was chosen to
  reach. Present only when the fit used `target_rr`.

## Conditions

- `dynrqa_not_joint`:

  `x` is not a result of
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md), or
  its data are categorical, so that recurrence is exact matching and has
  no radius.

- `dynrqa_unknown_unit`:

  A unit does not exist.

## References

Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004).
Multivariate recurrence plots. *Physics Letters A, 330*(3-4), 214-223.
[doi:10.1016/j.physleta.2004.07.066](https://doi.org/10.1016/j.physleta.2004.07.066)

## See also

[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) for the
analysis.

## Examples

``` r
markets <- joint(EuStockMarkets, target_rr = 5, normalize = "zscore")
joint_radii(markets)
#>  unit variable radius scale target_rr
#>     1      DAX   0.04  1.00      5.00
#>     1      SMI   0.04  1.00      5.00
#>     1      CAC   0.04  1.00      5.00
#>     1     FTSE   0.06  1.00      5.00

fixed <- joint(EuStockMarkets, radius = c(50, 40, 30, 20))
joint_radii(fixed, digits = 0)
#>  unit variable radius scale
#>     1      DAX     50     1
#>     1      SMI     40     1
#>     1      CAC     30     1
#>     1     FTSE     20     1
```
