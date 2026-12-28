# Recurrence networks

A recurrence network represents a recurrence plot as an undirected
network. The time points are the nodes, and two time points are linked
when they recur. The measures of the network characterize the geometry
of the reconstructed state space, such as how densely and how evenly its
regions are visited (Marwan et al. 2009; Donner et al. 2010).

`recurrence_network()` computes the network measures of each unit of a
continuous result. The result provides the measures of the whole network
through [`summary()`](https://rdrr.io/r/base/summary.html), and the
measures of every time point are returned by
[`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md).

## Usage

``` r
recurrence_network(x)

# S3 method for class 'dynrqa_network'
print(x, digits = 2L, ...)

# S3 method for class 'dynrqa_network'
summary(object, digits = 2L, ...)

# S3 method for class 'dynrqa_network'
plot(
  x,
  unit = NULL,
  measure = c("local_clustering", "degree", "betweenness", "closeness"),
  ...
)
```

## Arguments

- x:

  A continuous result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). For
  the methods: a `dynrqa_network` result.

- digits:

  Number of decimals shown. Default 2.

- ...:

  Not used.

- object:

  A `dynrqa_network` result.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the unit
  to draw, given as a label from the `unit` column or as its row number.
  Default: the first.

- measure:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the node
  measure drawn along time, `"local_clustering"` (default), `"degree"`,
  `"betweenness"` or `"closeness"`.

## Value

An object of class `dynrqa_network`.

[`summary()`](https://rdrr.io/r/base/summary.html) returns a data frame
of class `dynrqa_table`, one row per unit, with the unit columns of the
result and

- `nodes`:

  integer: the number of time points.

- `links`:

  integer: the number of links.

- `density`:

  numeric: the share of possible links present, which is the recurrence
  rate without the line of identity, as a fraction.

- `transitivity`:

  numeric: three times the number of triangles over the number of
  connected triples. It is `NA` without a connected triple.

- `clustering`:

  numeric: the mean local clustering coefficient, nodes with fewer than
  two neighbours counting as 0 (Watts & Strogatz 1998).

- `path_length`:

  numeric: the mean shortest-path length over the connected pairs of
  nodes. It is `NA` without a link.

- `assortativity`:

  numeric: the correlation of the degrees at the two ends of the links
  (Newman 2002). It is `NA` without a link or when the degrees do not
  vary.

- `components`:

  integer: the number of connected components.

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws one node
measure of one unit along time and returns `NULL` invisibly.

## Details

In a recurrence network a point is not linked to itself, so that the
adjacency matrix is the recurrence matrix minus the identity. The
network measures are defined without self-loops, and this analysis
therefore excludes the line of identity, which the other analyses of the
package keep. A Theiler window used in the analysis also removes the
corresponding links.

The analysis applies to continuous data. With categorical data, exact
matching links every pair of equal states. The network then consists of
disjoint cliques, one per state, and its measures restate the
frequencies of the states.

## Conditions

- `dynrqa_bad_input`:

  `x` is categorical, or is not a result of one of the three analyses
  named above.

- `dynrqa_nothing_to_plot`:

  No node of the unit has a defined value of the measure asked for.

## References

Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
Recurrence networks: A novel paradigm for nonlinear time series
analysis. *New Journal of Physics, 12*(3), 033025.
[doi:10.1088/1367-2630/12/3/033025](https://doi.org/10.1088/1367-2630/12/3/033025)

Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
Complex network approach for recurrence analysis of time series.
*Physics Letters A, 373*(46), 4246-4254.
[doi:10.1016/j.physleta.2009.09.042](https://doi.org/10.1016/j.physleta.2009.09.042)

Newman, M. E. J. (2002). Assortative mixing in networks. *Physical
Review Letters, 89*(20), 208701.
[doi:10.1103/PhysRevLett.89.208701](https://doi.org/10.1103/PhysRevLett.89.208701)

Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
"small-world" networks. *Nature, 393*(6684), 440-442.
[doi:10.1038/30918](https://doi.org/10.1038/30918)

## See also

[`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)
for the measures of every time point.
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) and
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) for
the plot the network is read from.

## Examples

``` r
sun <- rqa(sunspot.year,
  target_rr = 5, embed = 2, delay = 3,
  normalize = "zscore"
)
net <- recurrence_network(sun)
net
#>  unit nodes links density transitivity clustering path_length assortativity components
#>     1   286  1902    0.05         0.69       0.60        6.48          0.82         17
plot(net)
```
