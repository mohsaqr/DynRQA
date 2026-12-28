# The structure of a recurrence plot

A recurrence plot marks every pair of time points at which a series
takes similar values. Recurrence quantification analysis usually
summarizes the diagonal and vertical lines of the plot. Further measures
describe the plot as a whole: how recurrence fades with distance in
time, how long the series stays away from a value before it returns, how
unevenly the recurrent points fill the plot, and how the time points
connect when the plot is read as a network.

In this vignette, ten learners each contribute one series of repeated
Motivation scores. Each series is analysed separately, with the fit used
in the vignette on individual time series. Four sets of measures then
describe the structure of each person’s plot.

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

[`?regulation_diary`](https://pak.dynasite.org/DynRQA/reference/regulation_diary.md)
gives the source of the data.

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

## Fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) builds one
recurrence plot per person and returns its line measures. The
`normalize = "zscore"` argument standardizes each series with its own
mean and standard deviation. The `target_rr = 10` argument gives each
person the smallest radius at which the percentage of recurrent pairs,
`RR`, reaches 10. `DET` and `LAM` are the percentages of recurrent
points on diagonal and vertical lines.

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

`RR` exceeds the target for every person because the scale has few
distinct scores, so many pairs become recurrent at the same radius.
Tariq has the highest `DET`, 57.46, and the highest `LAM`, 57.62.

## Recurrence plot

The measures below describe the recurrence plot, shown here for the
person selected with `unit`. Both axes are the occasion number, and a
filled cell marks two occasions that recur.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``)`

![](vignette-plot-structure_files/figure-html/plot-tariq-1.png)

Tariq’s recurrences fill blocks from about occasion 30 onward, and his
first occasions recur with few others. His scores varied widely at first
and then stayed within a narrow band.

## Coloured views

Two further views colour every cell of the plot, so the picture does not
depend on the radius. The `style = "distance"` view shades each pair of
occasions by the distance between the two scores, darkest where they are
closest. The colours come in steps placed at shares of all pairs, and
the key gives, for each boundary, the share of pairs at or below it and
the distance in standard deviations of the person’s scores.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"distance"``)`

![](vignette-plot-structure_files/figure-html/plot-distance-1.png)

The darkest step ends at a distance of 0.05, Tariq’s radius, and holds
20.7% of the pairs, his recurrence rate. A dark square covers the
occasions from about 30 onward, crossed by a light stripe at occasion
54, while the first 16 occasions are light against nearly all others.
This square is the block that the lacunarity and network sections
measure.

The `style = "difference"` view shows the score on the horizontal axis
minus the score on the vertical axis: blue where it is higher, red where
it is lower and white where the two are nearly equal. The key gives the
difference at each boundary. This view is a display of this package with
no counterpart in the recurrence literature, and it serves as a picture
of the data.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"difference"``)`

![](vignette-plot-structure_files/figure-html/plot-difference-1.png)

The columns of the first 16 occasions are mostly blue against the later
occasions, so Tariq’s early scores were mostly higher than his later
ones. The square from occasion 30 onward is white or pale, which marks
small differences within the later period.

## Trend

The
[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
function measures how recurrence changes with the distance in time
between two occasions. Each diagonal of the plot holds the pairs of
occasions that lie the same number of occasions apart. The function fits
a straight line to the percentage of recurrent cells on each diagonal
against that distance, and `TREND` is the slope of the line multiplied
by 1000 (Webber & Zbilut, 1994). A negative value indicates that
recurrence fades with distance, as in a series whose level drifts. The
outermost diagonals hold few cells, so `border` leaves them out, by
default one tenth of the length of the series. The column `diagonals` is
the number of diagonals used.

\
`trend`` ``<-`` `[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``fit``)`\
`trend`\
`#>    unit  actor diagonals   TREND`\
`#>   Amara  Amara        70  -17.96`\
`#>   Aroha  Aroha        70 -292.57`\
`#>  Dmitri Dmitri        70  -65.33`\
`#>   Kenji  Kenji        69  -61.52`\
`#>    Kofi   Kofi        69  -42.99`\
`#>   Leila  Leila        69 -127.76`\
`#>  Nayeli Nayeli        70 -148.95`\
`#>   Priya  Priya        69   20.92`\
`#>    Sven   Sven        69   41.69`\
`#>   Tariq  Tariq        70 -422.39`

`TREND` is negative for eight persons and lowest for Tariq, at -422.39.
His early occasions seldom recur with the later ones, so pairs of
occasions far apart in time recur less often than pairs close together.
Priya and Sven have small positive values.

## Times between recurrences

