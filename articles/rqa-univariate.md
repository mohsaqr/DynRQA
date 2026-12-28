# Univariate recurrence quantification analysis of a daily step-count series

Recurrence quantification analysis captures how a time series returns to
values it has taken before. A recurrence plot marks every pair of time
points with similar values, and the measures summarize how many pairs
recur and whether the recurrences form lines, which indicate repeated
sequences or persistence at one level.

This page analyses one continuous series: the steps one person walked on
each of 861 consecutive days. It follows the series from the choice of
the delay, the embedding dimension and the radius to the fit and its
plots, then describes the lines, the recurrence trend, the white lines,
the lacunarity and the recurrence network, follows the measures over
time, and ends with two surrogate tests, a bootstrap interval, a
sensitivity analysis and a comparison of the calendar years. The
analysis of coded actions is in the categorical page, and the analysis
of several series at once in the multivariate page.

## Data

`step_data` is included in the package. It holds the daily step count of
one person from 18 November 2020 to 28 March 2023, without a missing
day.

- **Person:** `ID`, the same on every row.
- **Order:** `Seq` numbers the days from 1 to 861.
- **Value:** `Steps`, the number of steps on that day.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
[`head`](https://rdrr.io/r/utils/head.html)`(``step_data``)`\
`#>         date Steps Seq   ID`\
`#> 1 2020-11-18  4067   1 Saqr`\
`#> 2 2020-11-19  8596   2 Saqr`\
`#> 3 2020-11-20  8087   3 Saqr`\
`#> 4 2020-11-21 10758   4 Saqr`\
`#> 5 2020-11-22 13385   5 Saqr`\
`#> 6 2020-11-23  9891   6 Saqr`

The counts range from 120 to 25,096 steps, with a mean of 13,807.

## Step 1. Delay

The delay is the lag at which a value carries little information about
the values that follow it.
[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) takes
the first lag at which the average mutual information stops decreasing
(Fraser & Swinney, 1986).

\
`chosen_delay`` ``<-`` `[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``)`\
`chosen_delay`\
`#>  unit actor delay  ami`\
`#>  Saqr  Saqr     1 0.15`

[`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)
returns the curve behind that choice, with one row per lag.

\
`information`` ``<-`` `[`mutual_information`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)`(``chosen_delay``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``information``, n ``=`` ``6``)`\
`#>  unit actor lag  ami`\
`#>  Saqr  Saqr   0 2.11`\
`#>  Saqr  Saqr   1 0.15`\
`#>  Saqr  Saqr   2 0.17`\
`#>  Saqr  Saqr   3 0.12`\
`#>  Saqr  Saqr   4 0.15`\
`#>  Saqr  Saqr   5 0.14`\
`#> # ... 15 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``chosen_delay``)`

![](rqa-univariate_files/figure-html/plot-delay-1.png)

The information falls from 2.11 at lag 0, where the series is compared
with itself, to 0.15 at lag 1, and stays between 0.11 and 0.17 at every
later lag. The first lag at which it stops decreasing is 1, so one day
already removes most of what the count of one day says about another.

With `method = "acf"` the delay is the first lag at which the
autocorrelation reaches 0 (Kantz & Schreiber, 2004).
[`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)
returns that curve.

\
`by_correlation`` ``<-`` `[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`                        method ``=`` ``"acf"``)`\
`#> Warning: 1 sequence(s) have no autocorrelation at or below 0 up to lag_max = 20: delay is NA.`\
`correlations`` ``<-`` `[`autocorrelation`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)`(``by_correlation``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``correlations``, n ``=`` ``6``)`\
`#>  unit actor lag  acf`\
`#>  Saqr  Saqr   0 1.00`\
`#>  Saqr  Saqr   1 0.22`\
`#>  Saqr  Saqr   2 0.21`\
`#>  Saqr  Saqr   3 0.20`\
`#>  Saqr  Saqr   4 0.15`\
`#>  Saqr  Saqr   5 0.19`\
`#> # ... 15 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_correlation``)`

![](rqa-univariate_files/figure-html/plot-acf-1.png)

The autocorrelation is 0.22 at lag 1 and still 0.14 at lag 20. It does
not reach 0, which the warning reports, so this criterion returns no
delay. A small correlation that persists over all 20 lags is what a
series with a slowly changing level produces.

## Step 2. Embedding dimension

A single value may not identify the state of a system. Time-delay
embedding replaces each value by a vector of `embed` values taken
`delay` apart, and two functions estimate how many values are needed.
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
counts, for every dimension, the nearest neighbours that move apart when
one more value is added (Kennel et al., 1992). In the right dimension
the percentage `fnn` is close to 0.

\
`false_near`` ``<-`` `[`false_neighbors`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`                              delay ``=`` ``1``, dim_max ``=`` ``8``)`\
`false_near`\
`#>  unit actor dimension neighbors distance  size   fnn`\
`#>  Saqr  Saqr         1       860    97.79 12.79 97.79`\
`#>  Saqr  Saqr         2       859    56.23 12.81 58.21`\
`#>  Saqr  Saqr         3       858    16.90 14.10 24.13`\
`#>  Saqr  Saqr         4       857     3.38 15.40 17.15`\
`#>  Saqr  Saqr         5       856     0.23 17.99 17.99`\
`#>  Saqr  Saqr         6       855     0.12 20.23 20.23`\
`#>  Saqr  Saqr         7       854        0 26.23 26.23`\
`#>  Saqr  Saqr         8       853        0 30.25 30.25`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``false_near``)`

![](rqa-univariate_files/figure-html/plot-fnn-1.png)

`fnn` falls from 97.79 in one dimension to its lowest value, 17.15, at
dimension 4, and then rises again. It never approaches 0. The two
columns before it are the two criteria of the method: `distance` counts
neighbours that move apart relative to their distance, and `size` counts
neighbours that end up far apart relative to the size of the series. The
second criterion was added for noisy series, where the neighbours in
high dimensions are not close to begin with, and here it is the one that
rises.

[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
follows Cao (1997). `E1` compares the distance between neighbours in one
dimension with the next and stops changing once the dimension is large
enough. `E2` separates a deterministic series from a random one: for
random data it is close to 1 in every dimension.

\
`chosen_dimension`` ``<-`` `[`embedding`](https://pak.dynasite.org/DynRQA/reference/embedding.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`                              delay ``=`` ``1``, dim_max ``=`` ``12``)`\
`chosen_dimension`\
`#>  unit actor dimension   E1`\
`#>  Saqr  Saqr         9 0.96`

\
`statistics`` ``<-`` `[`cao_statistics`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md)`(``chosen_dimension``)`\
`statistics`\
`#>  unit actor dimension       E E_star   E1   E2`\
`#>  Saqr  Saqr         1 1050.60   1.04 0.03 0.94`\
`#>  Saqr  Saqr         2   28.05   0.97 0.26 1.02`\
`#>  Saqr  Saqr         3    7.30   0.99 0.50 1.00`\
`#>  Saqr  Saqr         4    3.68   0.99 0.71 0.96`\
`#>  Saqr  Saqr         5    2.61   0.95 0.79 1.00`\
`#>  Saqr  Saqr         6    2.05   0.95 0.88 1.01`\
`#>  Saqr  Saqr         7    1.81   0.96 0.89 0.97`\
`#>  Saqr  Saqr         8    1.61   0.93 0.91 0.98`\
`#>  Saqr  Saqr         9    1.48   0.91 0.96 0.99`\
`#>  Saqr  Saqr        10    1.41   0.90 0.93 1.00`\
`#>  Saqr  Saqr        11    1.31   0.91 0.98 1.01`\
`#>  Saqr  Saqr        12    1.29   0.91   NA   NA`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``chosen_dimension``)`

![](rqa-univariate_files/figure-html/plot-embedding-1.png)

`E1` reaches the threshold of 0.95 only at dimension 9. `E2` lies
between 0.94 and 1.02 over all dimensions, which is the pattern Cao
describes for a random series. Neither method points to a
low-dimensional state behind the counts, so the series is analysed
without embedding (`embed = 1`, the default): each day is compared by
its own count. Step 12 shows what the choice changes.

## Step 3. Radius

Two days recur when their counts differ by at most the radius.
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) finds
the smallest radius at which the percentage of recurrent pairs reaches
`target`; a fixed rate keeps the measures comparable across series
(Marwan, 2011). With `normalize = "zscore"` the counts are standardized
with their own mean and standard deviation, so the radius is in standard
deviations.

\
`chosen_radius`` ``<-`` `[`radius`](https://pak.dynasite.org/DynRQA/reference/radius.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`                        target ``=`` ``5``, normalize ``=`` ``"zscore"``)`\
`chosen_radius`\
`#>  unit actor target radius   RR`\
`#>  Saqr  Saqr   5.00   0.07 5.01`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``chosen_radius``)`

![](rqa-univariate_files/figure-html/plot-radius-1.png)

The radius is 0.07 standard deviations, about 228 steps.
[`radius_curve()`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md)
returns the recurrence rate at every radius the series can take. The
rows around the target show how finely the rate can be set.

\
`curve`` ``<-`` `[`radius_curve`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md)`(``chosen_radius``)`\
`near_target`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``curve``, ``rr`` ``>`` ``4.98`` ``&`` ``rr`` ``<`` ``5.03``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``near_target``, digits ``=`` ``4``)`\
`#>  unit radius recurrent       cells     rr`\
`#>  Saqr 0.0726     36953 741321.0000 4.9848`\
`#>  Saqr 0.0729     37115 741321.0000 5.0066`\
`#>  Saqr 0.0732     37277 741321.0000 5.0285`

