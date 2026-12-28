# Average mutual information by lag

The average mutual information between a series and itself shifted by a
lag describes how much a value indicates about the value that many steps
later. It reflects linear and nonlinear dependence, and its first
minimum is a common choice for the embedding delay (Fraser & Swinney
1986).

`mutual_information()` returns the curves behind an
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) result
computed with the default method, with one row per sequence and lag. The
curve shows how sharply the minimum is defined.

## Usage

``` r
mutual_information(x, unit = NULL, digits = 2L)
```

## Arguments

- x:

  A `dynrqa_delay` result computed with `method = "ami"`.

- unit:

  Optional. Unit labels or row numbers. Default `NULL`, every sequence.

- digits:

  Number of decimals in the returned table. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per sequence and lag, with
the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow where they apply.

- `lag`:

  integer: the lag, from 0 to `lag_max`.

- `ami`:

  numeric: the average mutual information in nats. It is `NA` at a lag
  the sequence is too short for.

## Conditions

- `dynrqa_bad_input`:

  `x` was computed with `method = "acf"`.

- `dynrqa_unknown_unit`:

  A unit does not exist.

## References

Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
strange attractors from mutual information. *Physical Review A, 33*(2),
1134-1140.
[doi:10.1103/PhysRevA.33.1134](https://doi.org/10.1103/PhysRevA.33.1134)

## See also

[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) for the
delay chosen from the curve.
[`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)
for the linear counterpart.

## Examples

``` r
lag <- delay(sunspot.year, lag_max = 10)
mutual_information(lag)
#>  unit lag  ami
#>     1   0 2.33
#>     1   1 0.79
#>     1   2 0.47
#>     1   3 0.33
#>     1   4 0.33
#>     1   5 0.33
#>     1   6 0.40
#>     1   7 0.41
#>     1   8 0.42
#>     1   9 0.46
#>     1  10 0.57
```
