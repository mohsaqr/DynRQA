# The synchrony network of one team

`team_network()` returns the synchrony network of one team from a
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
result. The object is a `cograph_network`, which the `splot()` function
and the other functions of the cograph package accept. It contains every
edge of the team, self-loops included.

## Usage

``` r
team_network(x, team = NULL)

# S3 method for class 'dynrqa_team_network'
print(x, digits = 2L, ...)
```

## Arguments

- x:

  A `dynrqa_sync` result. For
  [`print()`](https://rdrr.io/r/base/print.html): a team network.

- team:

  The team, given as a label or as its position. Default: the first.

- digits:

  For [`print()`](https://rdrr.io/r/base/print.html): the number of
  decimals shown. Default 2.

- ...:

  Not used.

## Value

An object of the classes `dynrqa_team_network` and `cograph_network`. It
is a list with the elements

- `weights`:

  numeric matrix: the directed weights, leaders in rows and followers in
  columns, named by member. An edge whose peak is undefined, because no
  lag has overlap, is `NA`.

- `nodes`:

  data frame, one row per member: `id`, `label`, `name`, the layout
  coordinates `x` and `y` (not set), `n` and the recurrence rate `RR` of
  the member's own sequence.

- `edges`:

  data frame, one row per directed edge with a defined peak. The columns
  `from` and `to` are node numbers. The other columns are those of the
  table of edges in
  [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md).
  Undefined edges are not drawn and remain in
  [`summary()`](https://rdrr.io/r/base/summary.html) of the
  [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
  result.

- `directed`:

  `TRUE`.

- `n_nodes`, `n_edges`:

  integer: the numbers of members and of edges.

- `team`:

  character: the team.

- `meta`:

  list: the source and, in `splot`, the style.

- `node_groups`:

  `NULL`.

[`print()`](https://rdrr.io/r/base/print.html) shows the table of edges
with the members named in `from` and `to`, and returns `x` invisibly.

## Details

The object carries the DynRQA style in its `meta` element, following the
contract of cograph. `splot()` therefore draws it in that style, and any
argument passed to `splot()` takes precedence. In that style:

- nodes are donuts whose ring fills to the recurrence rate of the
  sequence of the member;

- edges are blue above chance and red below;

- the line type represents the lag, with solid for 1, dashed for 2,
  dotted for 3, and so on;

- when the edges were tested, edges with an adjusted p-value of .05 or
  more are faded and unlabelled, and the remaining edges show their
  value with a star.

## Conditions

- `dynrqa_unknown_unit`:

  A team does not exist.

## See also

[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
for how the edges are computed and tested.

## Examples

``` r
teams <- subset(group_regulation_long, Group <= 2)
sync <- sync_network(teams,
  actor = "Actor", action = "Action",
  time = "Time", team = "Group", max_lag = 3, iter = 200, seed = 1
)
#> Warning: 72 edge(s) involve sequences too short for a circular shift beyond max_lag = 3: their p is NA.
net <- team_network(sync, team = "2")
net
#>  from to weight lag recurrence chance surrogates         p p_adjusted
#>    11 11   0.17   2      20.00  19.83        200 0.8805970          1
#>    11 12   6.63   1      22.73  16.10         17 0.8333333          1
#>    11 13  -4.20   1      14.29  18.48          8 1.0000000          1
#>    11 14  90.91   1     100.00   9.09          0        NA         NA
#>    11 15   8.02   3      23.08  15.06          9 0.3000000          1
#>    11 16   6.51   1      21.05  14.55         13 0.7142857          1
#>    11 17 -13.64   1          0  13.64          0        NA         NA
#>    11 18   6.17   2      25.00  18.83          7 0.7500000          1
#>    11 19  28.79   1      50.00  21.21          0        NA         NA
#>    11 20   7.42   1      33.33  25.91          3 1.0000000          1
#> # ... 90 more rows: the element `edges` returns them all.
if (requireNamespace("cograph", quietly = TRUE)) {
  cograph::splot(net)
  cograph::splot(net, layout = "spring")
}

```