The curve has 15,396 rows, one per distinct distance between two days.
Near the target the rate rises by 0.02 percentage points from one row to
the next, so a target of 5% is reached almost exactly, at 5.01.

## Step 4. Fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) takes the
same arguments, with the target given as `target_rr`, and returns the
measures of Marwan et al. (2007). `RR` is the percentage of pairs that
recur. `DET` (determinism) is the percentage of recurrent points on
diagonal lines of at least two points, which form when a run of counts
is repeated in the same order. `LAM` (laminarity) is the same percentage
for vertical lines, which form when the counts stay near one level on
consecutive days. `L` and `TT` are the mean lengths of the diagonal and
the vertical lines.
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns.

\
`fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`           normalize ``=`` ``"zscore"``, target_rr ``=`` ``5``)`\
`fit`\
`#>  unit actor   n radius   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR`\
`#>  Saqr  Saqr 861   0.07 5.01 13.01   1923  861 2.51 0.25  0.18 18.42 2.14    5  2.60   0  0.43`

`DET` is 13.01 and `LAM` is 18.42: most recurrent points lie on no line,
and more lie on vertical than on diagonal lines. The longest vertical
line, `maxV`, covers 5 days. `maxL` is 861, the length of the series,
because every day recurs with itself and this main diagonal is kept by
default (`theiler = 0`).

