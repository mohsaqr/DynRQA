# Recurrence quantification of categorical sequences

Recurrence quantification analysis captures how a sequence returns to
states it has visited before. In a categorical sequence, two positions
recur when they hold the same state. A recurrence plot marks every such
pair, and the measures summarize how many pairs recur and whether the
recurrences form lines, which indicate repeated runs of states or one
state held over consecutive positions.

In this vignette, 200 students each contribute one sequence of coded
regulation actions. Each sequence is analysed separately, and its
recurrence is described state by state. A surrogate test and a
comparison of high and low achievers follow. A closing section analyses
a continuous series as categories of order.

## Data

`group_regulation_long` has one row per coded action: 27,533 regulation
actions of 2,000 students working in 200 teams of ten.
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) requires a
sequence identifier, the states and an ordering variable.

- **Student:** `Actor` identifies the sequence of each student.
- **State:** `Action`, one of nine regulation actions: `adapt`,
  `cohesion`, `consensus`, `coregulate`, `discuss`, `emotion`,
  `monitor`, `plan` and `synthesis`.
- **Order:** `Time` is the time stamp of each action.
- **Group:** `Achiever` is the achievement level of the student,
  `"High"` or `"Low"`. `Group` identifies the team and `Course` the
  course.

Teams 1 to 100 consist of high achievers and teams 101 to 200 of low
achievers. This vignette uses ten teams of each kind, saved as `teams`.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
`teams`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``group_regulation_long``, ``Group`` ``<=`` ``10`` ``|`` ``Group`` ``>`` ``190``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``teams``)`\
`#>   Actor Achiever Group Course                Time    Action`\
`#> 1     1     High     1      A 2025-01-01 10:27:07  cohesion`\
`#> 2     1     High     1      A 2025-01-01 10:35:20 consensus`\
`#> 3     1     High     1      A 2025-01-01 10:42:18   discuss`\
`#> 4     1     High     1      A 2025-01-01 10:50:00 synthesis`\
`#> 5     1     High     1      A 2025-01-01 10:52:25     adapt`\
`#> 6     1     High     1      A 2025-01-01 10:57:31 consensus`

The subset has 2,670 actions from 200 students. The sequences are short:
the median is 13 actions, the shortest sequence has 2 and the longest
26. Measures of sequences this short are imprecise, and the readings
below are limited accordingly.

## Fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) reads the
long data through `actor`, `action` and `time` and returns the measures
of Marwan et al. (2007) for each student. The `group` argument carries
the achievement level into the results as the column `group`. `n` is the
number of actions. `RR` is the percentage of pairs of positions that
recur. `DET` (determinism) is the percentage of recurrent points on
diagonal lines of at least two points, which form when a run of actions
is repeated in the same order. `LAM` (laminarity) is the same percentage
for vertical lines, which form when one action is repeated on
consecutive positions.
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns.

\
`fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``teams``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``, group ``=`` ``"Achiever"``)`\
`fit`\
`#>  unit actor group  n    RR    DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>     1     1  High  8 21.88  57.14      1    8  8.00    0    NA     0   NA   NA  2.61 0.12    NA`\
`#>     2     2  High  7 18.37  77.78      1    7  7.00    0    NA     0   NA   NA  4.23 0.14    NA`\
`#>     3     3  High 26 19.82  49.25     15   26  4.40 1.25  0.90 11.94 2.00    2  2.48 0.04     0`\
`#>     4     4  High 12 16.67  50.00      1   12 12.00    0    NA 25.00 2.00    2  3.00 0.08     0`\
`#>     5     5  High  3 33.33 100.00      1    3  3.00    0    NA     0   NA   NA  3.00 0.33    NA`\
`#>     6     6  High 18 37.04  71.67     31   18  2.77 0.75  0.54 75.00 3.00    5  1.94 0.06  0.64`\
`#>     7     7  High  3 33.33 100.00      1    3  3.00    0    NA     0   NA   NA  3.00 0.33    NA`\
`#>     8     8  High 25 25.76  42.86     21   25  3.29 0.50  0.46 31.06 2.00    2  1.66 0.04     0`\
`#>     9     9  High  2 50.00 100.00      1    2  2.00    0    NA     0   NA   NA  2.00 0.50    NA`\
`#>    10    10  High  4 25.00 100.00      1    4  4.00    0    NA     0   NA   NA  4.00 0.25    NA`\
`#> # ... 190 more rows: summary() returns them all.`

