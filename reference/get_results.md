# Get the tables of a result as data frames

`get_results()` returns a table of a result as a data frame. A verb that
makes a result, such as
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) or
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md),
returns an object. Its tables are parts of that object: a primary table
with one row per unit, per window or per test, and further tables such
as the lengths of the lines behind the measures or the value of a
measure in every surrogate. `get_results()` returns each of these tables
by its name, so that no part of a result has to be taken out by hand.

The tables are the ones the dedicated verbs return, such as
[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
and
[`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md).
`get_results()` is one way to reach all of them and to see which a
result has.

## Usage

``` r
get_results(x, what = NULL, ...)
```

## Arguments

- x:

  A result of one of the verbs listed under Tables of each result.

- what:

  The name of the table, in full.

  - `NULL` (default): the primary table of the result.

  - A name listed for the result under Tables of each result.

  - `"all"`: every table of the result, each with its default arguments.

- ...:

  Arguments of the table, given by name. Every table but `"lines"`
  accepts `digits`, the number of decimals (default 2). The other
  arguments a table accepts are named with it under Tables of each
  result. An argument the table does not accept is refused. Not used
  with `what = "all"`.

## Value

For one table, a data frame of class `dynrqa_table`. The primary tables,
the `"nodes"` of
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
and the tables of
[`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md),
[`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md),
[`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md),
[`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) and
[`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)
hold their numbers rounded to `digits` decimals. The `"draws"` of
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md),
the `"curve"` of
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) and
the `"radii"` of
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) keep
their precision and print with `digits` decimals. p-values are never
rounded. The primary table is the one
[`summary()`](https://rdrr.io/r/base/summary.html) returns. Printing a
result or a table starts with the column names. By default, tables
longer than 20 rows show the first 10 and the number of rows left. Use
`print(get_results(fit), n = Inf)` to show the full primary table.

For `what = "all"`, a named list of these data frames, in the order of
Tables of each result.

A name that the result does not have stops the call with an error of
class `dynrqa_bad_input` that lists the names it has. So do an `x` that
is not a result, an argument given without its name and an argument the
table does not accept.

## How to ask for it

    get_results(fit)
    get_results(fit, what = "lines")
    names(get_results(fit, what = "all"))

The first call returns the primary table, the second a table by its
name. The third lists the names of the tables the result has.

## Tables of each result

The first table of each result is its primary table.

- [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md),
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md):
  `"measures"`, one row per unit with its recurrence measures.
  `"lines"`, one row per unit, kind of line and length
  ([`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md);
  accepts `unit` and `type`, and holds counts, so it takes no `digits`).
  A continuous
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) result
  also has `"radii"`, one row per unit and variable
  ([`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md);
  accepts `unit`).

- [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md):
  `"windows"`, one row per unit and window.

- [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md):
  `"tests"`, one row per unit and measure. `"draws"`, one row per unit,
  measure and surrogate
  ([`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md);
  accepts `unit` and `measure`).

- [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md):
  `"comparisons"`, one row per measure and pair of groups.

- [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md):
  `"delays"`, one row per unit. `"curve"`, one row per unit and lag
  ([`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)
  or
  [`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md),
  whichever the result was made with; accepts `unit`).

- [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md):
  `"dimensions"`, one row per unit. `"statistics"`, one row per unit and
  dimension
  ([`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md);
  accepts `unit`).

- [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md):
  `"radii"`, one row per unit. `"curve"`, one row per unit and radius at
  which the recurrence plot changes
  ([`radius_curve()`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md);
  accepts `unit`).

- [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md):
  `"peaks"`, one row per unit. `"profile"`, one row per unit and lag
  ([`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md);
  accepts `unit`).

- [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md):
  `"settings"`, one row per unit and combination of settings.

- [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md):
  `"edges"`, one row per team and ordered pair of members. `"nodes"`,
  one row per team and member.

- [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md):
  `"measures"`, one row per unit. `"nodes"`, one row per unit and
  position
  ([`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md);
  accepts `unit`).

The columns of each table are described on the page of the verb named
with it, and those of a primary table on the page of the verb that makes
the result.

## With other packages

`get_results()` is a generic: it reads what kind of result `x` is.
latents has a `get_results()` of its own. With both packages attached,
either function returns the tables of a result of either package.

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
measures of the primary table.
[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md),
[`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md),
[`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md),
[`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md),
[`radius_curve()`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md),
[`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md),
[`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)
and
[`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md)
for the tables they return.

## Examples

``` r
fit <- rqa(c("a", "b", "a", "b", "a", "c", "a", "b"))
get_results(fit)
#>  unit n    RR   DET NRLINE maxL    L ENTR rENTR LAM TT maxV RATIO  DIV VENTR
#>     1 8 40.62 84.62      7    8 3.14 0.96  0.87   0 NA   NA  2.08 0.12    NA
get_results(fit, what = "lines", type = "diagonal")
#>  unit     type length count counted
#>     1 diagonal      1     4   FALSE
#>     1 diagonal      2     4    TRUE
#>     1 diagonal      3     2    TRUE
#>     1 diagonal      8     1    TRUE
names(get_results(fit, what = "all"))
#> [1] "measures" "lines"   
```
