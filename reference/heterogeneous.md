# Heterogeneous recurrence of each state

Heterogeneous recurrence analysis describes how a sequence returns to
each of its states. An ordinary recurrence plot represents every return
to a state in the same way. Heterogeneous recurrence distinguishes the
returns by the states that preceded them, and so indicates whether a
state is reached through the same history each time or through different
histories (Yang & Chen 2014; Chen & Yang 2016).

`heterogeneous()` computes the heterogeneous recurrence measures of
every state of a categorical sequence, or of every run of `order`
consecutive states. The result provides the heterogeneous recurrence
rate of each state, together with summaries of the distances between its
occurrences in a representation of their histories.

The analysis applies to categorical results of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) and
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). For the
recurrent points and lines of each state, use
[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md).

`heterogeneous_recurrence()` is the same function under its full name.

## Usage

``` r
heterogeneous(x, order = 1L, bins = 20L, states = NULL, digits = 2L)

heterogeneous_recurrence(x, order = 1L, bins = 20L, states = NULL, digits = 2L)

# S3 method for class 'dynrqa_hetero'
plot(x, unit = NULL, ...)
```

## Arguments

- x:

  A categorical result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) or
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md). With
  `embed` above 1, a state is the embedded run of states. For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the table
  that `heterogeneous()` returned.

- order:

  Length of the state sequences that are described; a positive integer.
  Default 1, single states.

- bins:

  Number of bins of equal width for the distances; a positive integer.
  Default 20. The bins are used for the entropy, the Gini index and the
  divergence.

- states:

  Optional. The states of `x` in the order in which they are coded: a
  character vector naming every state of `x` once and no other state.
  Default `NULL`, the order of first appearance.

- digits:

  Number of decimals in the returned table. Default 2.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the unit to draw. `NULL` (default) draws the first unit of
  the table.

- ...:

  Not used.

## Value

A data frame of class `dynrqa_table`, one row per unit and state, in the
order of the coding. With `order` above 1 there is one row per observed
state sequence. The table has the unit columns of the result and

- `state`:

  character: the state, or the state sequence written `"a > b"`.

- `occurrences`:

  integer: how many times it occurs.

- `HRR`:

  numeric: heterogeneous recurrence rate, the percentage of the
  recurrence plot filled by this state. It is \\(100 (k / n)^2\\) for
  \\(k\\) occurrences in a sequence of length \\(n\\).

- `mean`, `variance`:

  numeric: the mean and the population variance of the distances.

- `skewness`, `kurtosis`:

  numeric: the third central moment divided by the variance to the power
  1.5, and the fourth central moment divided by the squared variance.

- `entropy`, `gini`:

  numeric: the Shannon entropy in bits and one minus the sum of squared
  shares. Both use the distances in equal bins between their smallest
  and largest value.

- `divergence`:

  numeric: the Jensen-Shannon divergence in bits between the distances
  of this state and those of all states pooled, in equal bins over the
  pooled range.

- `median`, `iqr`:

  numeric: the median and the interquartile range of the distances.

The distance measures are `NA` in three cases. A state that occurs once
has no pair of occurrences. A unit with a missing value has undefined
addresses. A result with a single state has no distances. The skewness,
the kurtosis, the entropy and the Gini index are also `NA` when all
distances of the state are equal, as with two occurrences. A unit
shorter than `order` has no row.

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
address of every position of one unit, in the colour of the state at
that position, and returns `NULL` invisibly. The states stand on a
circle in their coding order, and each position is drawn toward its own
state, so positions that were reached through the same recent states
fall together.

## Details

The sequence is mapped to a path of addresses in the plane by an
iterated function system. Let the \\(K\\) states be coded 1 to \\(K\\),
and let \\(s_i\\) be the code at position \\(i\\). The address of
position \\(i\\) is \$\$c_i = a \\, c\_{i - 1} + \left( \cos \frac{2 \pi
s_i}{K}, \\; \sin \frac{2 \pi s_i}{K} \right), \qquad c_0 = (0, 0),\$\$
with the contraction \$\$a = 0.9999 \\, \frac{\sin(\pi / K)}{1 +
\sin(\pi / K)}.\$\$ Two positions have close addresses when the same
states preceded them, and the most recent states carry the most weight.

For every state, the function takes the address of each of its
occurrences. For a state sequence, this is the address of the last
position of the occurrence. The Euclidean distances between the
addresses of all pairs of occurrences are divided by \\(a^m\\), where
\\(m\\) is `order`, and the measures summarize these distances. Small
distances indicate that a state is reached repeatedly through the same
history. A wide or uneven spread indicates that it is reached in
different ways.

The definitions are those of the `rhrqa()` function of the Python
package hrqa 0.1.0, which this function reproduces.

## The order of the states

The measures depend on the order in which the states are coded. The
coding places the states around a circle, so that states with
neighbouring codes receive neighbouring addresses. By default the states
are coded in their order of first appearance in `x`, across its units in
turn. Every unit therefore shares one coding and one \\(K\\). The
argument `states` sets a different order. Rotating or reversing the
order leaves every measure unchanged, and other reorderings change the
distances.

## Conditions

- `dynrqa_bad_input`:

  `x` is not a categorical result of one of the two analyses named
  above, `states` does not name every state once, or another argument is
  invalid.

- `dynrqa_missing_address`:

  This warning names the units that have a missing value.

## References

Chen, Y., & Yang, H. (2016). Heterogeneous recurrence representation and
quantification of dynamic transitions in continuous nonlinear processes.
*The European Physical Journal B, 89*(6), 155.
[doi:10.1140/epjb/e2016-60850-y](https://doi.org/10.1140/epjb/e2016-60850-y)

Yang, H., & Chen, Y. (2014). Heterogeneous recurrence monitoring and
control of nonlinear stochastic processes. *Chaos, 24*(1), 013138.
[doi:10.1063/1.4869306](https://doi.org/10.1063/1.4869306)

## See also

[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
for the recurrent points and lines of each state.
[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
for the times between its occurrences.

## Examples

``` r
students <- subset(group_regulation_long, Group <= 2)
fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
heterogeneous(fit)
#>  unit actor     state occurrences   HRR mean variance skewness kurtosis entropy gini divergence median  iqr
#>     1     1  cohesion           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     1     1 consensus           3 14.06 1.59     0.32    -0.54     1.50    1.58 0.67          0   1.82 0.66
#>     1     1   discuss           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     1     1 synthesis           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     1     1     adapt           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     1     1      plan           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     2     2 consensus           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     2     2   discuss           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     2     2 synthesis           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA
#>     2     2     adapt           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA
#> # ... 94 more rows: print(x, n = Inf) shows them all.
heterogeneous(fit, order = 2)
#>  unit actor                state occurrences  HRR mean variance skewness kurtosis entropy gini divergence median iqr
#>     1     1 cohesion > consensus           1 1.56   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     1     1  consensus > discuss           1 1.56   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     1     1     consensus > plan           1 1.56   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     1     1  discuss > synthesis           1 1.56   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     1     1    synthesis > adapt           1 1.56   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     1     1    adapt > consensus           1 1.56   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     1     1     plan > consensus           1 1.56   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     2     2  consensus > discuss           1 2.04   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     2     2  discuss > synthesis           1 2.04   NA       NA       NA       NA      NA   NA         NA     NA  NA
#>     2     2    synthesis > adapt           1 2.04   NA       NA       NA       NA      NA   NA         NA     NA  NA
#> # ... 156 more rows: print(x, n = Inf) shows them all.
```