The fit has 200 sequences, one per student. Every position recurs with
itself, and this main diagonal is kept by default (`theiler = 0`), so
`maxL` equals `n`. Students 5, 7, 9 and 10 have two to four actions that
all differ. The main diagonal is their only line, which gives a `DET` of
100.

## Recurrence plot

The recurrence plot of one student, selected with `unit`, shows where
the recurrences fall. Both axes are the position in the sequence. With
`style = "states"`, the sequence is drawn along both axes as tiles
labelled with the first letters of each action, and each recurrent cell
takes the colour of the action that recurs there.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"1"``, style ``=`` ``"states"``)`

![](vignette-categorical_files/figure-html/plot-states-1.png)

Student 1 has eight actions. `consensus` occurs at positions 2, 6 and 8,
and the nine cells where these positions meet carry its colour. Every
other action occurs once and fills one cell on the main diagonal.

## Recurrence by state

The
[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
function splits the recurrence of each student by state. `occurrences`
is the number of positions with the state, `points` the number of
recurrent points it contributes, and `share` its percentage of the
student’s recurrent points. `DET` and `LAM` are the percentages of the
state’s points on diagonal and on vertical lines, and `TT` is the mean
length of its vertical lines.

\
`states`` ``<-`` `[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``fit``)`\
`states`\
`#>  unit actor group     state occurrences points share    DET LAM TT`\
`#>     1     1  High  cohesion           1      1  7.14 100.00   0 NA`\
`#>     1     1  High consensus           3      9 64.29  33.33   0 NA`\
`#>     1     1  High   discuss           1      1  7.14 100.00   0 NA`\
`#>     1     1  High synthesis           1      1  7.14 100.00   0 NA`\
`#>     1     1  High     adapt           1      1  7.14 100.00   0 NA`\
`#>     1     1  High      plan           1      1  7.14 100.00   0 NA`\
`#>     2     2  High      plan           1      1 11.11 100.00   0 NA`\
`#>     2     2  High   emotion           2      4 44.44  50.00   0 NA`\
`#>     2     2  High consensus           1      1 11.11 100.00   0 NA`\
`#>     2     2  High   discuss           1      1 11.11 100.00   0 NA`\
`#> # ... 1068 more rows: print(x, n = Inf) shows them all.`

For student 1, `consensus` occurs three times and contributes 9 of the
14 recurrent points, a share of 64.29. Three of its nine points lie on
the main diagonal, which gives its `DET` of 33.33. `LAM` is 0 for every
state of this student because no action is repeated on consecutive
positions.

## Recurrence times

