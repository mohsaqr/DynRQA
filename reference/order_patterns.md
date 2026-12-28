# Order patterns of a continuous series

Order patterns describe a continuous series through the rank order of
neighbouring values. The order pattern of a delay vector records which
of its values are larger, and in an order-pattern recurrence plot two
time points recur when their patterns are equal (Bandt & Pompe 2002;
Groth 2005; Marwan et al. 2007). A pattern is unchanged by any
increasing transformation of the data, such as a change of unit or a
logarithm. The plot is therefore unchanged by such transformations and
little affected by slow drift, and it requires no radius.

`order_patterns()` replaces every delay vector of a continuous series by
its order pattern. The result provides the sequence of patterns, which
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) analyses as
categorical data to give the order-pattern recurrence analysis.

## Usage

``` r
order_patterns(
  data,
  actor = NULL,
  action = NULL,
  value = NULL,
  time = NULL,
  session = NULL,
  order = NULL,
  group = NULL,
  time_threshold = 900,
  embed = 3L,
  delay = 1L,
  ties = c("first", "equal")
)

# S3 method for class 'dynrqa_patterns'
plot(x, unit = NULL, digits = 2L, ...)
```

## Arguments

- data:

  A numeric vector or time series, or several numeric sequences in any
  form that [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md)
  accepts.

- actor, session:

  Names of the columns identifying the sequences of a long log. In wide
  data, `actor` names a column that labels the rows.

- action, value:

  Name of the column holding the states or values of a long log. The two
  arguments are equivalent, and one of them is given.

- time:

  Optional. Name of the column of event times. It orders the events and,
  without `session`, separates sequences at long gaps.

- order:

  Optional. Name of a column giving the order of the events. It takes
  the place of `time` for ordering.

- group:

  Optional. Names of the columns to analyse by. Each sequence is divided
  into one sequence per group value, as in
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

- time_threshold:

  Gap in seconds that starts a new sequence. Default 900.

- embed:

  Number of values in a pattern; an integer from 2 to 9. Default 3.

- delay:

  Time steps between the values of a pattern; a positive integer.
  Default 1.

- ties:

  Rule for equal values: `"first"` (default) or `"equal"`. See *Ties*.

- x:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  table that `order_patterns()` returned.

- unit:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): the
  label of the unit to draw. `NULL` (default) draws the first unit of
  the table.

- digits:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): number
  of decimals of the shares. Default 2.

- ...:

  Not used.

## Value

For a numeric vector or a univariate `ts`: a character vector of
patterns, one per delay vector, ready for
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) as
categorical data.

For any other input: a data frame of class `dynrqa_table`, one row per
sequence and delay vector, with the columns

- `unit`:

  character: the label of the sequence. The columns `actor`, `session`
  and `group` follow when the input has them.

- `position`:

  integer: the time index at which the delay vector starts.

- `pattern`:

  character: the order pattern.

It goes into [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md)
with `actor = "unit"` and `action = "pattern"`.

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the share
of each order pattern in one unit and returns `NULL` invisibly.

## Details

Let \\(m\\) be `embed` and \\(\tau\\) be `delay`. The delay vector at
time \\(t\\) is \$\$(x_t, \\; x\_{t + \tau}, \\; \ldots, \\; x\_{t +
(m - 1) \tau}),\$\$ as in
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md). A pattern
is written as the ranks of these values in time order, with 1 for the
smallest. The pattern `"123"` is a rise, `"321"` is a fall, and `"132"`
is low, high, middle. There are \\(m!\\) patterns without ties, and a
series of \\(n\\) values gives \\(n - (m - 1) \tau\\) patterns. A delay
vector with a missing value has the pattern `NA`.

## Ties

Equal values in a delay vector require a rule, which `ties` selects. The
rule `"first"` ranks the earlier of two equal values lower, as Bandt and
Pompe (2002) do, so that the patterns remain the \\(m!\\) permutations.
The rule `"equal"` gives equal values the same rank, as in `"112"` or
`"121"`. It distinguishes a plateau from a rise (Bian et al. 2012) and
produces more patterns. The two rules agree for data without ties. Ties
are identified by equality of the stored data values.