## Step 5. Recurrence plot

Both axes of the recurrence plot are the day, and a filled cell marks
two days that recur. With `style = "sequence"` the series is drawn along
both axes.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, style ``=`` ``"sequence"``, point_size ``=`` ``3``)`

![](rqa-univariate_files/figure-html/plot-sequence-1.png)

The points are spread over the whole plot, and their density varies in
broad bands. They are densest around the centre, roughly between days
300 and 500, where the series along the axes moves in a narrow band. Two
light bands stand out. The one near day 250 is a period of high counts,
with a mean of 17,660 steps over days 241 to 260. The one near day 770
is a period in which the counts swung widely, with a standard deviation
of 5,300 steps over days 761 to 780, against 2,159 over days 300 to 500.

With `style = "structure"` each recurrent point takes the colour of the
structure it belongs to: a diagonal line, a vertical line, both, or
neither. These are the points that `DET` and `LAM` count, and the key
gives the share of each. The share on diagonal lines plus the share on
both equals `DET`.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, style ``=`` ``"structure"``, point_size ``=`` ``3``)`

![](rqa-univariate_files/figure-html/plot-structure-1.png)

Grey, the colour of isolated points, dominates everywhere. The lines are
scattered among them and do not gather in one block.

The next two views show the differences between days before the radius
is applied. `style = "distance"` shades every pair by its distance,
darkest where the counts are closest. The colour steps are placed at
shares of all pairs, listed in the key.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, style ``=`` ``"distance"``)`

![](rqa-univariate_files/figure-html/plot-distance-1.png)

The darkest region again lies between about days 300 and 500. The light
lines that cross the plot are single days with unusual counts, which are
far from almost every other day.

`style = "difference"` adds the direction: a cell shows the count on the
horizontal axis minus the count on the vertical axis, blue where it is
higher and red where it is lower. This view is a display of this package
with no counterpart in the recurrence literature, so it is read as a
picture of the data.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, style ``=`` ``"difference"``)`

![](rqa-univariate_files/figure-html/plot-difference-1.png)

The columns of the first 100 days are mostly red: the person walked less
then than on most other days. The columns near day 250 are blue, the
period of high counts, and in the columns after day 700 narrow blue and
red stripes alternate.

## Step 6. Line lengths

[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
tabulates the lines behind `DET` and `LAM`. The column `count` is the
number of lines of each `length`, and `counted` marks the lengths that
reach the minimum of two points.

\
`lengths_of_lines`` ``<-`` `[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``)`\
`lengths_of_lines`\
`#>  unit     type length count counted`\
`#>  Saqr diagonal      1 32286   FALSE`\
`#>  Saqr diagonal      2  1802    TRUE`\
`#>  Saqr diagonal      3   116    TRUE`\
`#>  Saqr diagonal      4     4    TRUE`\
`#>  Saqr diagonal    861     1    TRUE`\
`#>  Saqr vertical      1 30278   FALSE`\
`#>  Saqr vertical      2  2799    TRUE`\
`#>  Saqr vertical      3   341    TRUE`\
`#>  Saqr vertical      4    39    TRUE`\
`#>  Saqr vertical      5    12    TRUE`

The one diagonal line of 861 points is the main diagonal. Apart from it,
the longest has four points, which is a run of four days whose counts
recur elsewhere in the same order, and 1,802 of the counted diagonal
lines have two. The main diagonal would stretch the axis of a plot of
these lengths, so the fit is repeated with `theiler = 1`, which leaves
it out.

\
`off_diagonal`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`                    normalize ``=`` ``"zscore"``, target_rr ``=`` ``5``, theiler ``=`` ``1``)`\
`off_diagonal`\
`#>  unit actor   n radius   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Saqr  Saqr 861   0.07 5.02 11.17   2008    4 2.07 0.25  0.23 18.45 2.15    5  2.23 0.25  0.43`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``off_diagonal``, type ``=`` ``"lines"``)`

![](rqa-univariate_files/figure-html/plot-lines-1.png)

Both distributions fall steeply on the logarithmic scale, and the
vertical lines reach greater lengths than the diagonal lines. Without
the main diagonal `DET` is 11.17 instead of 13.01.

## Step 7. Recurrence trend, white lines and lacunarity

Three functions describe the plot as a whole.
[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
fits a straight line to the percentage of recurrent points on each
diagonal against its distance from the main diagonal, and `TREND` is the
slope multiplied by 1000 (Webber & Zbilut, 1994). A negative value
indicates that recurrence fades with the distance in time. The outermost
diagonals hold few cells and are left out; `diagonals` is the number
used.

\
`trend`` ``<-`` `[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``fit``)`\
`trend`\
`#>  unit actor diagonals TREND`\
`#>  Saqr  Saqr       774 -3.85`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trend``)`

![](rqa-univariate_files/figure-html/plot-trend-1.png)

`TREND` is -3.85: over 100 days of distance the fitted recurrence rate
falls by 0.39 percentage points. The points of the plot scatter around
the line much more widely than the line falls, so days far apart recur
nearly as often as days close together.

[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
summarizes the runs of non-recurrent cells in the columns of the plot.
The length of a run is the number of days the series stays away from a
count before it returns to it (Ngamga et al., 2012). `NWLINE` is the
number of runs, `W` their mean length, `maxW` the longest and `WENTR`
the entropy of their lengths.

\
`white`` ``<-`` `[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``)`\
`white`\
`#>  unit actor NWLINE     W maxW WENTR`\
`#>  Saqr  Saqr  32608 19.12  751  3.75`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``white``)`

![](rqa-univariate_files/figure-html/plot-white-1.png)

On average the series stays away from a count for 19.12 days. The number
of runs falls with their length, and a few runs last several hundred
days; the longest lasts 751.

[`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)
measures how unevenly the recurrent points fill the plot (Braun et al.,
2021). The plot is cut into square boxes of `box` days on each side and
the recurrent points in each box are counted. `lacunarity` is 1 when
every box holds the same number of points and rises as the counts differ
more. `normalized` also takes the non-recurrent cells into account and
runs from 0 towards 1.