The
[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
function reports the number of steps between successive occurrences of
each state. `returns` is the number of these times, one fewer than
`occurrences`, and `mean`, `median`, `sd`, `min` and `max` describe
them. A state that occurs once has no return, and its row is `NA`.

\
`times`` ``<-`` `[`recurrence_times`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)`(``fit``)`\
`times`\
`#>  unit actor group     state occurrences returns mean median   sd min max`\
`#>     1     1  High  cohesion           1       0   NA     NA   NA  NA  NA`\
`#>     1     1  High consensus           3       2 3.00   3.00 1.41   2   4`\
`#>     1     1  High   discuss           1       0   NA     NA   NA  NA  NA`\
`#>     1     1  High synthesis           1       0   NA     NA   NA  NA  NA`\
`#>     1     1  High     adapt           1       0   NA     NA   NA  NA  NA`\
`#>     1     1  High      plan           1       0   NA     NA   NA  NA  NA`\
`#>     2     2  High      plan           1       0   NA     NA   NA  NA  NA`\
`#>     2     2  High   emotion           2       1 5.00   5.00   NA   5   5`\
`#>     2     2  High consensus           1       0   NA     NA   NA  NA  NA`\
`#>     2     2  High   discuss           1       0   NA     NA   NA  NA  NA`\
`#> # ... 1068 more rows: print(x, n = Inf) shows them all.`

Student 1 returns to `consensus` twice, after 4 and after 2 steps, a
mean of 3.00. Student 2 has one return, to `emotion` after 5 steps, so
the standard deviation is undefined. Of the 1,078 rows, 448 have no
return.

## Heterogeneous recurrence

The
[`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
function describes how a sequence returns to each state (Yang & Chen,
2014). Each position receives an address that encodes the states before
it, the most recent ones counting most. For each state, the function
summarizes the distances between the addresses of all pairs of its
occurrences. Small distances indicate that the state was reached through
similar histories. `HRR` is the percentage of the recurrence plot filled
by the state, and the columns from `mean` to `iqr` describe the
distances;
[`?heterogeneous`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
defines each of them.

The addresses depend on the order in which the states are coded, by
default their order of first appearance across the students. The nine
actions have no natural order, so the values hold for this coding. The
`states` argument sets another.

\
`returns`` ``<-`` `[`heterogeneous`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)`(``fit``)`\
`returns`\
`#>  unit actor group     state occurrences   HRR mean variance skewness kurtosis entropy gini divergence median  iqr`\
`#>     1     1  High  cohesion           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     1     1  High consensus           3 14.06 1.59     0.32    -0.54     1.50    1.58 0.67          0   1.82 0.66`\
`#>     1     1  High   discuss           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     1     1  High synthesis           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     1     1  High     adapt           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     1     1  High      plan           1  1.56   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     2     2  High consensus           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     2     2  High   discuss           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     2     2  High synthesis           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#>     2     2  High     adapt           1  2.04   NA       NA       NA       NA      NA   NA         NA     NA   NA`\
`#> # ... 1068 more rows: print(x, n = Inf) shows them all.`

A state that occurs once has no pair of occurrences, so its distance
measures are `NA`, as in nine of the ten rows shown. For student 1, the
three occurrences of `consensus` give three distances with a mean of
1.59.

## Block entropy

When an action is repeated on consecutive positions, the recurrent
points of a categorical plot form rectangular blocks. The
[`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)
function computes `catH`, the entropy of the areas of these blocks
(Leonardi, 2018), as defined in the `crqa` package (Coco et al., 2021).
`blocks` is the number of blocks with more than one point. `catH` is 0
when all blocks have the same area and grows with the variety of areas.
It is `NA` for a student without such a block.

\
`blocks`` ``<-`` `[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``fit``)`\
`blocks`\
`#>  unit actor group blocks catH`\
`#>     1     1  High      0   NA`\
`#>     2     2  High      0   NA`\
`#>     3     3  High     10 0.50`\
`#>     4     4  High      3 0.64`\
`#>     5     5  High      0   NA`\
`#>     6     6  High     15 1.51`\
`#>     7     7  High      0   NA`\
`#>     8     8  High     35 0.41`\
`#>     9     9  High      0   NA`\
`#>    10    10  High      0   NA`\
`#> # ... 190 more rows: print(x, n = Inf) shows them all.`

Student 6 has 15 blocks and a `catH` of 1.51, and 56 of the 200 students
have no block of more than one point. The recurrence plot of student 6
shows the blocks.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"6"``, style ``=`` ``"states"``)`

![](vignette-categorical_files/figure-html/plot-blocks-1.png)

`plan` is repeated in runs of two, five and two positions, and the
blocks lie where the occurrences of `plan` meet.

## Surrogate test

The
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
function compares each measure with its values in surrogate sequences
(Theiler et al., 1992). With `method = "markov"`, each surrogate is a
random sequence with the same transition counts, first state and last
state as the sequence of the student (Altschul & Erickson, 1985). Under
first-order dependence, in which an action depends only on the action
before it, all such sequences are equally likely, so a measure that
differs from the surrogates reflects structure beyond that dependence.
[`summary()`](https://rdrr.io/r/base/summary.html) returns one row per
student for the measures named in `measures`. `observed` is the value of
the fit, `surrogate_mean` and `surrogate_sd` describe the `iter`
surrogates, and `p_adjusted` corrects `p` for the 200 tests with the
Benjamini-Hochberg method.

\
`null`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"markov"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`det_test`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``null``, measures ``=`` ``"DET"``)`\
`det_test`\
`#>  unit actor group measure observed surrogate_mean surrogate_sd     z surrogates     p p_adjusted`\
`#>     1     1  High     DET    57.14          57.14            0    NA        199 1.000          1`\
`#>     2     2  High     DET    77.78          77.78            0    NA        199 1.000          1`\
`#>     3     3  High     DET    49.25          53.61         1.76 -2.47        199 0.035          1`\
`#>     4     4  High     DET    50.00          50.00            0    NA        199 1.000          1`\
`#>     5     5  High     DET   100.00         100.00            0    NA        199 1.000          1`\
`#>     6     6  High     DET    71.67          68.09         2.48  1.44        199 0.155          1`\
`#>     7     7  High     DET   100.00         100.00            0    NA        199 1.000          1`\
`#>     8     8  High     DET    42.86          43.44         1.38 -0.42        199 1.000          1`\
`#>     9     9  High     DET   100.00         100.00            0    NA        199 1.000          1`\
`#>    10    10  High     DET   100.00         100.00            0    NA        199 1.000          1`\
`#> # ... 190 more rows: print(x, n = Inf) shows them all.`

For 103 of the 200 students, all 199 surrogates have the observed `DET`
(`surrogate_sd` is 0), so `z` is undefined and `p` is 1. Student 3 has
an unadjusted `p` of 0.035, and 4 students have one below 0.05. After
adjustment the smallest value is 1, so the test rejects for no student.
Sequences with a median of 13 actions leave the test little power.

## Group summaries

The
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
function summarizes the measures named in `measures` by group. The
measures are computed per student and then averaged. `n` is the number
of students used and `n_blocks` the number of resampled units, here the
students. `mean` and `sd` describe the group, and `lower` and `upper`
are the bounds of a 95% bootstrap percentile interval of the mean, from
`iter` resamples.

\
`groups`` ``<-`` `[`group_measures`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)`(``fit``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"RR"``, ``"DET"``, ``"L"``, ``"LAM"``, ``"TT"``)``, iter ``=`` ``1000``, seed ``=`` ``1``)`\
`groups`\
`#>  group measure   n n_blocks  mean    sd lower upper`\
`#>   High      RR 100      100 29.63 17.35 26.29 33.06`\
`#>   High     DET 100      100 61.76 18.85 58.11 65.90`\
`#>   High       L 100      100  4.21  1.81  3.85  4.60`\
`#>   High     LAM 100      100 28.80 28.46 23.36 34.54`\
`#>   High      TT  69       69  2.32  0.65  2.18  2.49`\
`#>    Low      RR 100      100 28.13 14.07 25.48 31.03`\
`#>    Low     DET 100      100 63.80 16.34 60.64 67.09`\
`#>    Low       L 100      100  4.64  2.30  4.21  5.15`\
`#>    Low     LAM 100      100 33.98 26.98 29.00 39.21`\
`#>    Low      TT  75       75  2.40  0.73  2.25  2.59`

`TT` is based on 69 and 75 students because it is undefined for a
student without a vertical line. The intervals of the two groups overlap
on every measure.

## Group comparison

The
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
function compares each measure between the groups. `mean_a` and `mean_b`
are the group means, and `difference` is the first minus the second,
with a bootstrap interval in `ci_lower` and `ci_upper`. `g` is Hedges’ g
(Hedges, 1981), the standardized difference, with its interval in
`g_lower` and `g_upper`. `p` comes from a permutation test that
reassigns the students to the groups `permutations` times, and
`p_adjusted` applies the Benjamini-Hochberg correction over the rows.
`effect_size` is the difference divided by the standard deviation of the
permuted differences.

\
`comparison`` ``<-`` `[`compared`](https://pak.dynasite.org/DynRQA/reference/compared.md)`(``fit``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"RR"``, ``"DET"``, ``"L"``, ``"LAM"``, ``"TT"``)``, iter ``=`` ``1000``, seed ``=`` ``1``)`\
`comparison`\
`#>  measure group_a group_b n_a n_b n_blocks_a n_blocks_b mean_a mean_b difference ci_lower ci_upper     g g_lower g_upper effect_size permutations         p p_adjusted`\
`#>       RR    High     Low 100 100        100        100  29.63  28.13       1.49    -2.87     5.91  0.09   -0.20    0.36        0.67         1000 0.5074925  0.5074925`\
`#>      DET    High     Low 100 100        100        100  61.76  63.80      -2.04    -6.78     2.64 -0.12   -0.40    0.14       -0.83         1000 0.3886114  0.5074925`\
`#>        L    High     Low 100 100        100        100   4.21   4.64      -0.43    -1.01     0.11 -0.21   -0.46    0.06       -1.50         1000 0.1348651  0.4445554`\
`#>      LAM    High     Low 100 100        100        100  28.80  33.98      -5.18   -12.97     1.93 -0.19   -0.49    0.07       -1.32         1000 0.1778222  0.4445554`\
`#>       TT    High     Low  69  75         69         75   2.32   2.40      -0.08    -0.31     0.15 -0.12   -0.44    0.22       -0.74         1000 0.4685315  0.5074925`

Hedges’ g lies between -0.21 and 0.09, every interval includes 0, and
the smallest adjusted `p` is 0.445. The comparison shows no difference
between high and low achievers on any of the five measures in these
twenty teams.

The plot shows Hedges’ g of each measure with its interval. A filled
marker indicates an adjusted `p` below 0.05, and all five markers are
open.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``comparison``)`

![](vignette-categorical_files/figure-html/plot-comparison-1.png)

## Order patterns of a continuous series

A continuous series can be analysed with the same verbs after its values
are replaced by categories of order. The
[`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)
function replaces every run of `embed` consecutive values by its order
pattern, the ranks of the values in time order (Bandt & Pompe, 2002):
`"123"` is a rise and `"321"` a fall. Of two equal values, the earlier
one ranks lower (`ties = "first"`). Two positions recur when they have
the same pattern (Groth, 2005), so no radius is needed. In
`regulation_diary`, ten learners each have 78 or 79 `Motivation` scores.

\
`patterns`` ``<-`` `[`order_patterns`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                           order ``=`` ``"occasion"``, embed ``=`` ``3``)`\
`patterns`\
`#>   unit actor position pattern`\
`#>  Amara Amara        1     321`\
`#>  Amara Amara        2     321`\
`#>  Amara Amara        3     312`\
`#>  Amara Amara        4     231`\
`#>  Amara Amara        5     312`\
`#>  Amara Amara        6     231`\
`#>  Amara Amara        7     312`\
`#>  Amara Amara        8     123`\
`#>  Amara Amara        9     132`\
`#>  Amara Amara       10     312`\
`#> # ... 755 more rows: print(x, n = Inf) shows them all.`

The result has one row per learner and pattern, 765 in all. `position`
is the occasion at which the pattern starts. A series of 78 or 79 scores
gives 76 or 77 patterns. The table is passed to
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) with
`actor = "unit"` and `action = "pattern"`.

