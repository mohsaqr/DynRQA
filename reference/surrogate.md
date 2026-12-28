# Surrogate tests for RQA measures

A surrogate test examines whether a recurrence measure reflects more
structure than a stated null hypothesis allows. Surrogate sequences
preserve selected properties of the data, such as the frequencies of the
states or the autocorrelation, and remove the remaining structure. The
measures of the surrogates represent the distribution expected under the
null hypothesis (Theiler et al. 1992; Schreiber & Schmitz 2000; Marwan
et al. 2007).

`surrogate()` applies such a test to every measure of every unit of a
result. The surrogates of each unit are analysed with the settings of
the fit, and the observed measure is compared with the measures of up to
`iter` surrogates. The result provides the surrogate mean and standard
deviation of each measure, together with a p-value and its adjustment
for the number of units.

The null hypothesis is determined by `method`. For confidence intervals
of the measures of a single plot, use
[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md).

`surrogate_rqa()` is the same function under its full name.

## Usage

``` r
surrogate(
  x,
  method = c("shuffle", "markov", "shift", "fourier", "aaft", "iaaft"),
  iter = 199L,
  alternative = c("two.sided", "greater", "less"),
  seed = NULL
)

surrogate_rqa(
  x,
  method = c("shuffle", "markov", "shift", "fourier", "aaft", "iaaft"),
  iter = 199L,
  alternative = c("two.sided", "greater", "less"),
  seed = NULL
)

# S3 method for class 'dynrqa_surrogate'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_surrogate'
summary(object, measures = NULL, digits = 2L, ...)

# S3 method for class 'dynrqa_surrogate'
plot(
  x,
  measure = "DET",
  unit = NULL,
  type = c("null", "measures"),
  digits = 2L,
  ...
)
```

## Arguments

- x:

  A result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). For
  the methods: a `dynrqa_surrogate` result.

- method:

  The surrogate: `"shuffle"` (default), `"markov"`, `"shift"`,
  `"fourier"`, `"aaft"` or `"iaaft"`. See *Methods*.

- iter:

  Maximum number of surrogates; a positive integer. Default 199.

- alternative:

  `"two.sided"` (default), `"greater"` or `"less"`. With `"greater"`,
  the test asks whether the observed measure lies above the surrogates.

- seed:

  Optional. Seed for the surrogates; a single number. The random number
  state of the caller is restored afterwards.

- digits:

  Number of decimals shown. Default 2. p-values are shown unrounded.

- ...:

  Not used.

- object:

  A `dynrqa_surrogate` result.

- measures:

  For [`summary()`](https://rdrr.io/r/base/summary.html): the measures
  to keep. Default `NULL`, all thirteen.

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  measure to draw. Default `"DET"`.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the unit
  to draw, given as a label from the `unit` column or as its row number.
  Default: the first.

- type:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  view. `"null"` (default) draws the surrogate values of one measure
  with the observed value marked. `"measures"` draws all thirteen
  measures of one unit, each as its observed value in standard
  deviations of its surrogates (`z`), with the p-value beside it.

## Value

An object of class `dynrqa_surrogate`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per unit and measure, with the unit
columns of the result and

- `measure`:

  character: one of the thirteen measures of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

- `observed`:

  numeric: its value in the fit.

- `surrogate_mean`, `surrogate_sd`:

  numeric: the mean and the standard deviation of the measure over the
  surrogates.

- `z`:

  numeric: the observed value minus the surrogate mean, divided by the
  surrogate standard deviation. It is `NA` when the surrogates do not
  vary.

- `surrogates`:

  integer: the number of surrogates in which the measure is defined.

- `p`:

  numeric: the p-value. It is `NA` when the observed measure is
  undefined or no surrogate defines it.

- `p_adjusted`:

  numeric: `p` adjusted over the units, within each measure, by the
  method of Benjamini and Hochberg (1995).

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the null
distribution of one measure for one unit and marks the observed value,
or with `type = "measures"` every measure of one unit against its
surrogates. In that view the shaded band covers 1.96 standard deviations
on each side of the surrogate mean and a filled point has a p-value
below .05; the p-values are those adjusted over the units when the
result has more than one. The band is a reading aid: the p-value is
counted from the surrogates and does not assume a normal null.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns `NULL`
invisibly.

## Details

One sequence of each unit is replaced by its surrogates. For a result of
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) this is
the second sequence, `y`, with every method, and `x` remains as
observed. The rows of a multidimensional or joint unit are moved
together, which preserves the relations between its variables at each
time point.

