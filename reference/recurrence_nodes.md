# Node measures of recurrence networks

In a recurrence network every time point is a node, so that the measures
of a node can be followed along time. Their course indicates where the
dynamics of the series change (Marwan et al. 2009; Donner et al. 2010).

`recurrence_nodes()` returns the degree, the local clustering
coefficient, the betweenness and the closeness of every time point
behind a
[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
result.

## Usage

``` r
recurrence_nodes(x, unit = NULL, digits = 2L)
```

## Arguments

- x:

  A `dynrqa_network` result.

- unit:

  Optional. Unit labels or row numbers. Default `NULL`, every unit.

- digits:

  Number of decimals in the returned table. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per unit and time point,
with the unit columns of the result and

- `node`:

  integer: the time point.

- `degree`:

  integer: the number of time points it recurs with.

- `local_clustering`:

  numeric: the share of pairs of its neighbours that are linked. It is
  `NA` for a node with fewer than two neighbours.

- `betweenness`:

  numeric: see *Details*.

- `closeness`:

  numeric: see *Details*. It is `NA` for a node without a link.

## Details

Betweenness is the number of shortest paths between other nodes that
pass through the node (Freeman 1977). A path that can take several
routes is divided equally among them, and each pair of end points is
counted once. This is the unnormalized betweenness of the igraph
package. It is computed with the algorithm of Brandes (2001).

Closeness is the number of nodes that the node can reach, divided by the
sum of its distances to them. It is therefore computed within the
component of the node, as the normalized closeness of igraph is.

## Conditions

- `dynrqa_unknown_unit`:

  A unit does not exist.

## References

Brandes, U. (2001). A faster algorithm for betweenness centrality.
*Journal of Mathematical Sociology, 25*(2), 163-177.
[doi:10.1080/0022250X.2001.9990249](https://doi.org/10.1080/0022250X.2001.9990249)

Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
Recurrence networks: A novel paradigm for nonlinear time series
analysis. *New Journal of Physics, 12*(3), 033025.
[doi:10.1088/1367-2630/12/3/033025](https://doi.org/10.1088/1367-2630/12/3/033025)

Freeman, L. C. (1977). A set of measures of centrality based on
betweenness. *Sociometry, 40*(1), 35-41.
[doi:10.2307/3033543](https://doi.org/10.2307/3033543)

Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
Complex network approach for recurrence analysis of time series.
*Physics Letters A, 373*(46), 4246-4254.
[doi:10.1016/j.physleta.2009.09.042](https://doi.org/10.1016/j.physleta.2009.09.042)

## See also

[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
for the measures of the whole network.

## Examples

``` r
sun <- rqa(sunspot.year,
  target_rr = 5, embed = 2, delay = 3,
  normalize = "zscore"
)
net <- recurrence_network(sun)
recurrence_nodes(net)
#>  unit node degree local_clustering betweenness closeness
#>     1    1     16             0.51     1153.72      0.18
#>     1    2     19             0.79       74.91      0.18
#>     1    3     18             0.52     2229.87      0.19
#>     1    4     14             0.42     1889.76      0.21
#>     1    5     24             0.63      852.52      0.21
#>     1    6     30             0.51     1519.90      0.19
#>     1    7     29             0.58      598.57      0.19
#>     1    8     23             0.71      186.68      0.17
#>     1    9     16             0.87        3.42      0.16
#>     1   10     16             0.85        7.06      0.16
#> # ... 276 more rows: print(x, n = Inf) shows them all.
```