\
`pattern_fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``patterns``, actor ``=`` ``"unit"``, action ``=`` ``"pattern"``)`\
`pattern_fit`\
`#>    unit  actor  n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Amara  Amara 77 18.00 63.07    223   77 3.02 1.14  0.59  7.12 2.00    2  3.50 0.01     0`\
`#>   Aroha  Aroha 77 17.36 61.52    225   77 2.81 0.87  0.45 24.49 2.47    3  3.54 0.01  0.69`\
`#>  Dmitri Dmitri 77 18.13 62.98    207   77 3.27 1.30  0.63 26.23 2.15    3  3.47 0.01  0.43`\
`#>   Kenji  Kenji 76 17.00 69.45    241   76 2.83 0.99  0.55 11.81 2.00    2  4.08 0.01     0`\
`#>    Kofi   Kofi 76 17.07 68.56    233   76 2.90 1.05  0.59 21.50 2.00    2  4.02 0.01     0`\
`#>   Leila  Leila 76 17.83 69.51    223   76 3.21 1.29  0.72 10.29 2.41    3  3.90 0.01  0.68`\
`#>  Nayeli Nayeli 77 17.90 56.27    199   77 3.00 1.06  0.55 19.89 2.18    3  3.14 0.01  0.46`\
`#>   Priya  Priya 76 16.93 64.21    219   76 2.87 0.99  0.62 14.11 2.26    3  3.79 0.01  0.58`\
`#>    Sven   Sven 76 16.83 59.47    209   76 2.77 0.85  0.53 15.43 2.21    3  3.53 0.01  0.51`\
`#>   Tariq  Tariq 77 17.93 59.74    225   77 2.82 0.96  0.54  5.64 2.50    3  3.33 0.01  0.69`