When a sequence admits at most `iter` distinct shuffles or shifts, each
is used once and the test is exact. Otherwise `iter` surrogates are
drawn at random (Phipson & Smyth 2010). Markov and Fourier surrogates
are always drawn at random. The p-value is \\((b + 1) / (m + 1)\\) for
\\(b\\) of \\(m\\) surrogates at least as extreme. In a two-sided test,
as extreme means as far from the mean of the surrogates. Surrogates in
which a measure is undefined do not enter the null distribution of that
measure.

The radius of each unit is the radius of the fit, also when the fit
determined it with `target_rr`. For a joint result fitted with
`target_rr`, the radius of each variable is determined again for every
surrogate.

## Methods

- `"shuffle"`:

  The order of the sequence is permuted. This preserves the frequencies
  of the states or the values and removes every sequential dependency.

- `"markov"`:

  For categorical data. The surrogate is a uniformly random sequence
  with the same transition counts, first state and last state as the
  data. This is the doublet-preserving shuffle (Altschul & Erickson
  1985; Kandel et al. 1996). It is drawn with the algorithm of Wilson
  (1996), as in uShuffle (Jiang et al. 2008). Under a first-order Markov
  chain all such sequences are equally likely, so that the test is
  exact. A measure that differs from these surrogates indicates
  structure beyond first-order dependence. A missing position ends a
  run. Runs are shuffled separately, and missing positions stay in
  place.

- `"shift"`:

  For results of
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md). `y`
  is circularly shifted against `x`. This preserves both sequences and
  breaks their alignment.

- `"fourier"`:

  The phases of the Fourier transform are rotated by random angles
  (Theiler et al. 1992). This preserves the power spectrum, and with it
  the linear autocorrelation. The values become Gaussian-like. The null
  hypothesis is a linear Gaussian process.

- `"aaft"`:

  The amplitude-adjusted Fourier transform (Theiler et al. 1992). It
  preserves the values and approximates the power spectrum. The null
  hypothesis is a linear Gaussian process observed through a monotonic
  measurement function.

- `"iaaft"`:

  The iterated amplitude-adjusted Fourier transform (Schreiber & Schmitz
  1996). It alternates between restoring the power spectrum and
  restoring the values until the spectrum stops improving. It preserves
  the values and matches the spectrum more closely than the method
  before.

The three Fourier methods apply to continuous data. They require the
replaced sequence to be one variable of at least four values without a
missing value, and are therefore unavailable for multidimensional and
joint results. They treat the series as periodic, so that a large
mismatch between its two ends adds spurious high-frequency power
(Schreiber & Schmitz 2000).

## Interpretation

A small p-value indicates that a measure differs from what the
surrogates produce. Its meaning depends on the properties that the
surrogates preserve, and it does not identify the kind of structure that
is present. Consider one sequence compared with itself, without
embedding and with a Theiler window of 0 or 1. At a fixed radius its
recurrence rate depends on its states or values and is unaffected by
their order. `RR` therefore stays constant under the shuffle and under
the two amplitude-adjusted methods, which preserve the values. The line
measures, such as `DET` and `LAM`, carry the test in this case.

## Conditions

