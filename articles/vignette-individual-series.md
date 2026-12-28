# Recurrence quantification of individual time series

Recurrence quantification analysis captures how a time series returns to
values it has taken before. A recurrence plot marks every pair of time
points with similar values, and the measures summarize how many pairs
recur and whether the recurrences form lines, which indicate repeated
sequences or persistence at one level.

In this vignette, ten learners each contribute one series of repeated
Motivation scores. Each series is analysed separately with the same
settings, so the measures can be compared across persons. A surrogate
test, a bootstrap interval and a sensitivity analysis then examine how
far the measures can be relied on.

## Data

`regulation_diary` has one row per person and occasion: 785 rows from
ten learners, with 78 or 79 occasions each.
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) requires a
person identifier, an ordering variable and a value.

- **Person:** `name` identifies the series of each learner. The names
  are pseudonyms.
- **Order:** `occasion` numbers the answers of each person from 1. The
  data carry no dates, so time is counted in occasions.
- **Value:** `Motivation`, one of six self-report scales scored from 0
  to 100. The others are `Enjoyment`, `Anxiety`, `Efficacy`, `Effort`
  and `Regulation`.

The ten learners are those with the most occasions among the
participants who consented to the use of their data;
[`?regulation_diary`](https://pak.dynasite.org/DynRQA/reference/regulation_diary.md)
gives the source.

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

## Radius

Two occasions recur when their scores differ by at most the radius. The
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md)
function finds, for each person, the smallest radius at which the
percentage of recurrent pairs reaches `target`. A common recurrence rate
keeps the measures comparable across persons (Marwan, 2011). The
`normalize = "zscore"` argument standardizes each series with its own
mean and standard deviation, so the radius is expressed in standard
deviations of that person’s scores.

\
`radii`` ``<-`` `[`radius`](https://pak.dynasite.org/DynRQA/reference/radius.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                        order ``=`` ``"occasion"``, target ``=`` ``10``, normalize ``=`` ``"zscore"``)`\
`radii`\
`#>    unit  actor target radius    RR`\
`#>   Amara  Amara  10.00   0.16 14.66`\
`#>   Aroha  Aroha  10.00   0.14 15.27`\
`#>  Dmitri Dmitri  10.00   0.16 15.37`\
`#>   Kenji  Kenji  10.00   0.11 13.41`\
`#>    Kofi   Kofi  10.00   0.19 14.37`\
`#>   Leila  Leila  10.00   0.19 17.29`\
`#>  Nayeli Nayeli  10.00   0.13 11.71`\
`#>   Priya  Priya  10.00   0.09 12.13`\
`#>    Sven   Sven  10.00   0.13 12.36`\
`#>   Tariq  Tariq  10.00   0.05 20.72`

The column `RR` is the recurrence rate reached. It exceeds the target
for every person because the scale has few distinct scores, so many
pairs lie at exactly the same distance and become recurrent together.
Tariq has the smallest radius, 0.05, and the highest rate, 20.72.

## Fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) takes the
same arguments, with the target given as `target_rr`, and returns the
measures of Marwan et al. (2007) for each person. `RR` is the percentage
of pairs that recur. `DET` (determinism) is the percentage of recurrent
points on diagonal lines of at least two points, which form when a run
of scores is repeated in the same order. `LAM` (laminarity) is the same
percentage for vertical lines, which form when the scores stay near one
level on consecutive occasions.
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns.

\
`fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`           normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`fit`\
`#>    unit  actor  n radius    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Amara  Amara 79   0.16 14.66 29.40     85   79 3.16 0.69  0.50 29.40 2.09    3  2.01 0.01  0.29`\
`#>   Aroha  Aroha 79   0.14 15.27 30.33    101   79 2.86 0.38  0.34 42.71 2.11    4  1.99 0.01  0.24`\
`#>  Dmitri Dmitri 79   0.16 15.37 31.18    107   79 2.79 0.32  0.29 28.88 2.07    3  2.03 0.01  0.25`\
`#>   Kenji  Kenji 78   0.11 13.41 28.43     71   78 3.27 0.57  0.41 23.16 2.05    3  2.12 0.01  0.21`\
`#>    Kofi   Kofi 78   0.19 14.37 29.29     81   78 3.16 0.63  0.45 32.15 2.13    4  2.04 0.01  0.34`\
`#>   Leila  Leila 78   0.19 17.29 35.93    139   78 2.72 0.53  0.38 36.69 2.27    4  2.08 0.01  0.57`\
`#>  Nayeli Nayeli 79   0.13 11.71 28.59     55   79 3.80 0.89  0.64 29.55 2.77    6  2.44 0.01  1.02`\
`#>   Priya  Priya 78   0.09 12.13 30.08     69   78 3.22 0.43  0.39 36.86 2.31    5  2.48 0.01  0.65`\
`#>    Sven   Sven 78   0.13 12.36 27.39     59   78 3.49 0.59  0.53 24.87 2.03    3  2.22 0.01  0.14`\
`#>   Tariq  Tariq 79   0.05 20.72 57.46    267   79 2.78 0.95  0.49 57.62 2.78    6  2.77 0.01  1.17`

`DET` lies between 27.39 and 35.93 for nine persons and is 57.46 for
Tariq, who also has the highest `LAM`. `maxL`, the longest diagonal
line, equals `n` because every occasion recurs with itself and this main
diagonal is kept by default (`theiler = 0`).

## Recurrence plot

The recurrence plot of one person, selected with `unit`, shows where the
recurrences fall. Both axes are the occasion number, and a filled cell
marks two occasions that recur.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``)`

![](vignette-individual-series_files/figure-html/plot-tariq-1.png)

Tariq’s recurrences fill blocks from about occasion 30 onward. His
scores varied widely at first and then stayed within a narrow band.
Kenji has the lowest `LAM`, and his recurrences are scattered over the
whole plot as single cells and short runs.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Kenji"``)`