The
[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
function summarizes the runs of non-recurrent cells in the columns of
the plot. The length of a run is the number of occasions the series
stays away from a score before it returns to it (Ngamga et al., 2012).
`NWLINE` is the number of runs, `W` their mean length, `maxW` the
longest and `WENTR` the entropy of their lengths, which is higher when
the lengths vary more. A run that touches the top or bottom edge of the
plot is cut off by the end of the series. The `border` argument decides
whether such runs are left out (`"drop"`, the default) or counted at
their visible length (`"keep"`).

\
`white`` ``<-`` `[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``)`\
`white`\
`#>    unit  actor NWLINE    W maxW WENTR`\
`#>   Amara  Amara    696 5.57   68  2.48`\
`#>   Aroha  Aroha    660 5.11   37  2.36`\
`#>  Dmitri Dmitri    737 5.81   55  2.51`\
`#>   Kenji  Kenji    641 5.83   46  2.55`\
`#>    Kofi   Kofi    647 5.87   35  2.51`\
`#>   Leila  Leila    758 4.77   25  2.32`\
`#>  Nayeli Nayeli    514 6.47   65  2.50`\
`#>   Priya  Priya    506 6.95   38  2.64`\
`#>    Sven   Sven    579 6.59   42  2.64`\
`#>   Tariq  Tariq    737 3.23   49  1.75`

Tariq has the shortest mean time away, 3.23 occasions, while the other
nine persons lie between 4.77 and 6.95. His `WENTR` of 1.75 is also the
lowest. His longest run, 49 occasions, lies within the range of the
others, 25 to 68.

## Lacunarity

The
[`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)
function measures how unevenly the recurrent points fill the plot (Braun
et al., 2021). The plot is cut into square boxes with `box` cells on
each side, and the recurrent points in each box are counted.
`lacunarity` is 1 when every box holds the same number of points and
rises as the counts differ more, as in a plot with dense blocks and wide
empty regions. `normalized` also takes the non-recurrent cells into
account and runs from 0 towards 1. `boxes` is the number of boxes that
fit the plot. By default, the box sizes are the powers of two up to one
fifth of the length of the series, here 2, 4 and 8. The size 8 alone
gives one row per person.

\
`gaps`` ``<-`` `[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``fit``, box ``=`` ``8``)`\
`gaps`\
`#>    unit  actor box boxes lacunarity normalized`\
`#>   Amara  Amara   8    81       1.13       0.12`\
`#>   Aroha  Aroha   8    81       1.23       0.19`\
`#>  Dmitri Dmitri   8    81       1.18       0.16`\
`#>   Kenji  Kenji   8    81       1.28       0.23`\
`#>    Kofi   Kofi   8    81       1.25       0.20`\
`#>   Leila  Leila   8    81       1.15       0.13`\
`#>  Nayeli Nayeli   8    81       1.55       0.36`\
`#>   Priya  Priya   8    81       1.47       0.33`\
`#>    Sven   Sven   8    81       1.29       0.23`\
`#>   Tariq  Tariq   8    81       1.83       0.50`

The 81 boxes cover the first 72 occasions, and the remaining rows and
columns are left out. At this size Tariq has the highest `lacunarity`,
1.83, and the highest `normalized` value, 0.50, in line with the blocks
and the empty early region of his plot. The other nine persons lie
between 1.13 and 1.55.

## Recurrence network

The
[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
function reads each plot as a network: occasions are nodes, and two
occasions are linked when they recur (Marwan et al., 2009; Donner et
al., 2010). An occasion is not linked to itself, so the main diagonal is
left out of the network. `density` is the share of possible links that
are present. `transitivity` is the share of connected triples of nodes
that form a triangle. `clustering` is the mean local clustering
coefficient of the nodes, with nodes that have fewer than two neighbours
counted as 0 (Watts & Strogatz, 1998). `path_length` is the mean
shortest path between connected pairs, `assortativity` is the
correlation between the degrees of linked nodes (Newman, 2002), and
`components` is the number of connected parts.

\
`network`` ``<-`` `[`recurrence_network`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)`(``fit``)`\
`network`\
`#>    unit  actor nodes links density transitivity clustering path_length assortativity components`\
`#>   Amara  Amara    79   418    0.14         0.81       0.75        3.46          0.73          7`\
`#>   Aroha  Aroha    79   437    0.14         0.84       0.76        6.09          0.91          6`\
`#>  Dmitri Dmitri    79   440    0.14         0.77       0.74        4.89          0.79          4`\
`#>   Kenji  Kenji    78   369    0.12         0.77       0.74        4.88          0.87          9`\
`#>    Kofi   Kofi    78   398    0.13         0.75       0.75        5.87          0.69          4`\
`#>   Leila  Leila    78   487    0.16         0.82       0.73        5.78          0.78          2`\
`#>  Nayeli Nayeli    79   326    0.11         0.74       0.73        2.93          0.84          4`\
`#>   Priya  Priya    78   330    0.11         0.80       0.79        4.25          0.82          8`\
`#>    Sven   Sven    78   337    0.11         0.74       0.72        4.14          0.84          7`\
`#>   Tariq  Tariq    79   607    0.20         0.78       0.63        2.96          0.77         15`

Tariq’s network has the most links, 607, and the highest `density`,
0.20. It also has the most `components`, 15, and the lowest
`clustering`, 0.63. `transitivity` lies between 0.74 and 0.84 for all
ten persons: two occasions that recur with the same third occasion
usually recur with each other.

## Node measures

The
[`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)
function returns the measures of every occasion, and `unit` selects the
persons. `degree` is the number of other occasions an occasion recurs
with. `local_clustering` is the share of its neighbours that are linked
with each other, and it is `NA` with fewer than two neighbours.
`betweenness` is the number of shortest paths between other nodes that
pass through the node. `closeness` is the number of nodes the node can
reach divided by the sum of its distances to them, and it is `NA` for a
node without a link. The print shows the first ten occasions.

\
`nodes`` ``<-`` `[`recurrence_nodes`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)`(``network``, unit ``=`` ``"Tariq"``)`\
`nodes`\
`#>   unit actor node degree local_clustering betweenness closeness`\
`#>  Tariq Tariq    1      0               NA           0        NA`\
`#>  Tariq Tariq    2      0               NA           0        NA`\
`#>  Tariq Tariq    3      0               NA           0        NA`\
`#>  Tariq Tariq    4      0               NA           0        NA`\
`#>  Tariq Tariq    5      2             1.00           0      1.00`\
`#>  Tariq Tariq    6      0               NA           0        NA`\
`#>  Tariq Tariq    7      0               NA           0        NA`\
`#>  Tariq Tariq    8      8             0.79       53.00      0.24`\
`#>  Tariq Tariq    9      0               NA           0        NA`\
`#>  Tariq Tariq   10      1               NA           0      1.00`\
`#> # ... 69 more rows: print(x, n = Inf) shows them all.`

Seven of Tariq’s first ten occasions have a `degree` of 0: their scores
recur at no other occasion. Each of them is a component of its own,
which accounts for part of the count in the network table. The
`closeness` of 1 at occasions 5 and 10 is computed within a component of
two or three nodes.

The plot draws one node measure of one person along time.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, unit ``=`` ``"Tariq"``, measure ``=`` ``"degree"``)`

![](vignette-plot-structure_files/figure-html/plot-nodes-1.png)

Tariq’s `degree` is at most 8 during the first 16 occasions. From
occasion 30 onward most occasions recur with between 15 and 28 others,
with drops at a few occasions such as 54 and 55. This change corresponds
to the change from the empty early region to the blocks in his
recurrence plot.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``                                        ``# the line measures, one row per person`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``network``)``                                    ``# the network measures, one row per person`\
[`recurrence_nodes`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)`(``network``)``                           ``# the node measures of every person`\
[`recurrence_nodes`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)`(``network``, unit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Tariq"``, ``"Kenji"``)``)``   ``# the node measures of two persons`\
[`print`](https://rdrr.io/r/base/print.html)`(``nodes``, n ``=`` ``Inf``)``                               ``# every row of a table`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Kenji"``)``                           ``# the recurrence plot of another person`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, unit ``=`` ``"Tariq"``, measure ``=`` ``"local_clustering"``)``   ``# local clustering along time`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, unit ``=`` ``"Tariq"``, measure ``=`` ``"betweenness"``)``        ``# betweenness along time`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, unit ``=`` ``"Tariq"``, measure ``=`` ``"closeness"``)``          ``# closeness along time`\
\
`# Other settings`\
[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``fit``, border ``=`` ``20``)``                  ``# more of the outer diagonals left out`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``, border ``=`` ``"keep"``)``                   ``# runs at the edge of the plot counted`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``, min_white ``=`` ``2``)``                     ``# runs of at least two cells`\
[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``fit``)``                          ``# the default box sizes, 2, 4 and 8`\
[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``fit``, box ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``10``)``)``          ``# other box sizes`

## Assumptions

- Each series is standardized with one mean and one standard deviation,
  which suits a series with a stable level. Tariq’s level changed during
  the series.
- Every measure describes the plot at one radius, set here by the target
  rate, and without embedding (`embed = 1`).
- `TREND` is the slope of a straight line through about 70 diagonals and
  changes with `border`.
- With `border = "drop"`, a time away that reaches the end of the series
  is not counted.
- `lacunarity` depends on the box size. Series of 78 or 79 occasions
  allow boxes of up to 8 occasions by default, and the order of the
  persons differs between sizes.
- Time is counted in occasions. The interval between occasions is
  unknown.
- The measures are descriptive. This vignette does not compare them with
  surrogate series.

## References

Braun, T., Unni, V. R., Sujith, R. I., Kurths, J., & Marwan, N. (2021).
Detection of dynamical regime transitions with lacunarity as a
multiscale recurrence quantification measure. *Nonlinear Dynamics,
104*(4), 3955-3973.

Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
Recurrence networks: A novel paradigm for nonlinear time series
analysis. *New Journal of Physics, 12*(3), 033025.

Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
Complex network approach for recurrence analysis of time series.
*Physics Letters A, 373*(46), 4246-4254.

Newman, M. E. J. (2002). Assortative mixing in networks. *Physical
Review Letters, 89*(20), 208701.

Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
statistics. *Physical Review E, 85*(2), 026217.

Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
“small-world” networks. *Nature, 393*(6684), 440-442.

Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.
