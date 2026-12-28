# Block entropy of a categorical recurrence plot

Block entropy describes the variety of repeated patterns in a
categorical recurrence plot. When a state is repeated, the recurrent
points of such a plot form rectangular blocks, where a continuous plot
would show diagonal lines. The entropy of the line lengths is therefore
less informative for categorical data. Leonardi (2018) proposed the
Shannon entropy of the distribution of the areas of these blocks, called
`catH`. It is 0 when all blocks have the same area, and it increases
with the variety of block sizes.

`block_entropy()` computes `catH`, with the natural logarithm, for every
unit of a categorical result. The result provides the entropy together
with the number of blocks on which it is based.

## Usage

``` r
block_entropy(x, digits = 2L)
```

## Arguments

- x:

  A categorical result of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md).

- digits:

  Number of decimals in the returned table. Default 2.

## Value

A data frame of class `dynrqa_table`, one row per unit, with the unit
columns of the result and

- `blocks`:

  integer: the number of blocks counted, those with more than one point.

- `catH`:

  numeric: the entropy of their areas. It is `NA` for a unit without
  such a block.

## Details

The definition is that of the crqa package (Coco et al. 2021), and this
function reproduces the `catH` that `crqa()` returns for categorical
data. The area of a block is its number of points. Blocks of a single
point are omitted, and `catH` is the entropy of the relative frequencies
of the areas that occur. crqa reports `catH` as `NA` when the plot has
no diagonal line, whereas `block_entropy()` reports the value whenever a
block exists.

## Blocks

A block is built by reading the recurrent points position by position. A
point joins the block of the recurrent point just before it along the
second sequence. When there is no such point, it joins the block of the
recurrent point just before it along the first sequence. Otherwise it
starts a new block. In a plot without a Theiler window, the blocks are
the rectangles in which a run of one state in the first sequence meets a
run of the same state in the second.

The blocks are those of the plot that the analysis used, so that an
embedding or a Theiler window set in the analysis applies here as well.
A Theiler window divides rectangles. Blocks are not merged afterwards,
and the parts are counted as the rule above leaves them.

## Conditions

- `dynrqa_bad_input`:

  `x` is a result for continuous data, or is not an RQA result.

## References

Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
[doi:10.32614/RJ-2021-062](https://doi.org/10.32614/RJ-2021-062)

Leonardi, G. (2018). A method for the computation of entropy in the
recurrence quantification analysis of categorical time series. *Physica
A: Statistical Mechanics and its Applications, 512*, 824-836.
[doi:10.1016/j.physa.2018.08.058](https://doi.org/10.1016/j.physa.2018.08.058)

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), whose
`ENTR` is the entropy of the line lengths.
[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
for recurrence by state.

## Examples

``` r
students <- subset(group_regulation_long, Group <= 2)
fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
block_entropy(fit)
#>  unit actor blocks catH
#>     1     1      0   NA
#>     2     2      0   NA
#>     3     3     10 0.50
#>     4     4      3 0.64
#>     5     5      0   NA
#>     6     6     15 1.51
#>     7     7      0   NA
#>     8     8     35 0.41
#>     9     9      0   NA
#>    10    10      0   NA
#>    11    11     16 0.56
#>    12    12     16 0.38
#>    13    13      8 0.69
#>    14    14      1    0
#>    15    15      3 0.64
#>    16    16      0   NA
#>    17    17      0   NA
#>    18    18      5 0.50
#>    19    19      0   NA
#>    20    20      4 1.04
```