\
`gaps`` ``<-`` `[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``fit``)`\
`gaps`\
`#>  unit actor box  boxes lacunarity normalized`\
`#>  Saqr  Saqr   2 184900       6.38       0.86`\
`#>  Saqr  Saqr   4  46225       2.63       0.62`\
`#>  Saqr  Saqr   8  11449       1.61       0.38`\
`#>  Saqr  Saqr  16   2809       1.28       0.22`\
`#>  Saqr  Saqr  32    676       1.19       0.16`\
`#>  Saqr  Saqr  64    169       1.14       0.12`\
`#>  Saqr  Saqr 128     36       1.10       0.09`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gaps``)`

![](rqa-univariate_files/figure-html/plot-lacunarity-1.png)

`lacunarity` falls from 6.38 with boxes of two days to 1.19 with boxes
of 32, about a month, and 1.10 with the largest boxes. The points are
spread unevenly from day to day and nearly evenly over months.

## Step 8. Recurrence network

[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
reads the plot as a network: days are nodes, and two days are linked
when they recur (Marwan et al., 2009; Donner et al., 2010). A day is not
linked to itself. `density` is the share of possible links that are
present, `transitivity` the share of connected triples of days that form
a triangle, `path_length` the mean shortest path between connected days
and `components` the number of connected parts.

\
`network`` ``<-`` `[`recurrence_network`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)`(``fit``)`\
`network`\
`#>  unit actor nodes links density transitivity clustering path_length assortativity components`\
`#>  Saqr  Saqr   861 18127    0.05         0.75       0.74       13.66          0.96         15`

0.05 of the possible links are present, which is the recurrence rate
without the main diagonal. The mean shortest path has 13.66 links: days
with similar counts are linked directly, and days with different counts
only through a chain of days with counts in between.