![](vignette-individual-series_files/figure-html/plot-kenji-1.png)

The `style = "distance"` view shades every cell by the distance between
its two occasions, darkest where they are closest, so the picture does
not depend on the radius. The dark square over Tariq’s later occasions
is still there, which indicates that the blocks hold at wider radii.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"distance"``)`

![](vignette-individual-series_files/figure-html/plot-distance-1.png)

The `style = "difference"` view adds the direction of each difference. A
cell shows the score on the horizontal axis minus the score on the
vertical axis, blue where it is higher, red where it is lower and white
where the two are nearly equal, in colour steps placed at shares of all
pairs and listed in the key. This view is a display of this package with
no counterpart in the recurrence literature, so it is read as a picture
of the data.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"difference"``)`

![](vignette-individual-series_files/figure-html/plot-difference-1.png)

The upper left of the plot is blue and the lower right is red, so
Tariq’s scores on the early occasions were higher than those on the
later ones. The pale square over the later occasions shows scores that
differ little from one another.

## Line lengths

The
[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
function tabulates the lines behind `DET` and `LAM`. The column `count`
is the number of lines of each `length`, and `counted` marks the lengths
that reach the minimum of two points.

\
`diagonals`` ``<-`` `[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``, unit ``=`` ``"Tariq"``, type ``=`` ``"diagonal"``)`\
`diagonals`\
`#>   unit     type length count counted`\
`#>  Tariq diagonal      1   550   FALSE`\
`#>  Tariq diagonal      2   182    TRUE`\
`#>  Tariq diagonal      3    60    TRUE`\
`#>  Tariq diagonal      4    10    TRUE`\
`#>  Tariq diagonal      5     6    TRUE`\
`#>  Tariq diagonal      6     6    TRUE`\
`#>  Tariq diagonal      7     2    TRUE`\
`#>  Tariq diagonal     79     1    TRUE`

Most of Tariq’s diagonal lines have two or three points, and the longest
apart from the main diagonal has seven. The single line of 79 points is
the main diagonal.

## Change over time

The
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
function recomputes the measures in windows of `window` consecutive
occasions, moved forward by `step`, with the settings and each person’s
radius from the fit. The result has one row per person and window. The
columns `start` and `end` give the occasions covered.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``fit``, window ``=`` ``30``, step ``=`` ``10``)`\
`windows`\
`#>   unit actor window start end    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Amara Amara      1     1  30 16.67 32.00      9   30 5.33 0.85  0.77 34.67 2.00    2  1.92 0.03     0`\
`#>  Amara Amara      2    11  40 15.78 35.21      9   30 5.56 0.85  0.77 32.39 2.00    2  2.23 0.03     0`\
`#>  Amara Amara      3    21  50 16.22 26.03      5   30 7.60 0.50  0.72 29.45 2.26    3  1.60 0.03  0.58`\
`#>  Amara Amara      4    31  60 16.89 34.21     11   30 4.73 0.76  0.69 21.05 2.29    3  2.03 0.03  0.60`\
`#>  Amara Amara      5    41  70 15.11 42.65     15   30 3.87 0.24  0.35 21.32 2.42    3  2.82 0.03  0.68`\
`#>  Aroha Aroha      1     1  30 17.56 36.71     15   30 3.87 0.24  0.35 50.00 2.03    3  2.09 0.03  0.12`\
`#>  Aroha Aroha      2    11  40 21.78 35.71     21   30 3.33 0.19  0.28 60.71 2.02    3  1.64 0.03  0.09`\
`#>  Aroha Aroha      3    21  50 25.11 37.17     25   30 3.36 0.71  0.64 45.13 2.32    4  1.48 0.03  0.44`\
`#>  Aroha Aroha      4    31  60 20.22 34.07     15   30 4.13 0.80  0.73 32.97 2.40    4  1.68 0.03  0.50`\
`#>  Aroha Aroha      5    41  70 20.89 38.30     21   30 3.43 0.50  0.46 37.23 2.00    2  1.83 0.03     0`\
`#> # ... 40 more rows: summary() returns them all.`