- `dynrqa_bad_surrogate`:

  The method does not fit the result. This covers the shift without a
  cross-recurrence result, the Markov method on continuous data, a
  Fourier method on data it does not apply to, and a constant sequence.

- `dynrqa_too_short`:

  A sequence has a single position.

- `dynrqa_bad_input`:

  Any other invalid argument.

- `dynrqa_no_converge`:

  This warning reports how many surrogates of the iterated method
  reached the iteration limit before their spectrum stopped improving.

## References

Altschul, S. F., & Erickson, B. W. (1985). Significance of nucleotide
sequence alignments: A method for random sequence permutation that
preserves dinucleotide and codon usage. *Molecular Biology and
Evolution, 2*(6), 526-538.
[doi:10.1093/oxfordjournals.molbev.a040370](https://doi.org/10.1093/oxfordjournals.molbev.a040370)

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B, 57*(1), 289-300.
[doi:10.1111/j.2517-6161.1995.tb02031.x](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x)

Jiang, M., Anderson, J., Gillespie, J., & Mayne, M. (2008). uShuffle: A
useful tool for shuffling biological sequences while preserving the
k-let counts. *BMC Bioinformatics, 9*, 192.
[doi:10.1186/1471-2105-9-192](https://doi.org/10.1186/1471-2105-9-192)

Kandel, D., Matias, Y., Unger, R., & Winkler, P. (1996). Shuffling
biological sequences. *Discrete Applied Mathematics, 71*(1-3), 171-185.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
zero: Calculating exact p-values when permutations are randomly drawn.
*Statistical Applications in Genetics and Molecular Biology, 9*(1), 39.
[doi:10.2202/1544-6115.1585](https://doi.org/10.2202/1544-6115.1585)

Schreiber, T., & Schmitz, A. (1996). Improved surrogate data for
nonlinearity tests. *Physical Review Letters, 77*(4), 635-638.
[doi:10.1103/PhysRevLett.77.635](https://doi.org/10.1103/PhysRevLett.77.635)

Schreiber, T., & Schmitz, A. (2000). Surrogate time series. *Physica D:
Nonlinear Phenomena, 142*(3-4), 346-382.
[doi:10.1016/S0167-2789(00)00043-9](https://doi.org/10.1016/S0167-2789%2800%2900043-9)

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.
[doi:10.1016/0167-2789(92)90102-S](https://doi.org/10.1016/0167-2789%2892%2990102-S)

Wilson, D. B. (1996). Generating random spanning trees more quickly than
the cover time. In *Proceedings of the 28th Annual ACM Symposium on
Theory of Computing* (pp. 296-303).
[doi:10.1145/237814.237880](https://doi.org/10.1145/237814.237880)

## See also

[`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md)
for the measures of every surrogate.
[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
for confidence intervals of the measures of one plot.
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
for differences between groups.
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
and
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md),
which test lagged recurrence against shifted surrogates.

## Examples

``` r
students <- subset(group_regulation_long, Group <= 2)
fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
null <- surrogate(fit, method = "markov", iter = 99, seed = 1)
null
#>  unit actor measure observed surrogate_mean surrogate_sd  z surrogates  p p_adjusted
#>     1     1      RR    21.88          21.88            0 NA         99  1          1
#>     1     1     DET    57.14          57.14            0 NA         99  1          1
#>     1     1  NRLINE        1              1            0 NA         99  1          1
#>     1     1    maxL        8              8            0 NA         99  1          1
#>     1     1       L     8.00           8.00            0 NA         99  1          1
#>     1     1    ENTR        0              0            0 NA         99  1          1
#>     1     1   rENTR       NA             NA           NA NA          0 NA         NA
#>     1     1     LAM        0              0            0 NA         99  1          1
#>     1     1      TT       NA             NA           NA NA          0 NA         NA
#>     1     1    maxV       NA             NA           NA NA          0 NA         NA
#> # ... 250 more rows: summary() returns them all.
plot(null, measure = "DET", unit = "3")
```