[`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)
returns the measures of every day. `degree` is the number of other days
a day recurs with, and `local_clustering` the share of its neighbours
that are linked with each other.

\
`nodes`` ``<-`` `[`recurrence_nodes`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)`(``network``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``nodes``, n ``=`` ``6``)`\
`#>  unit actor node degree local_clustering betweenness closeness`\
`#>  Saqr  Saqr    1      0               NA           0        NA`\
`#>  Saqr  Saqr    2     11             0.67    11192.56      0.04`\
`#>  Saqr  Saqr    3      5             0.90      956.66      0.04`\
`#>  Saqr  Saqr    4     14             0.84     2519.97      0.06`\
`#>  Saqr  Saqr    5     67             0.74     3841.11      0.10`\
`#>  Saqr  Saqr    6     16             0.78     1107.47      0.05`\
`#> # ... 855 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, measure ``=`` ``"degree"``)`

![](rqa-univariate_files/figure-html/plot-network-1.png)

The mean `degree` is 30.09 over the first 120 days, 34.48 over days 226
to 283 and 52.49 over days 300 to 500. A day with a common count recurs
with many others, and a day with a rare count with few: 6 days recur
with no other day, and each is a component of its own.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, measure ``=`` ``"local_clustering"``)`

![](rqa-univariate_files/figure-html/plot-clustering-1.png)

`local_clustering` is close to 0.75 for most days. This is a property of
a series compared one value at a time: two counts that are both within
the radius of a third are often within the radius of each other. The
days that reach 1 have few neighbours, all of them similar to one
another.

## Step 9. Windowed analysis

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
recomputes the measures in windows of `window` consecutive days, moved
forward by `step`, with the settings and the radius of the fit (Webber &
Zbilut, 2005). Here a window covers 90 days and moves by 30. The columns
`start` and `end` give the days covered.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``fit``, window ``=`` ``90``, step ``=`` ``30``)`\
`by_window`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``windows``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``by_window``, n ``=`` ``26``)`\
`#>  unit actor window start end    RR   DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Saqr  Saqr      1     1  90  5.48 28.83     19   90  6.74 0.54  0.49 16.22 2.77    4  5.26 0.01  0.88`\
`#>  Saqr  Saqr      2    31 120  6.25 31.62     35   90  4.57 0.35  0.32 23.32 2.51    4  5.06 0.01  0.79`\
`#>  Saqr  Saqr      3    61 150  6.62 27.99     31   90  4.84 0.14  0.21 16.23 2.07    3  4.23 0.01  0.26`\
`#>  Saqr  Saqr      4    91 180  7.51 24.67     31   90  4.84 0.14  0.21 19.74 2.07    3  3.29 0.01  0.25`\
`#>  Saqr  Saqr      5   121 210  7.90 21.88     25   90  5.60 0.44  0.40 12.97 2.08    3  2.77 0.01  0.27`\
`#>  Saqr  Saqr      6   151 240  6.42 23.85     17   90  7.29 0.58  0.53 10.19 2.04    3  3.71 0.01  0.16`\
`#>  Saqr  Saqr      7   181 270  4.91 27.64     11   90 10.00 0.30  0.44 10.05 2.00    2  5.62 0.01     0`\
`#>  Saqr  Saqr      8   211 300  5.38 28.44     17   90  7.29 0.58  0.53 13.76 2.00    2  5.28 0.01     0`\
`#>  Saqr  Saqr      9   241 330  5.46 28.05     17   90  7.29 0.58  0.53 11.76 2.17    3  5.14 0.01  0.45`\
`#>  Saqr  Saqr     10   271 360  8.64 24.00     37   90  4.54 0.56  0.51 17.43 2.07    3  2.78 0.01  0.25`\
`#>  Saqr  Saqr     11   301 390  9.16 22.37     39   90  4.26 0.12  0.17 23.85 2.19    3  2.44 0.01  0.48`\
`#>  Saqr  Saqr     12   331 420 10.05 24.82     57   90  3.54 0.09  0.13 26.90 2.11    3  2.47 0.01  0.34`\
`#>  Saqr  Saqr     13   361 450  9.80 25.44     55   90  3.67 0.35  0.32 30.98 2.26    5  2.60 0.01  0.57`\
`#>  Saqr  Saqr     14   391 480  9.80 23.93     49   90  3.88 0.38  0.35 29.97 2.27    5  2.44 0.01  0.58`\
`#>  Saqr  Saqr     15   421 510 10.30 28.78     75   90  3.20 0.19  0.18 30.46 2.29    5  2.79 0.01  0.62`\
`#>  Saqr  Saqr     16   451 540  8.40 26.18     45   90  3.96 0.11  0.15 25.74 2.19    3  3.12 0.01  0.48`\
`#>  Saqr  Saqr     17   481 570  8.86 27.58     51   90  3.88 0.53  0.48 27.30 2.09    3  3.11 0.01  0.29`\
`#>  Saqr  Saqr     18   511 600  6.72 25.74     23   90  6.09 0.74  0.67 18.01 2.00    2  3.83 0.01     0`\
`#>  Saqr  Saqr     19   541 630  7.38 24.41     27   90  5.41 0.57  0.52 22.91 2.11    3  3.31 0.01  0.34`\
`#>  Saqr  Saqr     20   571 660  7.04 27.72     33   90  4.79 0.50  0.46 25.61 2.12    3  3.94 0.01  0.36`\
`#>  Saqr  Saqr     21   601 690  7.31 26.69     33   90  4.79 0.50  0.46 27.87 2.12    3  3.65 0.01  0.36`\
`#>  Saqr  Saqr     22   631 720  6.52 22.35     13   90  9.08 0.86  0.78 22.92 2.09    3  3.43 0.01  0.29`\
`#>  Saqr  Saqr     23   661 750  5.16 23.44      5   90 19.60 0.50  0.72 17.22 2.25    3  4.54 0.01  0.56`\
`#>  Saqr  Saqr     24   691 780  4.40 27.53      5   90 19.60 0.50  0.72 14.61 2.36    3  6.26 0.01  0.66`\
`#>  Saqr  Saqr     25   721 810  4.69 26.84      7   90 14.57 0.41  0.59 16.05 2.03    3  5.72 0.01  0.15`\
`#>  Saqr  Saqr     26   751 840  4.54 28.26      7   90 14.86 0.96  0.87 15.76 2.00    2  6.22 0.01     0`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"RR"``)`

![](rqa-univariate_files/figure-html/plot-windows-rr-1.png)

The radius is the same in every window, so `RR` shows how closely the
counts of a window lie together. It is highest, 10.30, in window 15,
which covers days 421 to 510, and lowest, 4.40, in window 24, days 691
to 780.

For the measures of line lengths `interval = TRUE` adds the bootstrap
interval of each window, obtained by resampling its lines (Schinkel et
al., 2009). The dashed line is the value of the whole series.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"LAM"``, interval ``=`` ``TRUE``, seed ``=`` ``1``)`

![](rqa-univariate_files/figure-html/plot-windows-lam-1.png)

`LAM` is lowest in window 7, at 10.05, and highest in window 13, at
30.98. Neither interval includes the value of the other, so the counts
stayed near one level on consecutive days more often in the later of the
two periods. Changes of a measure across windows are used to detect
transitions in the dynamics of a series (Marwan et al., 2007).

## Step 10. Order patterns