The plot shows one measure across the windows, here for one person.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"DET"``, unit ``=`` ``"Tariq"``)`

![](vignette-individual-series_files/figure-html/plot-windows-1.png)

Tariq’s `DET` rises from about 39 in the first window to about 63 in the
last, in line with the blocks in his recurrence plot.

## Surrogate test

The
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
function compares each measure with its values in surrogate series
(Theiler et al., 1992). With `method = "shuffle"`, the order of each
person’s scores is permuted `iter` times. The scores and the recurrence
rate stay the same, and any dependence on order is removed.
[`summary()`](https://rdrr.io/r/base/summary.html) returns one row per
person for the measures named in `measures`. The column `observed` is
the value of the fit, `surrogate_mean` and `surrogate_sd` describe the
shuffled series, and `p_adjusted` corrects `p` for the ten tests with
the Benjamini-Hochberg method.

\
`null`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`det_test`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``null``, measures ``=`` ``"DET"``)`\
`det_test`\
`#>    unit  actor measure observed surrogate_mean surrogate_sd     z surrogates     p p_adjusted`\
`#>   Amara  Amara     DET    29.40          31.02         2.61 -0.62        199 0.565      0.855`\
`#>   Aroha  Aroha     DET    30.33          31.74         2.85 -0.50        199 0.620      0.855`\
`#>  Dmitri Dmitri     DET    31.18          31.74         2.59 -0.22        199 0.855      0.855`\
`#>   Kenji  Kenji     DET    28.43          29.55         2.77 -0.40        199 0.695      0.855`\
`#>    Kofi   Kofi     DET    29.29          30.89         2.48 -0.64        199 0.535      0.855`\
`#>   Leila  Leila     DET    35.93          34.33         2.80  0.57        199 0.590      0.855`\
`#>  Nayeli Nayeli     DET    28.59          28.04         2.51  0.22        199 0.845      0.855`\
`#>   Priya  Priya     DET    30.08          28.91         2.86  0.41        199 0.685      0.855`\
`#>    Sven   Sven     DET    27.39          28.64         2.90 -0.43        199 0.720      0.855`\
`#>   Tariq  Tariq     DET    57.46          38.72         3.85  4.87        199 0.005      0.050`

For nine persons the observed `DET` is close to the mean of the shuffled
series, so a `DET` near 30 is what their scores give in any order.
Tariq’s 57.46 lies above every shuffle of his scores, whose mean is
38.72. With 199 surrogates the smallest possible `p` is 0.005, which
gives the adjusted value of 0.05.

The plot shows the surrogate values of one person, with the observed
value as a dashed line.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``null``, measure ``=`` ``"DET"``, unit ``=`` ``"Tariq"``)`

![](vignette-individual-series_files/figure-html/plot-surrogate-1.png)

## Uncertainty

The
[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
function gives a confidence interval for a line measure of one plot by
resampling its lines with replacement (Schinkel et al., 2009). The main
diagonal is one line as long as the series and would dominate the
resamples, so the fit is repeated with `theiler = 1`, which leaves it
out. The columns `lower` and `upper` are the bounds of the 95%
percentile interval.

\
`off_diagonal`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`                    normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``, theiler ``=`` ``1``)`\
`bounds`` ``<-`` `[`bootstrapped`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)`(``off_diagonal``, measures ``=`` ``"DET"``, iter ``=`` ``1000``, seed ``=`` ``1``)`\
`bounds`\
`#>    unit  actor measure observed lower upper resamples`\
`#>   Amara  Amara     DET    22.73 18.35 26.84      1000`\
`#>   Aroha  Aroha     DET    24.03 20.05 28.12      1000`\
`#>  Dmitri Dmitri     DET    25.00 20.84 28.84      1000`\
`#>   Kenji  Kenji     DET    20.87 16.57 25.13      1000`\
`#>    Kofi   Kofi     DET    22.36 18.22 26.37      1000`\
`#>   Leila  Leila     DET    30.80 26.88 34.53      1000`\
`#>  Nayeli Nayeli     DET    19.94 15.32 24.66      1000`\
`#>   Priya  Priya     DET    21.82 17.29 26.22      1000`\
`#>    Sven   Sven     DET    18.99 14.68 23.01      1000`\
`#>   Tariq  Tariq     DET    54.70 50.85 58.35      1000`

