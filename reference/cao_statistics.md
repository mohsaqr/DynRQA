# Cao's statistics by dimension

Cao's (1997) method determines the embedding dimension from four
statistics computed at every dimension: \\(E\\), \\(E^\*\\), \\(E1\\)
and \\(E2\\). Their course over the dimensions indicates how clearly
\\(E1\\) saturates and whether \\(E2\\) departs from 1. The statistics
are defined on the page of
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md).

`cao_statistics()` returns them for the sequences of an
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
result, with one row per sequence and dimension.

## Usage

``` r
cao_statistics(x, unit = NULL, digits = 2L)
```

## Arguments

- x:

  A `dynrqa_embedding` result.

- unit:

  Optional. Unit labels or row numbers. Default `NULL`, every sequence.

- digits:

  Number of decimals in the returned table. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per sequence and
dimension, with the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow where they apply.

- `dimension`:

  integer: the dimension, from 1 to `dim_max`.

- `E`, `E_star`:

  numeric: \\(E(d)\\) and \\(E^\*(d)\\).

- `E1`, `E2`:

  numeric: the ratios to the next dimension. They are `NA` at the
  largest dimension.

## Conditions

- `dynrqa_unknown_unit`:

  A unit does not exist.

## References

Cao, L. (1997). Practical method for determining the minimum embedding
dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.
[doi:10.1016/S0167-2789(97)00118-8](https://doi.org/10.1016/S0167-2789%2897%2900118-8)

## See also

[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
for the definitions and the chosen dimension.

## Examples

``` r
dims <- embedding(sunspot.year, delay = 3)
cao_statistics(dims)
#>  unit dimension      E E_star   E1   E2
#>     1         1 216.83   0.99 0.11 0.82
#>     1         2  24.74   0.81 0.19 0.76
#>     1         3   4.65   0.61 0.60 0.96
#>     1         4   2.77   0.59 0.80 1.06
#>     1         5   2.22   0.63 0.81 1.00
#>     1         6   1.80   0.62 0.91 1.03
#>     1         7   1.63   0.64 0.97 1.07
#>     1         8   1.58   0.69 0.91 0.93
#>     1         9   1.43   0.64 0.96 1.02
#>     1        10   1.37   0.66   NA   NA
```