The series can also be read by the order of its values instead of their
level.
[`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)
replaces every run of three days by its order pattern, the ranks of the
counts in time order (Bandt & Pompe, 2002): `"123"` is a rise over three
days and `"321"` a fall. Two days recur when they start the same pattern
(Groth, 2005), so no radius is needed, and the result goes to
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) as a
categorical sequence.

\
`patterns`` ``<-`` `[`order_patterns`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``)`\
`patterns`\
`#>  unit actor position pattern`\
`#>  Saqr  Saqr        1     132`\
`#>  Saqr  Saqr        2     213`\
`#>  Saqr  Saqr        3     123`\
`#>  Saqr  Saqr        4     231`\
`#>  Saqr  Saqr        5     321`\
`#>  Saqr  Saqr        6     312`\
`#>  Saqr  Saqr        7     132`\
`#>  Saqr  Saqr        8     213`\
`#>  Saqr  Saqr        9     231`\
`#>  Saqr  Saqr       10     321`\
`#> # ... 849 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``patterns``)`

![](rqa-univariate_files/figure-html/plot-patterns-1.png)

The six patterns are close to equally frequent, from 15.02% to 18.39% of
the runs. A series in random order would give each of them 16.67%, and
the entropy of the six shares, 1.79, is the same to two decimals as its
largest possible value, 1.79.

\
`pattern_fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``patterns``, actor ``=`` ``"unit"``, action ``=`` ``"pattern"``)`\
`pattern_fit`\
`#>  unit actor   n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR`\
`#>  Saqr  Saqr 859 16.77 59.74  28265  859 2.61 1.04  0.45 17.08 2.40    5  3.56   0  0.81`

\
`by_pattern`` ``<-`` `[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``pattern_fit``)`\
`by_pattern`\
`#>  unit actor state occurrences points share   DET   LAM   TT`\
`#>  Saqr  Saqr   132         151  22801 18.43 59.06     0   NA`\
`#>  Saqr  Saqr   213         151  22801 18.43 59.93     0   NA`\
`#>  Saqr  Saqr   123         140  19600 15.84 59.53 45.71 2.29`\
`#>  Saqr  Saqr   231         130  16900 13.66 60.01     0   NA`\
`#>  Saqr  Saqr   321         158  24964 20.18 59.83 48.73 2.48`\
`#>  Saqr  Saqr   312         129  16641 13.45 60.27     0   NA`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_pattern``, measure ``=`` ``"LAM"``)`

![](rqa-univariate_files/figure-html/plot-pattern-states-1.png)

Consecutive patterns share two of their three days, so a pattern limits
what can follow it. Only `"123"` and `"321"` have vertical lines: a rise
or a fall can follow itself, in a run of four rising or falling counts,
and the other four patterns cannot. The same overlap raises `DET` of the
patterns, at 59.74, far above that of the counts, so the two values are
not comparable.

[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
gives the number of days that pass until a pattern returns.

\
`returns`` ``<-`` `[`recurrence_times`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)`(``pattern_fit``)`\
`returns`\
`#>  unit actor state occurrences returns mean median   sd min max`\
`#>  Saqr  Saqr   132         151     150 5.72   5.00 3.65   2  20`\
`#>  Saqr  Saqr   213         151     150 5.70   4.50 4.00   2  23`\
`#>  Saqr  Saqr   123         140     139 6.15   4.00 5.68   1  26`\
`#>  Saqr  Saqr   231         130     129 6.58   5.00 4.23   2  25`\
`#>  Saqr  Saqr   321         158     157 5.42   4.00 4.84   1  24`\
`#>  Saqr  Saqr   312         129     128 6.56   5.00 5.95   2  47`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``returns``)`

![](rqa-univariate_files/figure-html/plot-pattern-times-1.png)

The median return time is 4.00 to 5.00 days for every pattern. With six
patterns of equal frequency the mean return time is six days (Kac,
1947), and the observed means lie between 5.42 and 6.58.

## Step 11. Surrogate tests

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
compares each measure with its values in surrogate series (Theiler et
al., 1992). With `method = "shuffle"` the order of the days is permuted
`iter` times: the counts and the recurrence rate stay the same, and any
dependence on order is removed. The column `observed` is the value of
the fit, and `surrogate_mean` and `surrogate_sd` describe the shuffled
series.

\
`shuffled`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`shuffle_tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``shuffled``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`shuffle_tests`\
`#>  unit actor measure observed surrogate_mean surrogate_sd    z surrogates     p p_adjusted`\
`#>  Saqr  Saqr     DET    13.01          11.64         0.32 4.28        199 0.005      0.005`\
`#>  Saqr  Saqr     LAM    18.42          12.51         1.43 4.15        199 0.005      0.005`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shuffled``, measure ``=`` ``"LAM"``)`

![](rqa-univariate_files/figure-html/plot-surrogate-1.png)

The observed `LAM` of 18.42 exceeds the mean of the shuffles, 12.51, by
4.15 standard deviations, with a `p` of 0.005, and `DET` by 4.28. With
199 surrogates the smallest possible `p` is 0.005. The order of the days
carries information, and the difference is 5.91 percentage points of
`LAM` and 1.37 of `DET`.

The autocorrelation found in Step 1 is itself a dependence on order.
With `method = "iaaft"` the surrogates keep the counts and, closely, the
autocorrelation of the series, and are random otherwise (Schreiber &
Schmitz, 1996). A measure that differs from them shows more than a
linear, stationary process with that autocorrelation would produce.

\
`linear`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"iaaft"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`linear_tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``linear``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`linear_tests`\
`#>  unit actor measure observed surrogate_mean surrogate_sd    z surrogates     p p_adjusted`\
`#>  Saqr  Saqr     DET    13.01          11.90         0.36 3.12        199 0.010      0.010`\
`#>  Saqr  Saqr     LAM    18.42          13.40         1.55 3.25        199 0.005      0.005`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``linear``, type ``=`` ``"measures"``)`

![](rqa-univariate_files/figure-html/plot-iaaft-measures-1.png)

With `type = "measures"` the plot shows every measure at once, as the
observed value in standard deviations of its surrogates, and a filled
point has a `p` below .05. `LAM` exceeds the mean of these surrogates by
3.25 standard deviations and `DET` by 3.12, less than against the
shuffles: part of the difference to the shuffled series was the
autocorrelation. The rest does not by itself indicate nonlinear
dynamics. The spread of the counts changed over the 861 days, and a
change of spread also departs from the stationary process that this test
takes as its null hypothesis (Schreiber & Schmitz, 2000).

[`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md)
returns the values of the surrogate series one by one.