Without the main diagonal Tariq’s `DET` is 54.70, with an interval from
50.85 to 58.35 that lies above the intervals of the other nine persons.
The resampling treats lines as independent, which holds only
approximately, so the intervals are a lower bound on the uncertainty.

## Sensitivity to settings

The [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
function repeats the fit over other values of a setting, here three
target recurrence rates. The result has one row per setting and person.
The print shows the first setting.

\
`alternatives`` ``<-`` `[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, target_rr ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``10``, ``20``)``)`\
`alternatives`\
`#>  setting target_rr   unit  actor   RR   DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>        1      5.00  Amara  Amara 9.82 27.24     41   79  4.07 0.60  0.55 15.17 2.07    3  2.77 0.01  0.24`\
`#>        1      5.00  Aroha  Aroha 6.59 24.09     11   79  9.00 0.30  0.44 27.74 2.00    2  3.66 0.01     0`\
`#>        1      5.00 Dmitri Dmitri 9.89 25.12     39   79  3.97 0.12  0.17 13.61 2.00    2  2.54 0.01     0`\
`#>        1      5.00  Kenji  Kenji 5.16 29.94      9   78 10.44 0.35  0.50  5.73 2.00    2  5.80 0.01     0`\
`#>        1      5.00   Kofi   Kofi 8.71 21.89     19   78  6.11 0.54  0.49 19.25 2.00    2  2.51 0.01     0`\
`#>        1      5.00  Leila  Leila 6.90 27.14     19   78  6.00 0.21  0.30 12.38 2.48    3  3.93 0.01  0.69`\
`#>        1      5.00 Nayeli Nayeli 5.53 30.43     13   79  8.08 0.69  0.63 15.94 2.12    3  5.51 0.01  0.36`\
`#>        1      5.00  Priya  Priya 5.69 27.17      9   78 10.44 0.35  0.50 20.52 2.22    3  4.78 0.01  0.53`\
`#>        1      5.00   Sven   Sven 7.92 25.31     21   78  5.81 0.67  0.61 12.45 2.00    2  3.19 0.01     0`\
`#>        1      5.00  Tariq  Tariq 7.48 34.05     39   79  4.08 0.45  0.41 25.70 2.00    2  4.55 0.01     0`\
`#> # ... 20 more rows: summary() returns them all.`

At a target of 5, Tariq’s `DET` of 34.05 is still the highest, by a
smaller margin over the next value, 30.43.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``                         ``# the measures, one row per person`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``null``)``                        ``# the surrogate test of every measure`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``windows``)``                     ``# every person and window`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``alternatives``)``                 ``# every setting and person`\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``)``                    ``# diagonal and vertical lines of every person`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``)``                     ``# times between recurrences`\
[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``fit``)``                ``# fading of recurrence with time distance`\
[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``fit``)``           ``# unevenness of the plot at several box sizes`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``radii``, unit ``=`` ``"Tariq"``)``                    ``# recurrence rate against the radius`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"sequence"``)``   ``# the plot with the series on both axes`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"lines"``, unit ``=`` ``"Tariq"``)``       ``# distribution of line lengths`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"metrics"``, measure ``=`` ``"DET"``)``    ``# one measure across persons`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"LAM"``)``                  ``# every person, with the mean`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``alternatives``, measure ``=`` ``"DET"``)``              ``# mean of a measure against the setting`\
\
`# Other settings`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"iaaft"``, iter ``=`` ``199``, seed ``=`` ``1``)``   ``# surrogates that keep the autocorrelation`\
[`bootstrapped`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)`(``off_diagonal``, measures ``=`` ``"LAM"``, seed ``=`` ``1``)``      ``# intervals for laminarity`\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, min_diag ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``)``)``                     ``# another minimum line length`

## Assumptions

- Each series is standardized with one mean and one standard deviation,
  which suits a series with a stable level. Tariq’s level changed during
  the series.
- The measures depend on the target rate, the minimum line length of two
  and the absence of embedding (`embed = 1`).
- Time is counted in occasions. The interval between occasions is
  unknown.
- The scale has few distinct scores, so the recurrence rate exceeds the
  target by a different amount for each person.
- The shuffle test responds to any dependence on order, a change in
  level as well as a repeated sequence, and does not tell them apart.
- Series of 78 or 79 occasions give few lines per plot, so the measures
  are imprecise and the test has limited power.

## References

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
bounds of recurrence-based complexity measures. *Physics Letters A,
373*(26), 2245-2250.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.