With six possible patterns, `RR` lies between 16.83 and 18.13 for the
ten learners, and `DET` between 56.27 and 69.51. The verbs of the
earlier sections apply to `pattern_fit` as to any categorical fit.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``                         ``# the measures, one row per student`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``null``)``                        ``# the surrogate test of every measure`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``comparison``)``                  ``# the comparison as a data frame`\
[`print`](https://rdrr.io/r/base/print.html)`(``states``, n ``=`` ``20``)``                ``# more rows of any table`\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``, unit ``=`` ``"6"``)``        ``# diagonal and vertical lines of one student`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``)``                     ``# gaps between recurrences`\
[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``pattern_fit``)``        ``# recurrence of each order pattern`\
[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``pattern_fit``)``           ``# block entropy of the pattern plots`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"6"``, style ``=`` ``"sequence"``)``             ``# one colour, with the sequence on both axes`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"lines"``, unit ``=`` ``"6"``)``                 ``# distribution of line lengths`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"metrics"``, measure ``=`` ``"DET"``)``          ``# one measure across students, by group`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``null``, measure ``=`` ``"DET"``, unit ``=`` ``"3"``)``               ``# surrogate values of one student`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pattern_fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"states"``)``   ``# pattern plot of one learner`\
\
`# Other settings`\
[`heterogeneous`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)`(``fit``, order ``=`` ``2``)``                            ``# returns to pairs of consecutive states`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)``        ``# surrogates that keep only the state frequencies`\
[`group_measures`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)`(``fit``, measures ``=`` ``"DET"``, interval ``=`` ``"bca"``, seed ``=`` ``1``)``   ``# bias-corrected and accelerated interval`\
[`compared`](https://pak.dynasite.org/DynRQA/reference/compared.md)`(``fit``, measures ``=`` ``"DET"``, interval ``=`` ``"bca"``, seed ``=`` ``1``)``      ``# the same interval for the comparison`

## Assumptions

- The sequences are short, with a median of 13 actions and 76 of 200
  students below ten. The measures are imprecise and the tests have
  little power.
- Two actions recur only when they carry the same code, so every result
  depends on the nine categories.
- The main diagonal is kept (`theiler = 0`). A sequence without a
  repeated action has a `DET` of 100.
- The measures depend on the length of a sequence (Thaikkandi & Sharika,
  2023), and the group results average sequences of different lengths.
- The comparison treats the students as independent. Their teams of ten
  are left out of the model.
- Heterogeneous recurrence depends on the order in which the states are
  coded.
- Consecutive order patterns share two values, so a pattern limits the
  patterns that can follow it.

## References

Altschul, S. F., & Erickson, B. W. (1985). Significance of nucleotide
sequence alignments: A method for random sequence permutation that
preserves dinucleotide and codon usage. *Molecular Biology and
Evolution, 2*(6), 526-538.

Bandt, C., & Pompe, B. (2002). Permutation entropy: A natural complexity
measure for time series. *Physical Review Letters, 88*(17), 174102.

Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.

Groth, A. (2005). Visualization of coupling in time series by order
recurrence plots. *Physical Review E, 72*(4), 046220.

Hedges, L. V. (1981). Distribution theory for Glass’s estimator of
effect size and related estimators. *Journal of Educational Statistics,
6*(2), 107-128.

Leonardi, G. (2018). A method for the computation of entropy in the
recurrence quantification analysis of categorical time series. *Physica
A: Statistical Mechanics and its Applications, 512*, 824-836.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Thaikkandi, S., & Sharika, K. M. (2023). Analyzing time series of
unequal durations using multidimensional recurrence quantification
analysis (MdRQA): validation and implementation using Python. *arXiv*,
2307.11675.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.

Yang, H., & Chen, Y. (2014). Heterogeneous recurrence monitoring and
control of nonlinear stochastic processes. *Chaos, 24*(1), 013138.