\
`draws`` ``<-`` `[`surrogate_draws`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md)`(``linear``, measure ``=`` ``"LAM"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``draws``, n ``=`` ``5``)`\
`#>  unit measure draw value observed`\
`#>  Saqr     LAM    1 12.35    18.42`\
`#>  Saqr     LAM    2 14.33    18.42`\
`#>  Saqr     LAM    3 13.85    18.42`\
`#>  Saqr     LAM    4 13.92    18.42`\
`#>  Saqr     LAM    5 15.42    18.42`\
`#> # ... 194 more rows: print(x, n = Inf) shows them all.`

0 of the 199 surrogates have a `LAM` at or above the observed one.

## Step 12. Uncertainty and sensitivity

[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
gives a confidence interval for the line measures of one plot by
resampling its lines with replacement (Schinkel et al., 2009). The main
diagonal is one very long line and would dominate the resamples, so the
fit without it is used. The columns `lower` and `upper` are the bounds
of the 95% percentile interval.

\
`bounds`` ``<-`` `[`bootstrapped`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)`(``off_diagonal``, seed ``=`` ``1``)`\
`bounds`\
`#>  unit actor measure observed lower upper resamples`\
`#>  Saqr  Saqr     DET    11.17 10.69 11.62      1000`\
`#>  Saqr  Saqr       L     2.07  2.06  2.08      1000`\
`#>  Saqr  Saqr     LAM    18.45 17.85 19.02      1000`\
`#>  Saqr  Saqr      TT     2.15  2.13  2.16      1000`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``bounds``, measure ``=`` ``"DET"``)`

![](rqa-univariate_files/figure-html/plot-bootstrap-1.png)

`DET` is 11.17, with an interval from 10.69 to 11.62. The resampling
treats lines as independent, which holds only approximately, so the
interval is a lower bound on the uncertainty.

[`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
repeats the fit over every combination of the settings named, here three
target rates and four embedding dimensions. The result has one row per
combination.

\
`alternatives`` ``<-`` `[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, target_rr ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``5``, ``10``)``, embed ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``3``, ``4``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``alternatives``, n ``=`` ``12``)`\
`#>  setting target_rr embed unit actor    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR`\
`#>        1      2.00     1 Saqr  Saqr  2.00  9.87    297  861 4.93 0.19  0.17  7.63 2.02    4  4.93   0  0.09`\
`#>        2      5.00     1 Saqr  Saqr  5.01 13.01   1923  861 2.51 0.25  0.18 18.42 2.14    5  2.60   0  0.43`\
`#>        3     10.00     1 Saqr  Saqr 10.01 22.28   7287  861 2.27 0.45  0.25 32.10 2.29    7  2.23   0  0.68`\
`#>        4      2.00     2 Saqr  Saqr  2.00 32.94   1819  860 2.68 0.56  0.31 16.73 2.32    7 16.47   0  0.71`\
`#>        5      5.00     2 Saqr  Saqr  5.00 45.97   6697  860 2.54 0.85  0.39 32.77 2.59   15  9.19   0  1.00`\
`#>        6     10.00     2 Saqr  Saqr 10.00 58.88  16023  860 2.72 1.12  0.42 49.15 2.96   24  5.89   0  1.31`\
`#>        7      2.00     3 Saqr  Saqr  2.00 55.50   2903  859 2.82 0.98  0.44 28.26 2.64   15 27.75   0  1.04`\
`#>        8      5.00     3 Saqr  Saqr  5.00 66.53   8421  859 2.91 1.24  0.47 45.60 3.01   24 13.31   0  1.32`\
`#>        9     10.00     3 Saqr  Saqr 10.00 75.65  17153  859 3.25 1.51  0.47 60.73 3.47   34  7.57   0  1.59`\
`#>       10      2.00     4 Saqr  Saqr  2.00 67.10   3177  858 3.11 1.26  0.49 36.81 2.92   16 33.55   0  1.25`\
`#>       11      5.00     4 Saqr  Saqr  5.00 75.81   8329  858 3.35 1.53  0.50 54.17 3.44   33 15.16   0  1.56`\
`#>       12     10.00     4 Saqr  Saqr 10.00 82.15  15791  858 3.83 1.79  0.53 66.82 4.03   55  8.21   0  1.82`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``alternatives``, measure ``=`` ``"DET"``)`

![](rqa-univariate_files/figure-html/plot-sensitivity-1.png)

The embedding dimension changes `DET` more than the target rate does. At
5% it rises from 13.01 without embedding to 45.97 in two dimensions and
75.81 in four. Embedded vectors of neighbouring days share values, so
they form diagonal lines even in a random series, and a high `DET` after
embedding is not evidence of determinism (Marwan, 2011).

## Step 13. Comparison of groups

With `group =` a variable that divides the series gives one fit per
group. Here each calendar year is one series, with its own mean,
standard deviation and radius. The main diagonal is a larger share of a
short plot than of a long one, so the years are compared without it
(`theiler = 1`).

\
`dated`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(``step_data``, year ``=`` `[`substr`](https://rdrr.io/r/base/substr.html)`(``date``, ``1``, ``4``)``)`\
`by_year`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``dated``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, group ``=`` ``"year"``,`\
`               normalize ``=`` ``"zscore"``, target_rr ``=`` ``5``, theiler ``=`` ``1``)`\
`by_year`\
`#>         unit actor group   n radius   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Saqr / 2020  Saqr  2020  44   0.08 5.06 22.45     10    3 2.20 0.50  0.72 22.45 2.75    4  4.43 0.33  1.04`\
`#>  Saqr / 2021  Saqr  2021 365   0.07 5.01 10.90    356    3 2.04 0.18  0.26 13.16 2.09    3  2.17 0.33  0.30`\
`#>  Saqr / 2022  Saqr  2022 365   0.06 5.01  9.52    310    3 2.05 0.20  0.29 20.32 2.10    5  1.90 0.33  0.33`\
`#>  Saqr / 2023  Saqr  2023  87   0.09 5.02  8.42     14    3 2.29 0.60  0.86 11.58 2.00    2  1.68 0.33     0`

