# Choose one delay and one embedding dimension for several series

`shared_embedding()` reduces the delays and embedding dimensions that
were estimated for several series to one delay and one dimension. One
row of the result is the pair of parameters for the whole set of series.

A cross-recurrence or multidimensional analysis places its series in one
phase space, so it takes a single delay and a single dimension, while
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) and
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
estimate them for each series separately. The same holds for a study
that analyses many series one by one and compares their measures, which
depend on the embedding. The literature offers rules to combine the
estimates and no agreement on one of them; the result therefore does not
show that the chosen parameters are right for every series. Running the
analysis under more than one rule shows how far the measures depend on
the choice
([`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)).

## Usage

``` r
shared_embedding(
  delays = NULL,
  dimensions = NULL,
  delay_rule = c("mean", "max", "median"),
  dimension_rule = c("max", "mean", "median")
)
```

## Arguments

- delays:

  A result of
  [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) for
  the series (default `NULL`: no delay is chosen).

- dimensions:

  A result of
  [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
  for the same series (default `NULL`: no dimension is chosen).

- delay_rule:

  How the delays are combined:

  - `"mean"` (default): their mean, rounded to the nearest integer.
    McCamley et al. (2017) and the first rule of Wallot and
    Leonardi (2018) use it; Wallot and Mønster (2018) use it for the
    variables of a multidimensional series.

  - `"max"`: the largest delay, the second rule of Wallot and Leonardi
    (2018).

  - `"median"`: their median, rounded to the nearest integer. Likens et
    al. (2026) use it for a study of many series that are analysed one
    by one. It is less affected by a few series with extreme estimates
    than the mean.

- dimension_rule:

  How the dimensions are combined:

  - `"max"` (default): the largest dimension, so that no series is
    embedded in fewer dimensions than its estimate (Marwan et al. 2007;
    McCamley et al. 2017).

  - `"mean"`: their mean, rounded to the nearest integer (Wallot &
    Leonardi 2018).

  - `"median"`: their median, rounded to the nearest integer (Likens et
    al. 2026).

## Value

A data frame with one row and the columns:

- `series`:

  integer: the number of series.

- `delay`:

  integer: the shared delay. Absent without `delays`.

- `dimension`:

  integer: the shared embedding dimension. Absent without `dimensions`.

- `delay_rule`, `dimension_rule`:

  character: the rules used.

A series without an estimate is left out of the rule, with a warning. A
mean or median that ends in .5 is rounded up.

## Errors

- `dynrqa_bad_input`:

  Neither `delays` nor `dimensions` is given, one of them is not a
  result of
  [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) or
  [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md),
  or the two results describe different series.

## References

Likens, A. D., Brink, K. J., Grunkemeyer, A. A., & Kim, S. K. (2026). An
introduction to recurrence quantification analysis for movement
scientists. In N. Stergiou & A. D. Likens (Eds.), *Nonlinear analysis
for human movement variability* (2nd ed.). CRC Press.
[doi:10.1201/9781003396482-5](https://doi.org/10.1201/9781003396482-5)

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

McCamley, J., Denton, W., Lyden, E., & Yentes, J. M. (2017). Measuring
coupling of rhythmical time series using cross sample entropy and cross
recurrence quantification analysis. *Computational and Mathematical
Methods in Medicine, 2017*, 7960467.
[doi:10.1155/2017/7960467](https://doi.org/10.1155/2017/7960467)

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, 2232.
[doi:10.3389/fpsyg.2018.02232](https://doi.org/10.3389/fpsyg.2018.02232)

Wallot, S., & Mønster, D. (2018). Calculation of average mutual
information (AMI) and false-nearest neighbors (FNN) for the estimation
of embedding parameters of multidimensional time series in Matlab.
*Frontiers in Psychology, 9*, 1679.
[doi:10.3389/fpsyg.2018.01679](https://doi.org/10.3389/fpsyg.2018.01679)

## See also

[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) and
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
for the estimates of each series;
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) for the
analyses that take them.

## Examples

``` r
# Monthly deaths from lung disease of men and of women
deaths <- list(men = mdeaths, women = fdeaths)
lag <- delay(deaths, lag_max = 12)
lag
#>   unit delay  ami
#>    men     3 0.97
#>  women     3 0.79
dimension <- embedding(deaths, delay = 3, dim_max = 10)
dimension
#>   unit dimension   E1
#>    men         4 0.95
#>  women         5 0.97

# One delay and one dimension for the pair
shared_embedding(lag, dimension)
#>  series delay dimension delay_rule dimension_rule
#>       2     3         5       mean            max
shared_embedding(lag, dimension, delay_rule = "max", dimension_rule = "mean")
#>  series delay dimension delay_rule dimension_rule
#>       2     3         5        max           mean
```
