# Recurrence quantification of one long time series

Recurrence quantification analysis captures how a time series returns to
values it has taken before. A recurrence plot marks every pair of time
points with similar values, and the measures summarize how many pairs
recur and whether the recurrences form lines, which indicate repeated
sequences or persistence at one level.

In this vignette, one person contributes a daily step count over more
than two years. The two complete calendar years are analysed as two
series with the same settings. The delay, the embedding dimension and
the radius are examined first. Windows then follow the recurrence within
each year, and a surrogate test and a sensitivity analysis examine how
far the measures can be relied on.

## Data

`step_data` has one row per day: 861 consecutive days from 2020-11-18 to
2023-03-28. [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md)
requires an ordering variable and a value; a person identifier and a
grouping variable label the series.

- **Person:** `ID` is the same on every row.
- **Order:** `Seq` numbers the days from 1.
- **Value:** `Steps`, the number of steps on that day.
- **Group:** `year`, added below from the text column `date`, splits the
  series into one series per calendar year.

The first and the last calendar year are incomplete, so the analysis
keeps 2021 and 2022, with 365 days each.
[`?step_data`](https://pak.dynasite.org/DynRQA/reference/step_data.md)
gives the source.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
`complete`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``step_data``, ``date`` ``>=`` ``"2021-01-01"`` ``&`` ``date`` ``<=`` ``"2022-12-31"``)`\
`years`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(``complete``, year ``=`` `[`substr`](https://rdrr.io/r/base/substr.html)`(``date``, ``1``, ``4``)``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``years``)`\
`#>          date Steps Seq   ID year`\
`#> 45 2021-01-01 11497  45 Saqr 2021`\
`#> 46 2021-01-02  9892  46 Saqr 2021`\
`#> 47 2021-01-03  9679  47 Saqr 2021`\
`#> 48 2021-01-04 12229  48 Saqr 2021`\
`#> 49 2021-01-05  9092  49 Saqr 2021`\
`#> 50 2021-01-06 17853  50 Saqr 2021`

## Delay

A series can be embedded before it is compared: each day is then
represented by its own count and the counts `delay` days later. The
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) function
computes the mutual information between the series and itself shifted by
each lag, and takes the first lag at which it stops decreasing (Fraser &
Swinney, 1986). The column `delay` is that lag, in days.

\
`delays`` ``<-`` `[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``years``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, group ``=`` ``"year"``)`\
`delays`\
`#>         unit actor group delay  ami`\
`#>  Saqr / 2021  Saqr  2021     1 0.20`\
`#>  Saqr / 2022  Saqr  2022     1 0.25`

The delay is 1 day in both years. The `unit` labels join the person and
the year, and later calls use them to select one series.

