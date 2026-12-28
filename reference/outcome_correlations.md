# Correlate recurrence measures with an outcome of the units

`outcome_correlations()` relates the recurrence measures of a result to
a variable that was measured once per unit, such as a grade, a rating of
trust in a team or a score on a test. One row of the result is the
correlation of one measure with one outcome, with its confidence
interval and test.

A recurrence measure describes one sequence. Whether more repetition or
more predictable behaviour goes with a better outcome is a question
about many sequences, and the studies that ask it correlate the measures
with the outcome over units (Landfair et al. 2026) or compare them
between groups
([`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)).

A correlation does not show that the outcome depends on the recurrence
structure. Recurrence measures also depend on the length of a sequence
(see
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)),
so that a correlation over sequences of unequal length can reflect their
length.

## Usage

``` r
outcome_correlations(
  x,
  outcome,
  id = by,
  by = "unit",
  measures = c("RR", "DET", "L", "ENTR", "LAM", "TT"),
  method = c("pearson", "spearman", "kendall"),
  ci = 0.95,
  digits = 2L
)
```

## Arguments

- x:

  A `dynrqa` result of any of the four analyses, or a
  [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
  result.

- outcome:

  A data frame with one row per unit: the column named in `id` and one
  or more numeric columns, each of which is an outcome.

- id:

  Name of the column of `outcome` that identifies the units. Default:
  the name given in `by`.

- by:

  Name of the unit column of `x` whose values `id` holds (default
  `"unit"`). The columns `actor`, `team`, `session` and `group` can be
  used when the units have them.

- measures:

  Names of the measures to correlate, from the thirteen of
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md); at least
  one, each named once. Default `RR`, `DET`, `L`, `ENTR`, `LAM` and
  `TT`.

- method:

  The correlation:

  - `"pearson"` (default): the product-moment correlation, with a
    confidence interval from Fisher's z transformation. It measures a
    linear relation and is sensitive to single extreme units.

  - `"spearman"`: the correlation of the ranks, for a relation that
    rises or falls without being linear. No interval is given.

  - `"kendall"`: Kendall's tau, also based on ranks and less affected by
    ties. No interval is given.

- ci:

  Confidence level of the interval; between 0 and 1 (default 0.95).

- digits:

  Number of decimals in the returned table (default 2).

## Value

A data frame of class `dynrqa_table`, one row per outcome and measure,
with the columns:

- `outcome`:

  character: the outcome column.

- `measure`:

  character: the recurrence measure.

- `n`:

  integer: the units (values of `by`) with both a measure and an
  outcome.

- `r`:

  numeric: the correlation, from -1 to 1. It is `NA` with fewer than
  three units, or when the measure or the outcome does not vary.

- `lower`, `upper`:

  numeric: the bounds of the confidence interval of a Pearson
  correlation. They are `NA` with fewer than four units, for the rank
  correlations and where no test is given.

- `p`:

  numeric: the p-value of the test that the correlation is 0, two-sided
  and never rounded. The rank correlations use the normal approximation.
  It is `NA` where `r` is `NA` and where no test is given.

## Details

The outcome is matched to the units through `by`. When several units
share one value of `by`, for example several sessions of one actor or
several pairs of one team, their measures are averaged first, so that
each value of `by` enters the correlation once. A
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
result gives each unit the mean of its windows. Units without an
outcome, and units in which a measure is undefined, are left out; `n`
reports how many entered.

The test and the interval are those of
[`stats::cor.test()`](https://rdrr.io/r/stats/cor.test.html). They
assume independent units. The pairs of a cross-recurrence result that
share a participant are not independent: the correlation is then given
without test and interval.

The p-values are not adjusted for the number of measures and outcomes
that are tested;
[`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) adjusts
them.

## Errors

- `dynrqa_missing_column`:

  `id` is not a column of `outcome`, `by` is not a unit column of `x`,
  or the result lacks one of the measures.

- `dynrqa_bad_input`:

  `outcome` has no numeric column, a unit appears in more than one of
  its rows, none of its units is in `x`, or another argument is invalid.

## References

Landfair, J. T., Peel, M. A., Johnson, C. J., Amazeen, P. G., & Cooke,
N. J. (2026). Applications of categorical recurrence quantification
analysis to communications in teams: Lessons learned and best practices.
*Journal of Cognitive Engineering and Decision Making*.
[doi:10.1177/15553434261494809](https://doi.org/10.1177/15553434261494809)

## See also

[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
and
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
for differences between groups;
[summary()](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
table of measures per unit.

## Examples

``` r
# Recurrence of the motivation ratings of each learner
fit <- rqa(regulation_diary,
  actor = "name", value = "Motivation", order = "occasion",
  target_rr = 10
)

# Outcome: the mean self-efficacy rating of each learner
efficacy <- aggregate(Efficacy ~ name, data = regulation_diary, FUN = mean)

# The radius fixes the recurrence rate, so the line measures are used
outcome_correlations(fit, efficacy, id = "name",
                     measures = c("DET", "L", "LAM", "TT"))
#>   outcome measure  n     r lower upper          p
#>  Efficacy     DET 10 -0.55 -0.88  0.12 0.09684064
#>  Efficacy       L 10  0.20 -0.49  0.74 0.58169919
#>  Efficacy     LAM 10 -0.43 -0.83  0.28 0.22081215
#>  Efficacy      TT 10 -0.33 -0.80  0.38 0.34724818
```