## Conditions

- `dynrqa_bad_input`:

  A sequence is not numeric.

- `dynrqa_not_univariate`:

  A sequence has several variables.

- `dynrqa_too_short`:

  A sequence has fewer values than one delay vector, which holds
  \\((m - 1) \tau + 1\\).

The conditions for reading the data are those of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

## References

Bandt, C., & Pompe, B. (2002). Permutation entropy: A natural complexity
measure for time series. *Physical Review Letters, 88*(17), 174102.
[doi:10.1103/PhysRevLett.88.174102](https://doi.org/10.1103/PhysRevLett.88.174102)

Bian, C., Qin, C., Ma, Q. D. Y., & Shen, Q. (2012). Modified
permutation-entropy analysis of heartbeat dynamics. *Physical Review E,
85*(2), 021906.
[doi:10.1103/PhysRevE.85.021906](https://doi.org/10.1103/PhysRevE.85.021906)

Groth, A. (2005). Visualization of coupling in time series by order
recurrence plots. *Physical Review E, 72*(4), 046220.
[doi:10.1103/PhysRevE.72.046220](https://doi.org/10.1103/PhysRevE.72.046220)

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) and
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) to
analyse the patterns.
[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
for the recurrence of each pattern.

## Examples

``` r
# One series: a vector of patterns, analysed as categorical data.
patterns <- order_patterns(sunspot.year, embed = 3)
head(patterns)
#> [1] "123" "123" "123" "123" "231" "321"
sun <- rqa(patterns, type = "categorical")
summary(sun)
#>  unit   n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR
#>     1 287 32.21 87.59   7085  287 3.28 1.52  0.54 95.53 4.12   10  2.72   0  1.68

# Several sequences: one row per sequence and delay vector.
steps <- order_patterns(regulation_diary,
  actor = "name", value = "Motivation", order = "occasion", embed = 3
)
steps
#>   unit actor position pattern
#>  Amara Amara        1     321
#>  Amara Amara        2     321
#>  Amara Amara        3     312
#>  Amara Amara        4     231
#>  Amara Amara        5     312
#>  Amara Amara        6     231
#>  Amara Amara        7     312
#>  Amara Amara        8     123
#>  Amara Amara        9     132
#>  Amara Amara       10     312
#> # ... 755 more rows: print(x, n = Inf) shows them all.
diary <- rqa(steps, actor = "unit", action = "pattern")
summary(diary)
#>    unit  actor  n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>   Amara  Amara 77 18.00 63.07    223   77 3.02 1.14  0.59  7.12 2.00    2  3.50 0.01     0
#>   Aroha  Aroha 77 17.36 61.52    225   77 2.81 0.87  0.45 24.49 2.47    3  3.54 0.01  0.69
#>  Dmitri Dmitri 77 18.13 62.98    207   77 3.27 1.30  0.63 26.23 2.15    3  3.47 0.01  0.43
#>   Kenji  Kenji 76 17.00 69.45    241   76 2.83 0.99  0.55 11.81 2.00    2  4.08 0.01     0
#>    Kofi   Kofi 76 17.07 68.56    233   76 2.90 1.05  0.59 21.50 2.00    2  4.02 0.01     0
#>   Leila  Leila 76 17.83 69.51    223   76 3.21 1.29  0.72 10.29 2.41    3  3.90 0.01  0.68
#>  Nayeli Nayeli 77 17.90 56.27    199   77 3.00 1.06  0.55 19.89 2.18    3  3.14 0.01  0.46
#>   Priya  Priya 76 16.93 64.21    219   76 2.87 0.99  0.62 14.11 2.26    3  3.79 0.01  0.58
#>    Sven   Sven 76 16.83 59.47    209   76 2.77 0.85  0.53 15.43 2.21    3  3.53 0.01  0.51
#>   Tariq  Tariq 77 17.93 59.74    225   77 2.82 0.96  0.54  5.64 2.50    3  3.33 0.01  0.69
```
