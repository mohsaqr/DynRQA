# Recurrence across several series

Recurrence quantification analysis captures how a time series returns to
values it has taken before. With several series, the same measures
describe whether two occasions that are alike in one series are also
alike in another, and whether one series repeats another after a delay.

In this vignette, the person is the unit of the analysis. Ten learners
each contribute six scales, and the larger part examines whether the
scales of one person recur together. Pairs of learners are then compared
on one scale. A shorter part turns to the members of two teams, whose
sequences of coded actions are short.

## Data

`regulation_diary` has one row per person and occasion: 785 rows from
ten learners, with 78 or 79 occasions each. The functions for several
series require a person identifier, an ordering variable and two or more
values.

- **Person:** `name` identifies the series of each learner. The names
  are pseudonyms.
- **Order:** `occasion` numbers the answers of each person from 1. The
  data carry no dates, so time is counted in occasions.
- **Values:** six self-report scales scored from 0 to 100: `Motivation`,
  `Enjoyment`, `Anxiety`, `Efficacy`, `Effort` and `Regulation`.

One value of `Efficacy` and one of `Regulation` are missing;
[`?regulation_diary`](https://pak.dynasite.org/DynRQA/reference/regulation_diary.md)
gives the source. The team data are described in their own section.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
[`head`](https://rdrr.io/r/utils/head.html)`(``regulation_diary``)`\
`#>    name occasion Motivation Enjoyment  Anxiety  Efficacy   Effort Regulation`\
`#> 1 Amara        1   92.53731  46.77419 28.57143 100.00000 83.56164   74.07407`\
`#> 2 Amara        2   79.10448  45.16129 20.40816  92.72727 94.52055   51.85185`\
`#> 3 Amara        3   76.11940  59.67742 69.38776  70.90909 58.90411   57.40741`\
`#> 4 Amara        4   68.65672  64.51613 53.06122  65.45455 63.01370   46.29630`\
`#> 5 Amara        5   74.62687  83.87097 16.32653  50.90909  0.00000   50.00000`\
`#> 6 Amara        6   67.16418  56.45161 53.06122  63.63636 61.64384    0.00000`

## One distance over the scales

The [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) function
treats the scales named in `value` as one series with several dimensions
(Wallot et al., 2016). Two occasions recur when the distance between
their whole sets of scores is at most the radius. The
`normalize = "zscore"` argument standardizes each scale of each person
with its own mean and standard deviation, and `target_rr` gives each
person the smallest radius at which 10% of the pairs recur. The columns
are the measures of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

\
`md_fit`` ``<-`` `[`md`](https://pak.dynasite.org/DynRQA/reference/md.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``)``,`\
`                 order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`md_fit`\
`#>    unit  actor               members  n radius    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Amara  Amara Motivation, Enjoyment 79   0.60 10.05 29.51     53   79 3.49 0.25  0.23 13.56 2.36    3  2.94 0.01  0.65`\
`#>   Aroha  Aroha Motivation, Enjoyment 79   0.48 10.14 30.17     53   79 3.60 0.52  0.37 30.81 2.22    3  2.97 0.01  0.52`\
`#>  Dmitri Dmitri Motivation, Enjoyment 79   0.49 10.08 20.19     25   79 5.08 0.17  0.24 19.87 2.12    3  2.00 0.01  0.36`\
`#>   Kenji  Kenji Motivation, Enjoyment 78   0.49 10.29 27.48     43   78 4.00 0.65  0.59 24.92 2.20    4  2.67 0.01  0.50`\
`#>    Kofi   Kofi Motivation, Enjoyment 78   0.62 10.03 30.82     49   78 3.84 0.76  0.55 29.02 2.19    4  3.07 0.01  0.49`\
`#>   Leila  Leila Motivation, Enjoyment 78   0.51 10.12 27.60     43   78 3.95 0.60  0.43 31.17 2.34    6  2.73 0.01  0.74`\
`#>  Nayeli Nayeli Motivation, Enjoyment 79   0.51 10.01 29.60     49   79 3.78 0.63  0.46 31.36 2.65    5  2.96 0.01  1.05`\
`#>   Priya  Priya Motivation, Enjoyment 78   0.48 10.22 31.51     53   78 3.70 0.73  0.52 34.24 3.04    5  3.08 0.01  1.30`\
`#>    Sven   Sven Motivation, Enjoyment 78   0.57 10.03 24.26     35   78 4.23 0.35  0.32 26.39 2.37    4  2.42 0.01  0.77`\
`#>   Tariq  Tariq Motivation, Enjoyment 79   0.09 10.53 37.29     75   79 3.27 0.66  0.48 42.92 2.31    4  3.54 0.01  0.68`

The radius lies between 0.48 and 0.62 for nine persons and is 0.09 for
Tariq. His `DET` of 37.29 is the highest; the others range from 20.19 to
31.51.

## Joint recurrence

The [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md)
function gives each scale its own radius, the smallest at which that
scale reaches the target rate (Romano et al., 2004). A pair of occasions
recurs jointly when it recurs in every scale. The column `radii` lists
the radius of each scale in the order of `members`, and `RR` is the
percentage of pairs that recur in both scales.

\
`joint_fit`` ``<-`` `[`joint`](https://pak.dynasite.org/DynRQA/reference/joint.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``)``,`\
`                       order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`joint_fit`\
`#>    unit  actor               members  n            radii   RR   DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Amara  Amara Motivation, Enjoyment 79   0.1596, 0.1477 2.61 50.92      3   79 27.67 0.64  0.92     0   NA   NA 19.50 0.01    NA`\
`#>   Aroha  Aroha Motivation, Enjoyment 79   0.1449, 0.1205 2.80 47.43      3   79 27.67 0.64  0.92 12.57 2.00    2 16.91 0.01     0`\
`#>  Dmitri Dmitri Motivation, Enjoyment 79   0.1607, 0.1671 3.03 41.80      1   79 79.00    0    NA     0   NA   NA 13.80 0.01    NA`\
`#>   Kenji  Kenji Motivation, Enjoyment 78   0.1084, 0.1742 2.76 46.43      1   78 78.00    0    NA  9.52 2.00    2 16.81 0.01     0`\
`#>    Kofi   Kofi Motivation, Enjoyment 78   0.1885, 0.1783 3.22 39.80      1   78 78.00    0    NA 10.20 2.00    2 12.35 0.01     0`\
`#>   Leila  Leila Motivation, Enjoyment 78 0.19300, 0.08458 2.93 43.82      1   78 78.00    0    NA  2.25 2.00    2 14.98 0.01     0`\
`#>  Nayeli Nayeli Motivation, Enjoyment 79   0.1315, 0.1359 2.45 51.63      1   79 79.00    0    NA 13.07 2.00    2 21.06 0.01     0`\
`#>   Priya  Priya Motivation, Enjoyment 78 0.09223, 0.06342 2.83 54.65      9   78 10.44 0.35  0.50 26.74 2.42    3 19.33 0.01  0.68`\
`#>    Sven   Sven Motivation, Enjoyment 78   0.1347, 0.1412 2.47 52.00      1   78 78.00    0    NA  2.67 2.00    2 21.09 0.01     0`\
`#>   Tariq  Tariq Motivation, Enjoyment 79 0.04708, 0.05077 9.09 34.04     53   79  3.64 0.60  0.43 37.74 2.21    3  3.75 0.01  0.51`

The joint `RR` lies between 2.45 and 3.22 for nine persons, so few of
the pairs that recur in one scale recur in the other. For Tariq it is
9.09. `NRLINE`, the number of diagonal lines, is 1 for six persons:
their only line is the main diagonal, which is kept by default
(`theiler = 0`), and their `DET` describes that line alone.

## Recurrence plot

The recurrence plot of one person, selected with `unit`, shows the pairs
of occasions that recur in both scales. Both axes are the occasion
number.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joint_fit``, unit ``=`` ``"Tariq"``)`

![](vignette-several-series_files/figure-html/plot-joint-1.png)

Tariq’s joint recurrences fall among the occasions after about 30 and
form small blocks there. Before that, little besides the main diagonal
recurs.

## More scales

Each added scale is one more condition that a pair of occasions has to
meet, so the joint recurrence rate stays the same or falls. The call
below adds `Anxiety`.

\
`joint_three`` ``<-`` `[`joint`](https://pak.dynasite.org/DynRQA/reference/joint.md)`(``regulation_diary``, actor ``=`` ``"name"``,`\
`                         value ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``, ``"Anxiety"``)``,`\
`                         order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`joint_three`\
`#>    unit  actor                        members  n                     radii   RR   DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Amara  Amara Motivation, Enjoyment, Anxiety 79    0.1596, 0.1477, 0.1536 1.46 86.81      1   79 79.00    0    NA     0   NA   NA 59.54 0.01    NA`\
`#>   Aroha  Aroha Motivation, Enjoyment, Anxiety 79    0.1449, 0.1205, 0.1300 1.62 78.22      1   79 79.00    0    NA  5.94 2.00    2 48.33 0.01     0`\
`#>  Dmitri Dmitri Motivation, Enjoyment, Anxiety 79    0.1607, 0.1671, 0.1185 1.65 76.70      1   79 79.00    0    NA     0   NA   NA 46.47 0.01    NA`\
`#>   Kenji  Kenji Motivation, Enjoyment, Anxiety 78    0.1084, 0.1742, 0.0000 2.04 62.90      1   78 78.00    0    NA  8.06 2.00    2 30.86 0.01     0`\
`#>    Kofi   Kofi Motivation, Enjoyment, Anxiety 78    0.1885, 0.1783, 0.1114 1.41 90.70      1   78 78.00    0    NA     0   NA   NA 64.16 0.01    NA`\
`#>   Leila  Leila Motivation, Enjoyment, Anxiety 78 0.19300, 0.08458, 0.16750 1.64 78.00      1   78 78.00    0    NA     0   NA   NA 47.46 0.01    NA`\
`#>  Nayeli Nayeli Motivation, Enjoyment, Anxiety 79    0.1315, 0.1359, 0.1013 1.59 79.80      1   79 79.00    0    NA  4.04 2.00    2 50.30 0.01     0`\
`#>   Priya  Priya Motivation, Enjoyment, Anxiety 78 0.09223, 0.06342, 0.14740 1.55 82.98      1   78 78.00    0    NA  4.26 2.00    2 53.71 0.01     0`\
`#>    Sven   Sven Motivation, Enjoyment, Anxiety 78    0.1347, 0.1412, 0.0000 1.68 76.47      1   78 78.00    0    NA  3.92 2.00    2 45.61 0.01     0`\
`#>   Tariq  Tariq Motivation, Enjoyment, Anxiety 79 0.04708, 0.05077, 0.09316 4.44 34.30      9   79 10.56 0.35  0.50 14.44 2.00    2  7.73 0.01     0`

With three scales `RR` lies between 1.41 and 2.04 for nine persons, and
the main diagonal is their only diagonal line. Tariq keeps a rate of
4.44. The radius of 0 for the `Anxiety` scores of Kenji and Sven
indicates that identical scores alone reach the target rate.

## Pairs of persons

The [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md)
function compares every occasion of one person with every occasion of
another (Zbilut et al., 1998). With one scale in `value`, every pair of
the ten learners is analysed, which gives 45 pairs. Each series is
standardized on its own, so a recurrence marks two occasions at which
the two persons, named in `x` and `y`, are at a similar level in
relation to their own scores. The vertical measures (`LAM`, `TT`,
`maxV`) describe runs of consecutive occasions of `y` that recur with
one occasion of `x`.

\
`pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`                   normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`pairs`\
`#>            unit     x      y n_x n_y radius    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Amara ~ Aroha Amara  Aroha  79  79   0.15 10.29 21.18     63    4 2.16 0.45  0.41 34.27 2.06    4  2.06 0.25  0.13`\
`#>  Amara ~ Dmitri Amara Dmitri  79  79   0.19 10.01 20.64     61    3 2.11 0.36  0.51 23.52 2.01    3  2.06 0.33  0.07`\
`#>   Amara ~ Kenji Amara  Kenji  79  78   0.15 10.37 18.15     52    4 2.23 0.57  0.52 21.28 2.19    3  1.75 0.25  0.49`\
`#>    Amara ~ Kofi Amara   Kofi  79  78   0.18 10.05 18.09     54    3 2.07 0.26  0.38 26.33 2.01    3  1.80 0.33  0.07`\
`#>   Amara ~ Leila Amara  Leila  79  78   0.17 10.03 20.87     62    3 2.08 0.28  0.40 21.68 2.58    4  2.08 0.33  0.87`\
`#>  Amara ~ Nayeli Amara Nayeli  79  79   0.17 10.01 17.44     53    3 2.06 0.22  0.31 23.84 2.44    6  1.74 0.33  0.74`\
`#>   Amara ~ Priya Amara  Priya  79  78   0.19 10.13 22.28     64    3 2.17 0.46  0.66 33.17 2.44    5  2.20 0.33  0.81`\
`#>    Amara ~ Sven Amara   Sven  79  78   0.15 10.11 17.34     51    3 2.12 0.36  0.52 16.37 2.04    3  1.71 0.33  0.17`\
`#>   Amara ~ Tariq Amara  Tariq  79  79   0.27 10.03  9.58     28    3 2.14 0.41  0.59 73.80 6.51   25  0.96 0.33  1.83`\
`#>  Aroha ~ Dmitri Aroha Dmitri  79  79   0.15 10.05 22.33     66    4 2.12 0.36  0.33 27.11 2.07    3  2.22 0.25  0.26`\
`#> # ... 35 more rows: summary() returns them all.`

In the nine pairs with Tariq, `LAM` lies between 61.18 and 76.64; in the
other 36 it lies between 16.24 and 39.48. The plot of one pair shows
where these recurrences fall.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"Amara ~ Tariq"``)`

![](vignette-several-series_files/figure-html/plot-pair-1.png)

The recurrences form long vertical lines: Tariq stays for many
consecutive occasions near a level that Amara reaches on a few
occasions.

## Horizontal and vertical lines

The
[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
function compares the horizontal and the vertical lines of each
cross-recurrence plot (Cox et al., 2016). It takes
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) results
only. Each column is a ratio from -1 to 1 for one property of the lines:
the recurrent points on them (`points_anisotropy`), laminarity, the mean
length (`TT`), the longest line (`maxV`) and the entropy of the lengths
(`VENTR`). A ratio is 0 when the two directions are equal, negative when
the vertical lines dominate (`y` stays while `x` passes) and positive
when the horizontal lines do. It is `NA` when neither direction has a
line.

\
`line_balance`` ``<-`` `[`anisotropy`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)`(``pairs``)`\
`line_balance`\
`#>            unit     x      y points_anisotropy LAM_anisotropy TT_anisotropy maxV_anisotropy VENTR_anisotropy`\
`#>   Amara ~ Aroha Amara  Aroha             -0.27          -0.27         -0.01           -0.14            -0.22`\
`#>  Amara ~ Dmitri Amara Dmitri             -0.18          -0.18          0.02               0             0.59`\
`#>   Amara ~ Kenji Amara  Kenji              0.03           0.03         -0.04               0            -0.74`\
`#>    Amara ~ Kofi Amara   Kofi             -0.11          -0.11          0.02               0             0.65`\
`#>   Amara ~ Leila Amara  Leila             -0.09          -0.09         -0.11           -0.14            -0.61`\
`#>  Amara ~ Nayeli Amara Nayeli             -0.23          -0.23         -0.08           -0.33            -0.50`\
`#>   Amara ~ Priya Amara  Priya             -0.34          -0.34         -0.09           -0.25            -0.78`\
`#>    Amara ~ Sven Amara   Sven              0.07           0.07             0               0            -0.06`\
`#>   Amara ~ Tariq Amara  Tariq             -0.79          -0.79         -0.50           -0.79            -0.61`\
`#>  Aroha ~ Dmitri Aroha Dmitri              0.15           0.15             0            0.14            -0.26`\
`#> # ... 35 more rows: print(x, n = Inf) shows them all.`

`LAM_anisotropy` lies between -0.79 and -0.30 in the nine pairs with
Tariq, who is `y` in each, and between -0.34 and 0.40 in the other 36.

## Lead and lag

The
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
function measures how often the second person of a pair repeats the
first exactly `k` occasions later, for every `k` up to `max_lag` in both
directions (Wallot & Leonardi, 2018). The occasions of two persons are
matched by their number; the data do not say that equal numbers are the
same days. The column `peak_excess` is the largest recurrence above the
rate of the whole plot, in percentage points, at the lag in `peak_lag`.
The test shifts one series against the other, which keeps both series
and breaks their alignment.

\
`profile`` ``<-`` `[`diagonal_profile`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                            order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``,`\
`                            max_lag ``=`` ``5``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`profile`\
`#>            unit     x      y peak_lag peak_excess leader surrogates          p p_adjusted`\
`#>   Amara ~ Aroha Amara  Aroha       -5        4.58  Aroha         68 0.72463768  1.0000000`\
`#>  Amara ~ Dmitri Amara Dmitri        3        5.78  Amara         68 0.52173913  1.0000000`\
`#>   Amara ~ Kenji Amara  Kenji       -5       13.95  Kenji         67 0.01470588  0.2205882`\
`#>    Amara ~ Kofi Amara   Kofi        3        4.62  Amara         67 0.86764706  1.0000000`\
`#>   Amara ~ Leila Amara  Leila       -2        4.26  Leila         67 0.72058824  1.0000000`\
`#>  Amara ~ Nayeli Amara Nayeli        5        7.55  Amara         68 0.20289855  0.9782609`\
`#>   Amara ~ Priya Amara  Priya       -1        5.26  Priya         67 0.67647059  1.0000000`\
`#>    Amara ~ Sven Amara   Sven        4        6.11  Amara         67 0.38235294  0.9782609`\
`#>   Amara ~ Tariq Amara  Tariq        2        4.26  Amara         68 0.63768116  1.0000000`\
`#>  Aroha ~ Dmitri Aroha Dmitri        1        6.62  Aroha         68 0.27536232  0.9782609`\
`#> # ... 35 more rows: summary() returns them all.`

Every pair has a peak, since one of the eleven lags is always the
highest. The largest is 13.95, for Amara and Kenji at a lag of -5. The
smallest adjusted `p` over the 45 pairs is 0.22, so no adjusted value is
below 0.05.

## Recurrence at each lag

The [`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md)
function returns the whole profile behind a peak, with one row per pair
and lag; `unit` selects pairs by their label. The column `recurrence` is
the percentage of cells on that diagonal that recur, `chance` is the
recurrence rate of the whole plot and `excess` is their difference in
percentage points. A positive lag means that `y` comes later than `x`.

\
`by_lag`` ``<-`` `[`lags`](https://pak.dynasite.org/DynRQA/reference/lags.md)`(``profile``, unit ``=`` ``"Amara ~ Kenji"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``by_lag``, n ``=`` ``11``)`\
`#>           unit     x     y lag recurrence chance excess`\
`#>  Amara ~ Kenji Amara Kenji  -5      24.32  10.37  13.95`\
`#>  Amara ~ Kenji Amara Kenji  -4      10.67  10.37   0.30`\
`#>  Amara ~ Kenji Amara Kenji  -3       9.21  10.37  -1.16`\
`#>  Amara ~ Kenji Amara Kenji  -2      10.39  10.37   0.02`\
`#>  Amara ~ Kenji Amara Kenji  -1      14.10  10.37   3.73`\
`#>  Amara ~ Kenji Amara Kenji   0       7.69  10.37  -2.68`\
`#>  Amara ~ Kenji Amara Kenji   1       9.09  10.37  -1.28`\
`#>  Amara ~ Kenji Amara Kenji   2      17.11  10.37   6.74`\
`#>  Amara ~ Kenji Amara Kenji   3      18.67  10.37   8.30`\
`#>  Amara ~ Kenji Amara Kenji   4      12.16  10.37   1.79`\
`#>  Amara ~ Kenji Amara Kenji   5      13.70  10.37   3.33`

The peak of 13.95 sits at the edge of the range, at a lag of -5. Lags 2
and 3 have the next largest `excess`, and lag 0, the same occasion
number, is below `chance`.

## Lead and lag over time

The
[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
function computes the same profile inside windows of `window`
consecutive occasions, moved forward by `step` (Coco & Dale, 2014). The
radius is found once for the whole pair and used in every window. The
result has one row per pair, window and lag, with the occasions covered
in `start` and `end`. The print shows the first ten rows.

\
`moving`` ``<-`` `[`window_profile`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                         order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``,`\
`                         window ``=`` ``30``, step ``=`` ``15``, max_lag ``=`` ``3``)`\
`moving`\
`#>           unit     x     y window start end lag recurrence`\
`#>  Amara ~ Aroha Amara Aroha      1     1  30  -3       3.70`\
`#>  Amara ~ Aroha Amara Aroha      1     1  30  -2      21.43`\
`#>  Amara ~ Aroha Amara Aroha      1     1  30  -1      13.79`\
`#>  Amara ~ Aroha Amara Aroha      1     1  30   0      13.33`\
`#>  Amara ~ Aroha Amara Aroha      1     1  30   1      10.34`\
`#>  Amara ~ Aroha Amara Aroha      1     1  30   2       7.14`\
`#>  Amara ~ Aroha Amara Aroha      1     1  30   3       7.41`\
`#>  Amara ~ Aroha Amara Aroha      2    16  45  -3       7.41`\
`#>  Amara ~ Aroha Amara Aroha      2    16  45  -2       7.14`\
`#>  Amara ~ Aroha Amara Aroha      2    16  45  -1       6.90`\
`#> # ... 1495 more rows: print(x, n = Inf) shows them all.`

The table has 1505 rows. For Amara and Aroha, the recurrence at lag -2
is 21.43 in the first window and 7.14 in the second, so the profile of
one pair varies from window to window. The windows follow the rule of
the crqa package: full windows start at occasions 1, 16, 31 and 46, and
one shorter window covers the occasions that remain after the last of
them.

## Teams

`group_regulation_long` has one row per coded action of 2,000 students
in 200 teams of ten. `Actor` identifies the student, `Group` the team,
`Time` orders the actions and `Action` is one of nine categories. The
example keeps the first two teams. With `team`, pairs are formed within
teams, and two positions recur when they hold the same action.

\
`teams`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``group_regulation_long``, ``Group`` ``<=`` ``2``)`\
`team_pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``teams``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``, team ``=`` ``"Group"``)`\
`team_pairs`\
`#>        unit team x  y n_x n_y    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   1 | 1 ~ 2    1 1  2   8   7 12.50 57.14      1    4 4.00    0    NA     0   NA   NA  4.57 0.25    NA`\
`#>   1 | 1 ~ 3    1 1  3   8  26 15.87 42.42      7    2 2.00    0    NA 12.12 2.00    2  2.67 0.50     0`\
`#>   1 | 1 ~ 4    1 1  4   8  12 13.54 61.54      4    2 2.00    0    NA 15.38 2.00    2  4.54 0.50     0`\
`#>   1 | 1 ~ 5    1 1  5   8   3  8.33     0      0   NA   NA   NA    NA     0   NA   NA     0   NA    NA`\
`#>   1 | 1 ~ 6    1 1  6   8  18 16.67 45.83      5    3 2.20 0.50  0.72 37.50 3.00    5  2.75 0.33  0.64`\
`#>   1 | 1 ~ 7    1 1  7   8   3  8.33     0      0   NA   NA   NA    NA     0   NA   NA     0   NA    NA`\
`#>   1 | 1 ~ 8    1 1  8   8  25 19.00 42.11      7    3 2.29 0.60  0.86 26.32 2.00    2  2.22 0.33     0`\
`#>   1 | 1 ~ 9    1 1  9   8   2 25.00     0      0   NA   NA   NA    NA     0   NA   NA     0   NA    NA`\
`#>  1 | 1 ~ 10    1 1 10   8   4  9.38 66.67      1    2 2.00    0    NA     0   NA   NA  7.11 0.50    NA`\
`#>   1 | 2 ~ 3    1 2  3   7  26 12.64 39.13      4    3 2.25 0.56  0.81  8.70 2.00    2  3.10 0.33     0`\
`#> # ... 80 more rows: summary() returns them all.`

The columns `n_x` and `n_y` give the number of actions of each student,
which ranges from 2 to 26 in these two teams. In the whole data the
median is 14 actions per student. Sequences this short give few cells
and few lines, so the measures of one pair are imprecise.

## Synchrony network

The
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
function builds one directed network per team. The `weight` of the edge
from one member to another is the largest excess recurrence over the
lags 1 to `max_lag`, as in
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md).
The edge from a member to itself is kept. Each edge is tested with
shifted sequences, and `p_adjusted` corrects `p` within the team.

\
`sync`` ``<-`` `[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``teams``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``, team ``=`` ``"Group"``,`\
`                     max_lag ``=`` ``3``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`#> Warning: 72 edge(s) involve sequences too short for a circular shift beyond max_lag = 3: their p is NA.`\
`sync`\
`#>  team from to weight lag recurrence chance surrogates         p p_adjusted`\
`#>     1    1  1  -5.21   2      16.67  21.88        199 0.9900000          1`\
`#>     1    1  2  54.17   1      66.67  12.50          0        NA         NA`\
`#>     1    1  3   9.13   1      25.00  15.87         19 0.9000000          1`\
`#>     1    1  4  23.96   1      37.50  13.54          5 0.1666667          1`\
`#>     1    1  5  91.67   2     100.00   8.33          0        NA         NA`\
`#>     1    1  6   8.33   1      25.00  16.67         11 0.7500000          1`\
`#>     1    1  7  -8.33   1          0   8.33          0        NA         NA`\
`#>     1    1  8  31.00   1      50.00  19.00         18 0.1052632          1`\
`#>     1    1  9 -25.00   1          0  25.00          0        NA         NA`\
`#>     1    1 10  23.96   1      33.33   9.38          0        NA         NA`\
`#> # ... 190 more rows: summary() returns them all.`

The warning reports that 72 of the 200 edges involve a sequence too
short to be shifted beyond three steps; their `p` is `NA`. Among the
tested edges the smallest adjusted `p` is 1.00. The heatmap shows the
weights of one team, with the leading member in the rows.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``sync``, team ``=`` ``"1"``, type ``=`` ``"heatmap"``)`

![](vignette-several-series_files/figure-html/plot-sync-1.png)

The largest weights, such as the one from member 1 to member 5, involve
members with two or three actions, so they rest on very few cells.

## Network of one team

The
[`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md)
function returns the network of one team, selected with `team`, as a
`cograph_network`: the matrix of weights with the leading member in the
rows, a table of members with their number of actions and their own
recurrence rate, and a table of edges with the lag and the test. The
print gives its size.

\
`network`` ``<-`` `[`team_network`](https://pak.dynasite.org/DynRQA/reference/team_network.md)`(``sync``, team ``=`` ``"1"``)`\
`network`\
`#>  from to weight lag recurrence chance surrogates         p p_adjusted`\
`#>     1  1  -5.21   2      16.67  21.88        199 0.9900000          1`\
`#>     1  2  54.17   1      66.67  12.50          0        NA         NA`\
`#>     1  3   9.13   1      25.00  15.87         19 0.9000000          1`\
`#>     1  4  23.96   1      37.50  13.54          5 0.1666667          1`\
`#>     1  5  91.67   2     100.00   8.33          0        NA         NA`\
`#>     1  6   8.33   1      25.00  16.67         11 0.7500000          1`\
`#>     1  7  -8.33   1          0   8.33          0        NA         NA`\
`#>     1  8  31.00   1      50.00  19.00         18 0.1052632          1`\
`#>     1  9 -25.00   1          0  25.00          0        NA         NA`\
`#>     1 10  23.96   1      33.33   9.38          0        NA         NA`\
`` #> # ... 90 more rows: the element `edges` returns them all. ``

Team 1 has 10 members and 100 directed edges, which include the edge
from each member to itself. None of the edges has an adjusted `p` below
0.05.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``joint_fit``)``                               ``# the joint measures, one row per person`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``pairs``)``                                   ``# the measures of all 45 pairs`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``profile``)``                                 ``# the peak and its test for all 45 pairs`\
[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``md_fit``)``                         ``# fading of recurrence with time distance`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``sync``, table ``=`` ``"nodes"``)``                   ``# the members, with their number of actions`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``md_fit``, unit ``=`` ``"Tariq"``)``                     ``# the plot under one distance over the scales`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``profile``, unit ``=`` ``"Amara ~ Kenji"``)``            ``# recurrence against the lag for one pair`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``team_pairs``, unit ``=`` ``"1 | 1 ~ 3"``)``             ``# the cross-recurrence plot of two members`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``sync``, team ``=`` ``"1"``)``                           ``# the network of one team (needs cograph)`\
\
`# Other settings`\
[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``md_fit``, window ``=`` ``30``, step ``=`` ``10``)``       ``# the measures in moving windows (not for joint)`\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``joint_fit``, target_rr ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``10``, ``20``)``)``             ``# other target rates`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``md_fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)``  ``# occasions shuffled, scores kept together`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``pairs``, method ``=`` ``"shift"``, iter ``=`` ``199``, seed ``=`` ``1``)``     ``# one series shifted against the other`

## Assumptions

- Each scale of each person is standardized with one mean and one
  standard deviation, which suits a series with a stable level.
- The measures depend on the target rate and the minimum line length of
  two.
- The scales have few distinct scores, so a scale can exceed the target
  rate on its own, by a different amount for each person.
- No test of the association between the scales of one person is shown.
  The shuffle surrogates keep the scores of an occasion together and
  concern order in time.
- Between persons, occasions are matched by number. The lags have a
  meaning only if equal numbers are the same points in time.
- Team members are aligned by the position of their actions. Sequences
  of a few actions give imprecise measures and tests with little power.

## References

Coco, M. I., & Dale, R. (2014). Cross-recurrence quantification analysis
of categorical and continuous time series: an R package. *Frontiers in
Psychology, 5*, 510.

Cox, R. F. A., van der Steen, S., Guevara, M., de Jonge-Hoekstra, L., &
van Dijk, M. (2016). Chromatic and anisotropic cross-recurrence
quantification analysis of interpersonal behavior. In C. L. Webber, C.
Ioana, & N. Marwan (Eds.), *Recurrence plots and their quantifications:
Expanding horizons* (pp. 209-225). Springer.

Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004).
Multivariate recurrence plots. *Physics Letters A, 330*(3-4), 214-223.

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA) - a tutorial in R. *Frontiers
in Psychology, 9*, 2232.

Wallot, S., Roepstorff, A., & Mønster, D. (2016). Multidimensional
recurrence quantification analysis (MdRQA) for the analysis of
multidimensional time-series. *Frontiers in Psychology, 7*, 1835.

Zbilut, J. P., Giuliani, A., & Webber, C. L. (1998). Detecting
deterministic signals in exceptionally noisy environments using
cross-recurrence quantification. *Physics Letters A, 246*(1-2), 122-128.