The
[`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)
function returns the values behind that choice, with one row per lag.
The `unit` argument keeps one year, and the print shows the first ten
lags.

\
`information`` ``<-`` `[`mutual_information`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)`(``delays``, unit ``=`` ``"Saqr / 2021"``)`\
`information`\
`#>         unit actor group lag  ami`\
`#>  Saqr / 2021  Saqr  2021   0 1.99`\
`#>  Saqr / 2021  Saqr  2021   1 0.20`\
`#>  Saqr / 2021  Saqr  2021   2 0.25`\
`#>  Saqr / 2021  Saqr  2021   3 0.23`\
`#>  Saqr / 2021  Saqr  2021   4 0.22`\
`#>  Saqr / 2021  Saqr  2021   5 0.20`\
`#>  Saqr / 2021  Saqr  2021   6 0.19`\
`#>  Saqr / 2021  Saqr  2021   7 0.22`\
`#>  Saqr / 2021  Saqr  2021   8 0.21`\
`#>  Saqr / 2021  Saqr  2021   9 0.20`\
`#> # ... 11 more rows: print(x, n = Inf) shows them all.`

The column `ami` falls from 1.99 at lag 0 to 0.20 at lag 1 and is 0.25
at lag 2, so the decrease stops at a lag of one day.

## Delay by autocorrelation

With `method = "acf"`, the delay is the first lag at which the
autocorrelation has fallen to the level given in `crossing` (Kantz &
Schreiber, 2004). The default level is zero. The autocorrelation of 2021
stays above zero at every lag up to the default `lag_max` of 20, so the
default returns no delay for that year, with a warning. The value
`crossing = 0.37` asks for the decay of the autocorrelation to about 37%
of its value at lag 0. The column `acf` is the autocorrelation at the
chosen lag.

\
`linear_delay`` ``<-`` `[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``years``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, group ``=`` ``"year"``,`\
`                               method ``=`` ``"acf"``, crossing ``=`` ``0.37``)`\
`linear_delay`\
`#>         unit actor group delay  acf`\
`#>  Saqr / 2021  Saqr  2021     1 0.26`\
`#>  Saqr / 2022  Saqr  2022     1 0.12`

The delay is again 1 day in both years. The
[`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)
function returns the autocorrelation at every lag, here for 2021.

\
`correlation`` ``<-`` `[`autocorrelation`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)`(``linear_delay``, unit ``=`` ``"Saqr / 2021"``)`\
`correlation`\
`#>         unit actor group lag  acf`\
`#>  Saqr / 2021  Saqr  2021   0 1.00`\
`#>  Saqr / 2021  Saqr  2021   1 0.26`\
`#>  Saqr / 2021  Saqr  2021   2 0.36`\
`#>  Saqr / 2021  Saqr  2021   3 0.34`\
`#>  Saqr / 2021  Saqr  2021   4 0.26`\
`#>  Saqr / 2021  Saqr  2021   5 0.30`\
`#>  Saqr / 2021  Saqr  2021   6 0.22`\
`#>  Saqr / 2021  Saqr  2021   7 0.31`\
`#>  Saqr / 2021  Saqr  2021   8 0.24`\
`#>  Saqr / 2021  Saqr  2021   9 0.22`\
`#> # ... 11 more rows: print(x, n = Inf) shows them all.`

The autocorrelation is 0.26 at lag 1, below the level of 0.37, and it
does not approach zero at any lag printed. It measures linear dependence
only, while the mutual information also responds to other forms of
dependence.

## Embedding dimension

The
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
function applies the test of Kennel et al. (1992) at each `dimension` up
to `dim_max`. For every day it takes the nearest other day and adds one
more delayed count. The neighbour is false when the added count moves
the two apart. The column `fnn` is the percentage of false neighbours
under either of the two criteria of the test, `distance` and `size`. A
dimension is large enough where `fnn` approaches zero.

\
`neighbors`` ``<-`` `[`false_neighbors`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)`(``years``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, group ``=`` ``"year"``,`\
`                             delay ``=`` ``1``, dim_max ``=`` ``6``)`\
`neighbors`\
`#>         unit actor group dimension neighbors distance  size   fnn`\
`#>  Saqr / 2021  Saqr  2021         1       364    96.43 14.29 96.43`\
`#>  Saqr / 2021  Saqr  2021         2       363    41.60 13.77 43.25`\
`#>  Saqr / 2021  Saqr  2021         3       362    11.88 12.98 19.34`\
`#>  Saqr / 2021  Saqr  2021         4       361     2.77 16.07 17.17`\
`#>  Saqr / 2021  Saqr  2021         5       360     0.56 19.17 19.17`\
`#>  Saqr / 2021  Saqr  2021         6       359        0 23.68 23.68`\
`#>  Saqr / 2022  Saqr  2022         1       364    96.43 15.38 96.43`\
`#>  Saqr / 2022  Saqr  2022         2       363    48.48 17.63 50.96`\
`#>  Saqr / 2022  Saqr  2022         3       362    12.71 17.96 24.31`\
`#>  Saqr / 2022  Saqr  2022         4       361     3.88 16.34 16.90`\
`#>  Saqr / 2022  Saqr  2022         5       360        0 20.56 20.56`\
`#>  Saqr / 2022  Saqr  2022         6       359     0.28 22.56 22.56`

`fnn` falls up to four dimensions and then rises again. Its lowest value
is 17.17 in 2021 and 16.90 in 2022, and it does not approach zero at any
dimension up to six.

## Cao’s method

The
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
function chooses a dimension with the method of Cao (1997), which was
proposed to avoid the tolerances of the false-neighbours test. Its
statistic `E1` is built from the distances between nearest neighbours
before and after one dimension is added, and it stops changing once the
dimension is large enough. The column `dimension` is the first dimension
at which `E1` reaches `threshold`, 0.95 by default, and changes little
at the next one.

\
`dimensions`` ``<-`` `[`embedding`](https://pak.dynasite.org/DynRQA/reference/embedding.md)`(``years``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, group ``=`` ``"year"``,`\
`                                delay ``=`` ``1``)`\
`dimensions`\
`#>         unit actor group dimension   E1`\
`#>  Saqr / 2021  Saqr  2021         7 0.96`\
`#>  Saqr / 2022  Saqr  2022         8 0.96`

The chosen dimensions are 7 for 2021 and 8 for 2022. The
false-neighbours table had its lowest percentage at four dimensions, so
the two diagnostics give different answers and neither gives a small
dimension.

The
[`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md)
function returns the statistics at every dimension. `E1` is the
statistic described above. `E2` is built in the same way from the values
that follow nearest neighbours, and it stays near 1 at every dimension
for random data. Both are missing at the largest dimension because each
compares a dimension with the next.

\
`cao`` ``<-`` `[`cao_statistics`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md)`(``dimensions``, unit ``=`` ``"Saqr / 2021"``)`\
`cao`\
`#>         unit actor group dimension      E E_star   E1   E2`\
`#>  Saqr / 2021  Saqr  2021         1 726.55   1.06 0.02 0.88`\
`#>  Saqr / 2021  Saqr  2021         2  17.23   0.94 0.30 0.97`\
`#>  Saqr / 2021  Saqr  2021         3   5.13   0.91 0.60 0.99`\
`#>  Saqr / 2021  Saqr  2021         4   3.08   0.90 0.73 0.98`\
`#>  Saqr / 2021  Saqr  2021         5   2.25   0.88 0.84 1.03`\
`#>  Saqr / 2021  Saqr  2021         6   1.90   0.90 0.85 0.98`\
`#>  Saqr / 2021  Saqr  2021         7   1.62   0.89 0.96 1.03`\
`#>  Saqr / 2021  Saqr  2021         8   1.55   0.91 0.89 0.95`\
`#>  Saqr / 2021  Saqr  2021         9   1.38   0.87 0.94 0.99`\
`#>  Saqr / 2021  Saqr  2021        10   1.30   0.86   NA   NA`

In 2021, `E1` rises from 0.02 at one dimension to 0.96 at seven, and
`E2` is 0.88 at one dimension and between 0.95 and 1.03 at the others.
Because the diagnostics do not agree on a dimension, the fit below keeps
the counts as observed (`embed = 1`, the default), and the sensitivity
section shows what changes in two and three dimensions.

## Radius

Two days recur when their counts differ by at most the radius. The
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md)
function finds, for each year, the smallest radius at which the
percentage of recurrent pairs reaches `target`. A common recurrence rate
keeps the measures comparable across series (Marwan, 2011). The
`normalize = "zscore"` argument standardizes each year with its own mean
and standard deviation, so the radius is expressed in standard
deviations of that year’s counts.

\
`radii`` ``<-`` `[`radius`](https://pak.dynasite.org/DynRQA/reference/radius.md)`(``years``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, group ``=`` ``"year"``,`\
`                        target ``=`` ``5``, normalize ``=`` ``"zscore"``)`\
`radii`\
`#>         unit actor group target radius   RR`\
`#>  Saqr / 2021  Saqr  2021   5.00   0.07 5.00`\
`#>  Saqr / 2022  Saqr  2022   5.00   0.06 5.01`

The radius is 0.07 standard deviations in 2021 and 0.06 in 2022. The
column `RR` is the recurrence rate reached.

## Fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) takes the
same arguments, with the target given as `target_rr`, and returns the
measures of Marwan et al. (2007) for each year. `DET` (determinism) is
the percentage of recurrent points on diagonal lines of at least two
points, which form when a run of counts is repeated in the same order.
`LAM` (laminarity) is the same percentage for vertical lines, which form
when the counts stay near one level on consecutive days.
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns.

\
`fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``years``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, group ``=`` ``"year"``,`\
`           normalize ``=`` ``"zscore"``, target_rr ``=`` ``5``)`\
`fit`\
`#>         unit actor group   n radius   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR`\
`#>  Saqr / 2021  Saqr  2021 365   0.07 5.00 15.14    317  365 3.18 0.18  0.17 12.11 2.06    3  3.03   0  0.24`\
`#>  Saqr / 2022  Saqr  2022 365   0.06 5.01 14.24    287  365 3.31 0.22  0.20 19.80 2.08    5  2.84   0  0.29`

`DET` is 15.14 in 2021 and 14.24 in 2022. `LAM` differs more: 12.11 and
19.80. `maxL`, the longest diagonal line, equals `n` because every day
recurs with itself and this main diagonal is kept by default
(`theiler = 0`).

## Recurrence plot

The recurrence plot of one year, selected with `unit`, shows where the
recurrences fall. Both axes are the day of the year, and a mark shows
two days that recur. The `point_size = 3` argument draws each mark three
cells wide, which keeps the marks of a long series visible. Neighbouring
marks then overlap and lines look thicker than they are.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Saqr / 2021"``, point_size ``=`` ``3``)`

![](vignette-long-series_files/figure-html/plot-fit-1.png)

The marks are spread over the whole year as single points and short
runs. They are sparse in two bands, around days 30 to 55 and days 195 to
225.

The `style = "distance"` view shades every cell by the distance between
its two days, darkest where they are closest, so the picture does not
depend on the radius.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Saqr / 2021"``, style ``=`` ``"distance"``)`

![](vignette-long-series_files/figure-html/plot-distance-1.png)

The same two bands are light: the counts of those days are far from the
counts of most other days in 2021.

The `style = "difference"` view, a display of this package with no
counterpart in the recurrence literature, colours each cell by the count
of the day on the horizontal axis minus the count of the day on the
vertical axis. A cell is blue where the horizontal day had more steps,
red where it had fewer and white where the two were nearly equal. The
colour steps are placed at shares of all pairs, and the key gives the
standardized difference at each step.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Saqr / 2021"``, style ``=`` ``"difference"``)`

![](vignette-long-series_files/figure-html/plot-difference-1.png)

The column of days 30 to 55 is mostly red, so those days had fewer steps
than most other days of the year. The column of days 195 to 225 is
mostly blue, so those days had more.

## Change over time

The
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
function recomputes the measures in windows of `window` consecutive
days, moved forward by `step`, with the settings and the radius of each
year from the fit. The result has one row per year and window. The
columns `start` and `end` give the days of the year covered. The print
shows the ten windows of 2021.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``fit``, window ``=`` ``90``, step ``=`` ``30``)`\
`windows`\
`#>         unit actor group window start end   RR   DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Saqr / 2021  Saqr  2021      1     1  90 5.65 29.26     23   90  5.83 0.18  0.26  9.83 2.05    3  5.17 0.01  0.18`\
`#>  Saqr / 2021  Saqr  2021      2    31 120 6.35 26.07     23   90  5.83 0.18  0.26 16.73 2.05    3  4.11 0.01  0.19`\
`#>  Saqr / 2021  Saqr  2021      3    61 150 7.51 21.71     21   90  6.29 0.50  0.46 16.61 2.02    3  2.89 0.01  0.10`\
`#>  Saqr / 2021  Saqr  2021      4    91 180 6.42 23.85     17   90  7.29 0.58  0.53  8.27 2.05    3  3.71 0.01  0.19`\
`#>  Saqr / 2021  Saqr  2021      5   121 210 5.06 25.85      9   90 11.78 0.35  0.50  5.37 2.00    2  5.11 0.01     0`\
`#>  Saqr / 2021  Saqr  2021      6   151 240 4.37 29.94      9   90 11.78 0.35  0.50  8.47 2.00    2  6.85 0.01     0`\
`#>  Saqr / 2021  Saqr  2021      7   181 270 5.01 26.11      9   90 11.78 0.35  0.50 13.05 2.04    3  5.21 0.01  0.16`\
`#>  Saqr / 2021  Saqr  2021      8   211 300 6.12 26.61     21   90  6.29 0.50  0.46 12.30 2.03    3  4.35 0.01  0.15`\
`#>  Saqr / 2021  Saqr  2021      9   241 330 7.73 23.32     29   90  5.03 0.15  0.22 15.65 2.13    3  3.02 0.01  0.39`\
`#>  Saqr / 2021  Saqr  2021     10   271 360 8.44 24.27     39   90  4.26 0.12  0.17 16.96 2.11    3  2.87 0.01  0.34`\
`#>  Saqr / 2022  Saqr  2022      1     1  90 8.54 23.99     39   90  4.26 0.12  0.17 24.57 2.10    5  2.81 0.01  0.29`\
`#>  Saqr / 2022  Saqr  2022      2    31 120 7.51 24.01     29   90  5.03 0.15  0.22 22.70 2.09    3  3.20 0.01  0.30`\
`#>  Saqr / 2022  Saqr  2022      3    61 150 7.04 24.91     27   90  5.26 0.16  0.23 22.46 2.06    3  3.54 0.01  0.24`\
`#>  Saqr / 2022  Saqr  2022      4    91 180 5.80 25.96     17   90  7.18 0.22  0.32 19.15 2.05    3  4.47 0.01  0.18`\
`#>  Saqr / 2022  Saqr  2022      5   121 210 5.09 27.67     13   90  8.77 0.27  0.39 12.14 2.00    2  5.44 0.01     0`\
`#>  Saqr / 2022  Saqr  2022      6   151 240 6.49 28.52     29   90  5.17 0.55  0.50 26.62 2.09    3  4.39 0.01  0.30`\
`#>  Saqr / 2022  Saqr  2022      7   181 270 5.85 27.85     21   90  6.29 0.50  0.46 25.53 2.09    3  4.76 0.01  0.29`\
`#>  Saqr / 2022  Saqr  2022      8   211 300 5.58 25.66     13   90  8.92 0.69  0.63 25.44 2.05    3  4.60 0.01  0.21`\
`#>  Saqr / 2022  Saqr  2022      9   241 330 4.79 24.23      3   90 31.33 0.64  0.92 16.24 2.10    3  5.06 0.01  0.33`\
`#>  Saqr / 2022  Saqr  2022     10   271 360 4.35 26.70      3   90 31.33 0.64  0.92 13.07 2.19    3  6.15 0.01  0.49`

The plot shows one measure across the windows.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"RR"``)`

![](vignette-long-series_files/figure-html/plot-windows-1.png)

`RR` in 2021 ranges from 4.37 in the window of days 151 to 240 to 8.44
in the last window. In 2022 it falls from 8.54 in the first window to
4.35 in the last. The main diagonal is a larger share of a 90-day plot,
which raises `RR` and `DET` in every window, so the windows are compared
with each other.

## Surrogate test

The
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
function compares each measure with its values in surrogate series
(Theiler et al., 1992). With `method = "shuffle"`, the order of each
year’s counts is permuted `iter` times. The counts and the recurrence
rate stay the same, and any dependence on order is removed.
[`summary()`](https://rdrr.io/r/base/summary.html) returns one row per
year and measure named in `measures`. The column `observed` is the value
of the fit, `surrogate_mean` and `surrogate_sd` describe the shuffled
series, and `p_adjusted` corrects `p` for the two years with the
Benjamini-Hochberg method.

\
`null`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`order_test`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``null``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`order_test`\
`#>         unit actor group measure observed surrogate_mean surrogate_sd    z surrogates     p p_adjusted`\
`#>  Saqr / 2021  Saqr  2021     DET    15.14          14.09         0.69 1.51        199 0.145      0.290`\
`#>  Saqr / 2021  Saqr  2021     LAM    12.11          11.99         2.18 0.05        199 0.975      0.975`\
`#>  Saqr / 2022  Saqr  2022     DET    14.24          14.13         0.79 0.14        199 0.925      0.925`\
`#>  Saqr / 2022  Saqr  2022     LAM    19.80          12.94         2.44 2.81        199 0.015      0.030`

`DET` is close to the mean of the shuffled series in both years. `LAM`
in 2022 is 19.80 against a surrogate mean of 12.94, with an adjusted `p`
of 0.030. `LAM` in 2021 is within the range of its shuffles.

## Sensitivity to settings

The [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
function repeats the fit over every combination of the values given for
its settings, here three target recurrence rates and three embedding
dimensions. The result has one row per setting and year.

\
`alternatives`` ``<-`` `[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, target_rr ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``5``, ``10``)``, embed ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``3``)``)`\
`alternatives`\
`#>  setting target_rr embed        unit actor group    RR   DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR`\
`#>        1      2.00     1 Saqr / 2021  Saqr  2021  2.01 17.17     47  365  9.77 0.28  0.25  3.14 2.00    2  8.56   0     0`\
`#>        1      2.00     1 Saqr / 2022  Saqr  2022  2.01 16.54     39  365 11.36 0.32  0.29  8.51 2.00    2  8.22   0     0`\
`#>        2      5.00     1 Saqr / 2021  Saqr  2021  5.00 15.14    317  365  3.18 0.18  0.17 12.11 2.06    3  3.03   0  0.24`\
`#>        2      5.00     1 Saqr / 2022  Saqr  2022  5.01 14.24    287  365  3.31 0.22  0.20 19.80 2.08    5  2.84   0  0.29`\
`#>        3     10.00     1 Saqr / 2021  Saqr  2021 10.00 22.95   1255  365  2.44 0.45  0.25 28.31 2.24    5  2.29   0  0.61`\
`#>        3     10.00     1 Saqr / 2022  Saqr  2022 10.00 22.16   1223  365  2.41 0.38  0.24 33.20 2.29    6  2.22   0  0.65`\
`#>        4      2.00     2 Saqr / 2021  Saqr  2021  2.00 38.34    297  364  3.42 0.56  0.35 12.30 2.14    5 19.17   0  0.43`\
`#>        4      2.00     2 Saqr / 2022  Saqr  2022  2.00 35.14    259  364  3.60 0.55  0.40 15.61 2.46    5 17.56   0  0.84`\
`#>        5      5.00     2 Saqr / 2021  Saqr  2021  5.00 46.09   1139  364  2.68 0.79  0.41 28.55 2.33    6  9.22   0  0.72`\
`#>        5      5.00     2 Saqr / 2022  Saqr  2022  5.00 44.88   1109  364  2.68 0.78  0.44 30.65 2.59   14  8.98   0  1.00`\
`#>        6     10.00     2 Saqr / 2021  Saqr  2021 10.00 58.48   2827  364  2.74 1.07  0.49 46.29 2.67   12  5.85   0  1.10`\
`#>        6     10.00     2 Saqr / 2022  Saqr  2022 10.00 57.25   2795  364  2.71 1.04  0.43 48.42 2.94   17  5.73   0  1.28`\
`#>        7      2.00     3 Saqr / 2021  Saqr  2021  2.00 57.38    463  363  3.27 0.95  0.53 19.04 2.41    5 28.67   0  0.84`\
`#>        7      2.00     3 Saqr / 2022  Saqr  2022  2.00 56.09    443  363  3.34 0.97  0.50 24.08 2.63   11 28.03   0  1.04`\
`#>        8      5.00     3 Saqr / 2021  Saqr  2021  5.00 64.64   1411  363  3.02 1.20  0.58 37.15 2.63   13 12.93   0  1.07`\
`#>        8      5.00     3 Saqr / 2022  Saqr  2022  5.00 65.94   1471  363  2.95 1.15  0.46 43.39 2.99   16 13.19   0  1.27`\
`#>        9     10.00     3 Saqr / 2021  Saqr  2021 10.00 75.06   3061  363  3.23 1.46  0.57 55.75 3.13   15  7.51   0  1.43`\
`#>        9     10.00     3 Saqr / 2022  Saqr  2022 10.00 74.71   3089  363  3.19 1.42  0.53 58.91 3.49   18  7.47   0  1.58`

At a target of 5, `DET` in 2021 is 15.14 without embedding and 46.09 in
two dimensions. Embedded points that follow each other share counts,
which lengthens the diagonal lines. The value of `DET` depends on the
dimension, and the `DET` of the two years stays close in every row
printed.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``                         ``# the measures, one row per year`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``windows``)``                     ``# every year and window`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``null``)``                        ``# the surrogate test of every measure`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``alternatives``)``                 ``# every setting and year`\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``)``                    ``# diagonal and vertical lines of each year`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``)``                     ``# times between recurrences`\
[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``fit``)``                ``# fading of recurrence with time distance`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``delays``, unit ``=`` ``"Saqr / 2021"``)``                       ``# mutual information against the lag`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dimensions``, unit ``=`` ``"Saqr / 2021"``)``                   ``# Cao's statistics against the dimension`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``radii``, unit ``=`` ``"Saqr / 2021"``)``                      ``# recurrence rate against the radius`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Saqr / 2022"``, point_size ``=`` ``3``)``         ``# the recurrence plot of 2022`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"LAM"``)``                          ``# laminarity across the windows`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``null``, measure ``=`` ``"LAM"``, unit ``=`` ``"Saqr / 2022"``)``       ``# surrogate values and the observed value`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``alternatives``, measure ``=`` ``"DET"``)``                      ``# mean of a measure against the setting`\
\
`# Other settings and functions`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"iaaft"``, iter ``=`` ``199``, seed ``=`` ``1``)``   ``# surrogates that keep the autocorrelation`\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, theiler ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``1``)``)``                      ``# with and without the main diagonal`\
[`recurrence_network`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)`(``fit``)``                                      ``# days as nodes, recurrences as links`

## Assumptions

- Each year is standardized with one mean and one standard deviation,
  which suits a series with a stable level.
- Each year has its own radius, so the recurrence rate is the same and
  the distance that counts as recurrent differs between years.
- The measures depend on the target rate, the minimum line length of two
  and the embedding dimension, which the two diagnostics did not settle.
- The calendar years and the windows of 90 days are choices of the
  analyst. Overlapping windows share days, so neighbouring windows are
  dependent.
- The shuffle test responds to any dependence on order, a change in
  level as well as persistence from day to day, and does not tell them
  apart.

## References

Cao, L. (1997). Practical method for determining the minimum embedding
dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.

Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
strange attractors from mutual information. *Physical Review A, 33*(2),
1134-1140.

Kantz, H., & Schreiber, T. (2004). *Nonlinear time series analysis* (2nd
ed.). Cambridge University Press.

Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
embedding dimension for phase-space reconstruction using a geometrical
construction. *Physical Review A, 45*(6), 3403-3411.

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.