\
`year_bounds`` ``<-`` `[`bootstrapped`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)`(``by_year``, seed ``=`` ``1``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``year_bounds``, ``measure`` ``==`` ``"LAM"``)`\
`#>         unit actor group measure observed lower upper resamples`\
`#>  Saqr / 2020  Saqr  2020     LAM    22.45  8.99 36.04      1000`\
`#>  Saqr / 2021  Saqr  2021     LAM    13.16 12.03 14.32      1000`\
`#>  Saqr / 2022  Saqr  2022     LAM    20.32 18.95 21.61      1000`\
`#>  Saqr / 2023  Saqr  2023     LAM    11.58  7.53 15.94      1000`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``year_bounds``, measure ``=`` ``"LAM"``)`

![](rqa-univariate_files/figure-html/plot-years-1.png)

`LAM` is 13.16 in 2021 and 20.32 in 2022, and the two intervals do not
overlap: in 2022 the counts stayed near one level on consecutive days
more often. The interval of 2020 runs from 8.99 to 36.04, because the
data cover only 44 days of that year, and it includes the values of the
other three years.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``                              ``# the measures as a data frame`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``shuffled``)``                         ``# the surrogate test of every measure`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``windows``)``                          ``# every window`\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``, type ``=`` ``"vertical"``)``      ``# the lines behind LAM`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``)``                                 ``# the recurrence plot without the series`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"DET"``)``            ``# another measure across the windows`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``linear``, measure ``=`` ``"LAM"``)``             ``# the surrogate values of laminarity`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, measure ``=`` ``"betweenness"``)``    ``# another node measure over time`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pattern_fit``, style ``=`` ``"states"``)``       ``# the recurrence plot of the patterns`\
\
`# Other settings`\
[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`      method ``=`` ``"acf"``, crossing ``=`` `[`exp`](https://rdrr.io/r/base/Log.html)`(``-``1``)``)``             ``# autocorrelation below 1/e`\
[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``,`\
`    normalize ``=`` ``"zscore"``, target_rr ``=`` ``5``,`\
`    embed ``=`` ``2``, delay ``=`` ``7``)``                             ``# a day and the same weekday after it`\
[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``fit``, window ``=`` ``28``, step ``=`` ``7``)``                  ``# windows of four weeks`\
[`order_patterns`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)`(``step_data``, actor ``=`` ``"ID"``, value ``=`` ``"Steps"``,`\
`               order ``=`` ``"Seq"``, embed ``=`` ``4``)``              ``# patterns of four days`

## Assumptions

- The series is standardized with one mean and one standard deviation,
  which suits a series with a stable level. The level and the spread of
  this series changed over time.
- The measures depend on the target rate, the minimum line length of two
  and the absence of embedding (`embed = 1`).
- Every day recurs with itself, and this main diagonal is part of the
  measures unless `theiler = 1` is set.
- The shuffle test responds to any dependence on order. The IAAFT test
  responds to nonlinear dependence and to a change of level or spread,
  and does not tell them apart.
- The bootstrap interval treats lines as independent.
- The analysis describes one person and does not generalize to others.

## References

Bandt, C., & Pompe, B. (2002). Permutation entropy: A natural complexity
measure for time series. *Physical Review Letters, 88*(17), 174102.

Braun, T., Unni, V. R., Sujith, R. I., Kurths, J., & Marwan, N. (2021).
Detection of dynamical regime transitions with lacunarity as a
multiscale recurrence quantification measure. *Nonlinear Dynamics,
104*(4), 3955-3973.

Cao, L. (1997). Practical method for determining the minimum embedding
dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.

Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
Recurrence networks: A novel paradigm for nonlinear time series
analysis. *New Journal of Physics, 12*(3), 033025.

Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
strange attractors from mutual information. *Physical Review A, 33*(2),
1134-1140.

Groth, A. (2005). Visualization of coupling in time series by order
recurrence plots. *Physical Review E, 72*(4), 046220.

Kac, M. (1947). On the notion of recurrence in discrete stochastic
processes. *Bulletin of the American Mathematical Society, 53*(10),
1002-1010.

Kantz, H., & Schreiber, T. (2004). *Nonlinear time series analysis* (2nd
ed.). Cambridge University Press.

Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
embedding dimension for phase-space reconstruction using a geometrical
construction. *Physical Review A, 45*(6), 3403-3411.

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.

Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
Complex network approach for recurrence analysis of time series.
*Physics Letters A, 373*(46), 4246-4254.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
statistics. *Physical Review E, 85*(2), 026217.

Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
bounds of recurrence-based complexity measures. *Physics Letters A,
373*(26), 2245-2250.

Schreiber, T., & Schmitz, A. (1996). Improved surrogate data for
nonlinearity tests. *Physical Review Letters, 77*(4), 635-638.

Schreiber, T., & Schmitz, A. (2000). Surrogate time series. *Physica D:
Nonlinear Phenomena, 142*(3-4), 346-382.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.

Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.

Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification
analysis of nonlinear dynamical systems. In M. A. Riley & G. C. Van
Orden (Eds.), *Tutorials in contemporary nonlinear methods for the
behavioral sciences* (pp. 26-94). National Science Foundation.
