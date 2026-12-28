# Categorical recurrence quantification analysis of regulation sequences in teams

Recurrence quantification analysis captures how a sequence returns to
states it has visited before. In a categorical sequence, two positions
recur when they hold the same state. A recurrence plot marks every such
pair, and the measures summarize how many pairs recur and whether the
recurrences form lines, which indicate repeated runs of states or one
state held over consecutive positions.

This page analyses the sequences of coded regulation actions of 200
teams. It fits every team, follows one team through its plot, its states
and its session, tests the order of the actions against surrogate
sequences, and compares teams of high and of low achievers.

## Data

`group_regulation_long` has one row per coded action: 27,533 regulation
actions of 2,000 students working in 200 teams of ten.

- **Sequence:** `Group` identifies the team. All actions of the ten
  members of a team, in time order, form one sequence.
- **State:** `Action`, one of nine regulation actions: `adapt`,
  `cohesion`, `consensus`, `coregulate`, `discuss`, `emotion`,
  `monitor`, `plan` and `synthesis`.
- **Order:** `Time` is the time stamp of each action.
- **Group:** `Achiever` is the achievement level of the team, `"High"`
  for teams 1 to 100 and `"Low"` for teams 101 to 200.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
[`head`](https://rdrr.io/r/utils/head.html)`(``group_regulation_long``)`\
`#>   Actor Achiever Group Course                Time    Action`\
`#> 1     1     High     1      A 2025-01-01 10:27:07  cohesion`\
`#> 2     1     High     1      A 2025-01-01 10:35:20 consensus`\
`#> 3     1     High     1      A 2025-01-01 10:42:18   discuss`\
`#> 4     1     High     1      A 2025-01-01 10:50:00 synthesis`\
`#> 5     1     High     1      A 2025-01-01 10:52:25     adapt`\
`#> 6     1     High     1      A 2025-01-01 10:57:31 consensus`

A student has a median of 14 actions, which is too few for the measures
of one sequence. A team has between 76 and 212, with a median of 136, so
the team is taken as the unit.

## Step 1. Fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) reads the
long data through `actor`, `action` and `time` and returns the measures
of Marwan et al. (2007) for each sequence. With `actor = "Group"` the
sequence is the team. The `group` argument carries the achievement level
into the results. `n` is the number of actions. `RR` is the percentage
of pairs of positions that recur. `DET` (determinism) is the percentage
of recurrent points on diagonal lines of at least two points, which form
when a run of actions is repeated in the same order. `LAM` (laminarity)
is the same percentage for vertical lines, which form when one action is
repeated on consecutive positions.
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns.

\
`fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``group_regulation_long``, actor ``=`` ``"Group"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`           group ``=`` ``"Achiever"``)`\
`fit`\
`#>  unit actor group   n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>     1     1  High 108 18.35 35.61    295  108 2.58 0.60  0.37 38.22 2.15    3  1.94 0.01  0.42`\
`#>     2     2  High 129 16.35 31.86    335  129 2.59 0.57  0.41 26.50 2.18    3  1.95 0.01  0.48`\
`#>     3     3  High 122 19.85 33.92    397  122 2.52 0.59  0.42 41.50 2.33    4  1.71 0.01  0.73`\
`#>     4     4  High 183 17.57 32.23    785  183 2.42 0.52  0.29 36.89 2.25    4  1.83 0.01  0.60`\
`#>     5     5  High 167 17.46 32.55    653  167 2.43 0.50  0.31 37.30 2.17    3  1.86 0.01  0.46`\
`#>     6     6  High 137 16.70 30.72    385  137 2.50 0.46  0.33 30.05 2.23    3  1.84 0.01  0.54`\
`#>     7     7  High 112 20.01 35.22    349  112 2.53 0.59  0.36 42.35 2.24    3  1.76 0.01  0.55`\
`#>     8     8  High 116 16.41 33.42    279  116 2.65 0.62  0.45 26.13 2.08    3  2.04 0.01  0.27`\
`#>     9     9  High 131 18.80 36.78    483  131 2.46 0.53  0.38 33.31 2.22    4  1.96 0.01  0.52`\
`#>    10    10  High 169 18.82 35.00    759  169 2.48 0.64  0.40 34.83 2.32    5  1.86 0.01  0.61`\
`#> # ... 190 more rows: summary() returns them all.`

The fit has 200 sequences. No radius is needed: two positions recur when
they hold the same action. `RR` ranges from 14.25 to 23.04 and `DET`
from 26.92 to 43.98. Every position recurs with itself, and this main
diagonal is kept by default (`theiler = 0`), so `maxL` equals `n`.

With `type = "metrics"` the plot shows one measure for every team, by
group.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"metrics"``, measure ``=`` ``"DET"``)`

![](rqa-categorical_files/figure-html/plot-metrics-det-1.png)

The highest point is team 126, a team of low achievers with a `DET` of
43.98. This team is followed in the next steps.

## Step 2. Recurrence plot

The recurrence plot of one team, selected with `unit`, shows where the
recurrences fall. Both axes are the position in the sequence. With
`style = "states"` the sequence is drawn along both axes, and each
recurrent cell takes the colour of the action that recurs there. The key
names the actions; an action has the same colour in every team and in
every plot of the fit.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"126"``, style ``=`` ``"states"``)`

![](rqa-categorical_files/figure-html/plot-states-1.png)

The cells of `plan` fill most of the upper right of the plot: from about
position 60 onward `plan` recurs with itself across the rest of the
sequence. Before position 45 the cells of `consensus`, `plan` and
`discuss` alternate. The positions between about 45 and 60 recur with
few others.

With `style = "structure"` each recurrent point takes the colour of the
structure it belongs to: a diagonal line, a vertical line, both, or
neither. These are the points that `DET` and `LAM` count, and the key
gives the share of each.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"126"``, style ``=`` ``"structure"``)`

![](rqa-categorical_files/figure-html/plot-structure-1.png)

`DET` is 43.98 and `LAM` 29.80: more of the recurrent points of this
team lie on diagonal lines than on vertical lines. The key gives the
shares: a third of the points lie on diagonal lines only, a fifth on
vertical lines only and a tenth on both.

## Step 3. Recurrence by state

[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
splits the recurrence of each sequence by state. `occurrences` is the
number of positions with the state, `points` the number of recurrent
points it contributes, and `share` its percentage of the recurrent
points of the sequence. `DET` and `LAM` are the percentages of the
state’s points on diagonal and on vertical lines, and `TT` is the mean
length of its vertical lines.

\
`states`` ``<-`` `[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``fit``)`\
`by_state`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``states``, ``unit`` ``==`` ``"126"``)`\
`by_state`\
`#>  unit actor group      state occurrences points share    DET   LAM   TT`\
`#>   126   126   Low  consensus          31    961 26.52  55.05 25.81 2.00`\
`#>   126   126   Low       plan          44   1936 53.42  39.57 31.82 2.00`\
`#>   126   126   Low    discuss          22    484 13.36  39.67 40.91 2.25`\
`#>   126   126   Low    monitor           9     81  2.24  60.49 22.22 2.00`\
`#>   126   126   Low    emotion           8     64  1.77  25.00     0   NA`\
`#>   126   126   Low  synthesis           6     36  0.99  38.89     0   NA`\
`#>   126   126   Low      adapt           3      9  0.25  33.33     0   NA`\
`#>   126   126   Low coregulate           7     49  1.35  42.86     0   NA`\
`#>   126   126   Low   cohesion           2      4  0.11 100.00     0   NA`

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws one
column of the table for one team, by default `share`.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``states``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-by-state-1.png)

`plan` occurs 44 times among the 132 actions and contributes 53.42% of
the recurrent points. It is the colour of the block in the plot: `plan`
holds 29 of the 72 positions after position 60, 13 of the first 44 and 2
of the 16 between. `consensus` follows with 26.52%. The share grows with
the square of the number of occurrences, so the two most frequent
actions hold four fifths of the points.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``states``, unit ``=`` ``"126"``, measure ``=`` ``"DET"``)`

![](rqa-categorical_files/figure-html/plot-by-state-det-1.png)

The order changes for `DET`. `cohesion` occurs twice, each time within a
run of actions that is repeated, so all its points lie on diagonal
lines. Among the frequent actions `consensus` has the highest `DET`,
55.05: more than half of its recurrent points lie on a diagonal line, a
run of actions that is repeated in the same order. For `plan` the
percentage is 39.57.

## Step 4. Recurrence times

[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
reports the number of positions between successive occurrences of each
state. `returns` is the number of these times, one fewer than
`occurrences`, and `mean`, `median`, `sd`, `min` and `max` describe
them.

\
`times`` ``<-`` `[`recurrence_times`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)`(``fit``)`\
`returns`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``times``, ``unit`` ``==`` ``"126"``)`\
`returns`\
`#>  unit actor group      state occurrences returns  mean median    sd min max`\
`#>   126   126   Low  consensus          31      30  4.30   3.00  3.54   1  17`\
`#>   126   126   Low       plan          44      43  2.95   2.00  2.08   1  13`\
`#>   126   126   Low    discuss          22      21  5.62   4.00  6.80   1  32`\
`#>   126   126   Low    monitor           9       8 14.25  12.50 11.16   1  31`\
`#>   126   126   Low    emotion           8       7 16.00  15.00  9.42   5  33`\
`#>   126   126   Low  synthesis           6       5 18.20  13.00 20.32   2  53`\
`#>   126   126   Low      adapt           3       2 31.50  31.50 30.41  10  53`\
`#>   126   126   Low coregulate           7       6 16.17  18.00  5.98   5  21`\
`#>   126   126   Low   cohesion           2       1  5.00   5.00    NA   5   5`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``times``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-times-1.png)

Each bar runs from the shortest to the longest recurrence time of an
action, and the circle marks the median. The number of returns is given
at the right.

The team returns to `plan` after a median of 2 actions and to
`consensus` after 3. The longest absence is 53 actions, for `synthesis`
and `adapt`.

## Step 5. Line lengths and block entropy

[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
tabulates the lines behind `DET` and `LAM`. The column `count` is the
number of lines of each `length`, and `counted` marks the lengths that
reach the minimum of two points.

\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``, unit ``=`` ``"126"``)`\
`#>  unit     type length count counted`\
`#>   126 diagonal      1  2030   FALSE`\
`#>   126 diagonal      2   466    TRUE`\
`#>   126 diagonal      3   128    TRUE`\
`#>   126 diagonal      4    26    TRUE`\
`#>   126 diagonal      5     6    TRUE`\
`#>   126 diagonal      6     2    TRUE`\
`#>   126 diagonal    132     1    TRUE`\
`#>   126 vertical      1  2544   FALSE`\
`#>   126 vertical      2   507    TRUE`\
`#>   126 vertical      3    22    TRUE`

Apart from the main diagonal of 132 points, the longest diagonal line
has six points: a run of six actions that occurs twice in the same
order. No vertical line is longer than three points, so no action is
repeated on more than three consecutive positions.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"126"``, type ``=`` ``"lines"``)`

![](rqa-categorical_files/figure-html/plot-lines-1.png)

When an action is repeated on consecutive positions, the recurrent
points of a categorical plot form rectangular blocks.
[`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)
computes `catH`, the entropy of the areas of these blocks (Leonardi,
2018), as defined in the crqa package (Coco et al., 2021). `blocks` is
the number of blocks with more than one point. `catH` is 0 when all
blocks have the same area and grows with the variety of areas.

\
`blocks`` ``<-`` `[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``fit``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``blocks``, ``unit`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"20"``, ``"126"``)``)`\
`#>  unit actor group blocks catH`\
`#>    20    20  High    337 1.10`\
`#>   126   126   Low    804 0.50`

Team 126 has 804 blocks and a `catH` of 0.50. Team 20, the team with the
highest `LAM` (53.77), has 337 blocks and a `catH` of 1.10. Over the 200
teams `catH` ranges from 0.27 to 1.64.

## Step 6. Heterogeneous recurrence

[`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
describes how a sequence returns to each state (Yang & Chen, 2014). Each
position receives an address that encodes the states before it, the most
recent ones counting most. For each state, the function summarizes the
distances between the addresses of all pairs of its occurrences. Small
distances indicate that the state was reached through similar histories.
`HRR` is the percentage of the recurrence plot filled by the state, and
the columns from `mean` to `iqr` describe the distances;
[`?heterogeneous`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
defines each of them.

\
`addresses`` ``<-`` `[`heterogeneous`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)`(``fit``)`\
`histories`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``addresses``, ``unit`` ``==`` ``"126"``)`\
`histories`\
`#>  unit actor group      state occurrences   HRR mean variance skewness kurtosis entropy gini divergence median  iqr`\
`#>   126   126   Low    monitor           9  0.46 0.84     0.34     0.28     1.51    3.57 0.91       0.17   0.62 1.01`\
`#>   126   126   Low       plan          44 11.11 1.04     0.42     0.22     1.88    4.17 0.94       0.01   0.95 1.11`\
`#>   126   126   Low    emotion           8  0.37 1.39     0.39    -0.18     1.65    3.79 0.92       0.20   1.53 1.08`\
`#>   126   126   Low    discuss          22  2.78 1.18     0.44    -0.18     1.71    4.14 0.94       0.04   1.28 1.27`\
`#>   126   126   Low  consensus          31  5.52 1.08     0.34     0.03     2.08    4.14 0.94       0.02   1.04 0.96`\
`#>   126   126   Low coregulate           7  0.28 0.89     0.36    -0.02     1.38    3.65 0.91       0.20   0.76 1.26`\
`#>   126   126   Low   cohesion           2  0.02 0.43        0       NA       NA      NA   NA       0.81   0.43    0`\
`#>   126   126   Low  synthesis           6  0.21 1.47     0.50    -0.36     1.47    3.24 0.87       0.31   1.73 1.37`\
`#>   126   126   Low      adapt           3  0.05 1.19     0.06     0.61     1.50    1.58 0.67       0.66   1.07 0.28`

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
address of every position of one team. The nine actions stand on a
circle, and each position is drawn toward its own action from the
address of the position before it. Positions of one action that lie
close together were reached through the same recent actions.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``addresses``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-addresses-1.png)

`plan` fills 11.11% of the plot and `consensus` 5.52%. The mean distance
between the histories is 1.04 for `plan` and 1.08 for `consensus`. The
addresses depend on the order in which the states are coded, by default
their order of first appearance, and the nine actions have no natural
order, so the distances hold for this coding.

## Step 7. Recurrence trend, white lines and lacunarity

[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
describes how recurrence changes with the distance between two
positions. The recurrence rate is computed on each diagonal of the plot,
and `TREND` is the slope of a line fitted to these rates, per 1000
diagonals (Webber & Zbilut, 1994). The outer diagonals are short and are
left out of the fit, by default a tenth of them.

\
`trends`` ``<-`` `[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``fit``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``trends``, ``unit`` ``==`` ``"126"``)`\
`#>  unit actor group diagonals TREND`\
`#>   126   126   Low       118 22.55`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-trend-1.png)

`TREND` of team 126 is 22.55: positions far apart recur slightly more
often than positions close together. Over the 200 teams `TREND` ranges
from -132.14 to 117.98, with a median of -4.14.

[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
summarizes the runs of non-recurrent cells in the columns of the plot.
The length of a run is the number of positions the sequence stays away
from an action before it returns to it (Ngamga et al., 2012). `W` is the
mean length, `maxW` the longest and `WENTR` the entropy of the lengths.

\
`white`` ``<-`` `[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``white``, ``unit`` ``==`` ``"126"``)`\
`#>  unit actor group NWLINE    W maxW WENTR`\
`#>   126   126   Low   2941 4.09   52  2.05`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``white``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-white-1.png)

For team 126, `W` is 4.09 positions and the longest white line has 52.
Of the 2,941 white lines, 2,712 are shorter than ten positions.

[`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)
measures how unevenly the recurrent points fill the plot (Braun et al.,
2021). The plot is cut into square boxes of `box` positions on each side
and the recurrent points in each box are counted. `lacunarity` is 1 when
every box holds the same number of points and rises as the counts differ
more.

\
`gaps`` ``<-`` `[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``fit``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``gaps``, ``unit`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"20"``, ``"126"``)``)`\
`#>  unit actor group box boxes lacunarity normalized`\
`#>    20    20  High   2  1600       2.17       0.60`\
`#>    20    20  High   4   400       1.43       0.33`\
`#>    20    20  High   8   100       1.08       0.08`\
`#>    20    20  High  16    25       1.04       0.04`\
`#>   126   126   Low   2  4356       1.76       0.48`\
`#>   126   126   Low   4  1089       1.25       0.22`\
`#>   126   126   Low   8   256       1.11       0.10`\
`#>   126   126   Low  16    64       1.06       0.06`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gaps``, unit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"126"``, ``"20"``)``)`

![](rqa-categorical_files/figure-html/plot-lacunarity-1.png)

For team 126 `lacunarity` falls from 1.76 with boxes of two positions to
1.06 with boxes of 16, and for team 20 from 2.17 to 1.04. At the scale
of 16 actions the points of both teams are spread almost evenly.

## Step 8. Windowed analysis

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
recomputes the measures in windows of `window` consecutive actions,
moved forward by `step`. The columns `start` and `end` give the
positions covered.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``fit``, window ``=`` ``40``, step ``=`` ``10``)`\
`session`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``windows``)``, ``unit`` ``==`` ``"126"``)`\
`session`\
`#>  unit actor group window start end    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   126   126   Low      1     1  40 21.75 50.57     59   40 2.98 0.82  0.59 29.02 2.20    3  2.33 0.03  0.49`\
`#>   126   126   Low      2    11  50 16.25 35.38     25   40 3.68 0.60  0.55 36.92 2.23    3  2.18 0.03  0.54`\
`#>   126   126   Low      3    21  60 18.62 34.90     29   40 3.59 0.78  0.57 48.66 2.20    3  1.87 0.03  0.50`\
`#>   126   126   Low      4    31  70 19.38 40.00     41   40 3.02 0.31  0.28 38.39 2.25    3  2.06 0.03  0.56`\
`#>   126   126   Low      5    41  80 19.12 44.44     43   40 3.16 0.76  0.55 32.03 2.00    2  2.32 0.03     0`\
`#>   126   126   Low      6    51  90 25.00 47.00     63   40 2.98 0.80  0.58 32.00 2.00    2  1.88 0.03     0`\
`#>   126   126   Low      7    61 100 28.62 46.72     69   40 3.10 0.87  0.63 16.59 2.00    2  1.63 0.03     0`\
`#>   126   126   Low      8    71 110 31.50 51.19     89   40 2.90 0.91  0.66 26.98 2.00    2  1.63 0.03     0`\
`#>   126   126   Low      9    81 120 26.62 41.78     59   40 3.02 0.86  0.62 25.35 2.00    2  1.57 0.03     0`\
`#>   126   126   Low     10    91 130 25.12 39.30     55   40 2.87 0.56  0.51 32.84 2.00    2  1.56 0.03     0`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"RR"``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-windows-1.png)

`RR` of team 126 lies between 16.25 and 21.75 in the first five windows
and between 25.00 and 31.50 in the last five. In a categorical sequence
`RR` is higher when fewer actions account for more of the positions, so
the later part of the session is concentrated on fewer actions, in line
with the block of `plan`.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"RR"``)`

![](rqa-categorical_files/figure-html/plot-windows-all-1.png)

With more than eight sequences the plot draws every team in grey and the
mean over the teams in black.

## Step 9. Surrogate test

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
compares each measure with its values in surrogate sequences (Theiler et
al., 1992). With `method = "markov"` each surrogate is a random sequence
with the same transition counts, first state and last state as the
observed sequence (Altschul & Erickson, 1985). Under first-order
dependence, in which an action depends only on the action before it, all
such sequences are equally likely, so a measure that differs from the
surrogates reflects structure beyond that dependence. The test is run
here on twenty teams, ten of each kind, among them team 126.

\
`twenty`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``group_regulation_long``, ``Group`` ``<=`` ``10`` ``|`` ``(``Group`` ``>`` ``120`` ``&`` ``Group`` ``<=`` ``130``)``)`\
`sample_fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``twenty``, actor ``=`` ``"Group"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`                  group ``=`` ``"Achiever"``)`\
`null`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``sample_fit``, method ``=`` ``"markov"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``null``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`tests`\
`#>  unit actor group measure observed surrogate_mean surrogate_sd     z surrogates     p p_adjusted`\
`#>     1     1  High     DET    35.61          35.68         0.42 -0.16        199 0.905     0.9250`\
`#>     1     1  High     LAM    38.22          36.32         1.99  0.96        199 0.370     1.0000`\
`#>     2     2  High     DET    31.86          32.06         0.33 -0.59        199 0.600     0.9000`\
`#>     2     2  High     LAM    26.50          26.93         1.09 -0.40        199 0.865     1.0000`\
`#>     3     3  High     DET    33.92          34.12         0.37 -0.53        199 0.625     0.9000`\
`#>     3     3  High     LAM    41.50          41.92         1.99 -0.21        199 0.840     1.0000`\
`#>     4     4  High     DET    32.23          32.13         0.27  0.40        199 0.730     0.9125`\
`#>     4     4  High     LAM    36.89          36.47         1.50  0.28        199 0.820     1.0000`\
`#>     5     5  High     DET    32.55          32.38         0.27  0.62        199 0.580     0.9000`\
`#>     5     5  High     LAM    37.30          36.13         1.41  0.83        199 0.445     1.0000`\
`#> # ... 30 more rows: print(x, n = Inf) shows them all.`

`p_adjusted` corrects `p` over the twenty teams with the
Benjamini-Hochberg method. The number of teams with an adjusted `p`
below 0.05 is 0 for `DET` and 0 for `LAM`. For team 126 the observed
`DET` of 43.98 compares with a surrogate mean of 44.39.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``null``, measure ``=`` ``"DET"``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-surrogate-null-1.png)

The plot shows the `DET` of the 199 surrogates of team 126 and the
observed value. With `type = "measures"` every measure of the team is
placed in standard deviations of its surrogates.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``null``, type ``=`` ``"measures"``, unit ``=`` ``"126"``)`

![](rqa-categorical_files/figure-html/plot-surrogate-measures-1.png)

With `method = "shuffle"` the surrogates keep only the frequencies of
the actions and remove all order.

\
`shuffled`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``sample_fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`shuffle_tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``shuffled``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`shuffle_tests`\
`#>  unit actor group measure observed surrogate_mean surrogate_sd     z surrogates     p p_adjusted`\
`#>     1     1  High     DET    35.61          34.87         2.19  0.34        199 0.730  0.9125000`\
`#>     1     1  High     LAM    38.22          39.48         6.77 -0.19        199 0.840  0.9882353`\
`#>     2     2  High     DET    31.86          31.97         1.74 -0.06        199 0.955  0.9750000`\
`#>     2     2  High     LAM    26.50          33.99         6.70 -1.12        199 0.250  0.6888889`\
`#>     3     3  High     DET    33.92          36.77         2.17 -1.31        199 0.165  0.9125000`\
`#>     3     3  High     LAM    41.50          41.49         6.16     0        199 1.000  1.0000000`\
`#>     4     4  High     DET    32.23          33.05         1.52 -0.54        199 0.600  0.9125000`\
`#>     4     4  High     LAM    36.89          37.55         5.41 -0.12        199 0.920  1.0000000`\
`#>     5     5  High     DET    32.55          33.05         1.50 -0.33        199 0.700  0.9125000`\
`#>     5     5  High     LAM    37.30          36.88         5.60  0.07        199 0.950  1.0000000`\
`#> # ... 30 more rows: print(x, n = Inf) shows them all.`

Again the number of teams with an adjusted `p` below 0.05 is 0 for `DET`
and 0 for `LAM`: in these twenty teams the determinism and the
laminarity do not differ from those of the same actions in random order.

## Step 10. Uncertainty

[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
gives a confidence interval for the line measures of one plot by
resampling its lines with replacement (Schinkel et al., 2009). The main
diagonal is one line as long as the sequence and would dominate the
resamples, so the fit is repeated with `theiler = 1`, which leaves it
out.

\
`off_diagonal`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``twenty``, actor ``=`` ``"Group"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`                    group ``=`` ``"Achiever"``, theiler ``=`` ``1``)`\
`bounds`` ``<-`` `[`bootstrapped`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)`(``off_diagonal``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``, seed ``=`` ``1``)`\
`bounds`\
`#>  unit actor group measure observed lower upper resamples`\
`#>     1     1  High     DET    32.19 29.54 35.17      1000`\
`#>     1     1  High     LAM    37.20 34.43 40.12      1000`\
`#>     2     2  High     DET    28.47 25.97 30.93      1000`\
`#>     2     2  High     LAM    25.58 23.15 27.88      1000`\
`#>     3     3  High     DET    31.07 28.62 33.59      1000`\
`#>     3     3  High     LAM    40.57 38.17 43.10      1000`\
`#>     4     4  High     DET    30.06 28.40 31.69      1000`\
`#>     4     4  High     LAM    36.23 34.52 37.99      1000`\
`#>     5     5  High     DET    30.16 28.18 32.01      1000`\
`#>     5     5  High     LAM    36.52 34.74 38.30      1000`\
`#> # ... 30 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``bounds``, measure ``=`` ``"DET"``)`

![](rqa-categorical_files/figure-html/plot-bootstrap-1.png)

Without the main diagonal `DET` of team 126 is 41.87, with an interval
from 39.61 to 44.13. The interval lies above those of the other teams
except team 128.

## Step 11. Sensitivity to settings

[`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
repeats the fit over other values of a setting, here the minimum length
of a diagonal line. The plot shows the mean of a measure in each group
against the setting.

\
`alternatives`` ``<-`` `[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``sample_fit``, min_diag ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``, ``4``)``)`\
`alternatives`\
`#>  setting min_diag unit actor group    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>        1        2    1     1  High 18.35 35.61    295  108 2.58 0.60  0.37 38.22 2.15    3  1.94 0.01  0.42`\
`#>        1        2    2     2  High 16.35 31.86    335  129 2.59 0.57  0.41 26.50 2.18    3  1.95 0.01  0.48`\
`#>        1        2    3     3  High 19.85 33.92    397  122 2.52 0.59  0.42 41.50 2.33    4  1.71 0.01  0.73`\
`#>        1        2    4     4  High 17.57 32.23    785  183 2.42 0.52  0.29 36.89 2.25    4  1.83 0.01  0.60`\
`#>        1        2    5     5  High 17.46 32.55    653  167 2.43 0.50  0.31 37.30 2.17    3  1.86 0.01  0.46`\
`#>        1        2    6     6  High 16.70 30.72    385  137 2.50 0.46  0.33 30.05 2.23    3  1.84 0.01  0.54`\
`#>        1        2    7     7  High 20.01 35.22    349  112 2.53 0.59  0.36 42.35 2.24    3  1.76 0.01  0.55`\
`#>        1        2    8     8  High 16.41 33.42    279  116 2.65 0.62  0.45 26.13 2.08    3  2.04 0.01  0.27`\
`#>        1        2    9     9  High 18.80 36.78    483  131 2.46 0.53  0.38 33.31 2.22    4  1.96 0.01  0.52`\
`#>        1        2   10    10  High 18.82 35.00    759  169 2.48 0.64  0.40 34.83 2.32    5  1.86 0.01  0.61`\
`#> # ... 50 more rows: summary() returns them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``alternatives``, measure ``=`` ``"DET"``)`

![](rqa-categorical_files/figure-html/plot-sensitivity-1.png)

For team 126 `DET` is 43.98 with lines of at least two points, 18.27
with three and 7.67 with four.

## Step 12. Group summaries

[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
summarizes the measures named in `measures` by group. The measures are
computed per team and then averaged. `mean` and `sd` describe the group,
and `lower` and `upper` are the bounds of a 95% bootstrap percentile
interval of the mean, from `iter` resamples of the teams.

\
`groups`` ``<-`` `[`group_measures`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)`(``fit``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"RR"``, ``"DET"``, ``"LAM"``)``, iter ``=`` ``1000``, seed ``=`` ``1``)`\
`groups`\
`#>  group measure   n n_blocks  mean   sd lower upper`\
`#>   High      RR 100      100 18.10 1.21 17.87 18.37`\
`#>   High     DET 100      100 34.48 2.49 34.01 34.97`\
`#>   High     LAM 100      100 37.12 6.29 35.90 38.32`\
`#>    Low      RR 100      100 17.27 1.66 16.96 17.60`\
`#>    Low     DET 100      100 33.32 2.91 32.75 33.90`\
`#>    Low     LAM 100      100 37.28 6.93 35.84 38.61`

The interval of the mean `RR` runs from 17.87 to 18.37 for the high
achievers and from 16.96 to 17.60 for the low achievers. The intervals
of `LAM` overlap.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``groups``, measure ``=`` ``"RR"``)`

![](rqa-categorical_files/figure-html/plot-groups-1.png)

The same measure for every team:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"metrics"``, measure ``=`` ``"RR"``)`

![](rqa-categorical_files/figure-html/plot-metrics-1.png)

## Step 13. Group comparison

[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
compares each measure between the groups. `mean_a` and `mean_b` are the
group means, and `difference` is the first minus the second, with a
bootstrap interval in `ci_lower` and `ci_upper`. `g` is Hedges’ g
(Hedges, 1981), the standardized difference, with its interval in
`g_lower` and `g_upper`. `p` comes from a permutation test that
reassigns the teams to the groups `permutations` times, and `p_adjusted`
applies the Benjamini-Hochberg correction over the rows.

\
`comparison`` ``<-`` `[`compared`](https://pak.dynasite.org/DynRQA/reference/compared.md)`(``fit``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"RR"``, ``"DET"``, ``"L"``, ``"ENTR"``, ``"LAM"``, ``"TT"``)``,`\
`                       iter ``=`` ``1000``, seed ``=`` ``1``)`\
`comparison`\
`#>  measure group_a group_b n_a n_b n_blocks_a n_blocks_b mean_a mean_b difference ci_lower ci_upper     g g_lower g_upper effect_size permutations           p  p_adjusted`\
`#>       RR    High     Low 100 100        100        100  18.10  17.27       0.83     0.46     1.26  0.57    0.30    0.91        3.84         1000 0.000999001 0.005994006`\
`#>      DET    High     Low 100 100        100        100  34.48  33.32       1.16     0.40     1.93  0.43    0.15    0.73        2.93         1000 0.002997003 0.008991009`\
`#>        L    High     Low 100 100        100        100   2.51   2.54      -0.02    -0.05        0 -0.32   -0.62   -0.03       -2.23         1000 0.027972028 0.041958042`\
`#>     ENTR    High     Low 100 100        100        100   0.56   0.56          0    -0.02     0.02  0.04   -0.24    0.32        0.26         1000 0.790209790 0.856143856`\
`#>      LAM    High     Low 100 100        100        100  37.12  37.28      -0.15    -1.97     1.64 -0.02   -0.31    0.24       -0.16         1000 0.856143856 0.856143856`\
`#>       TT    High     Low 100 100        100        100   2.25   2.31      -0.06    -0.11    -0.02 -0.37   -0.65   -0.12       -2.64         1000 0.005994006 0.011988012`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``comparison``)`

![](rqa-categorical_files/figure-html/plot-comparison-1.png)

The plot shows Hedges’ g of each measure with its interval; a filled
marker indicates an adjusted `p` below 0.05. Teams of high achievers
have a higher `RR` (g = 0.57) and a higher `DET` (g = 0.43), and shorter
lines: `L` (g = -0.32) and `TT` (g = -0.37). `ENTR` and `LAM` do not
differ. A higher `RR` in a categorical sequence indicates that the
actions of a team are spread over the nine categories less evenly.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``                              ``# the measures, one row per team`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``null``)``                             ``# the surrogate test of every measure`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``comparison``)``                       ``# the comparison as a data frame`\
[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``fit``)``                       ``# every team and state`\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``, unit ``=`` ``"126"``, type ``=`` ``"diagonal"``)``   ``# one kind of line`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"126"``, style ``=`` ``"sequence"``)``           ``# one colour, with the sequence on both axes`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"126"``, style ``=`` ``"states"``, point_size ``=`` ``2``)``   ``# larger marks for a long sequence`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``states``, unit ``=`` ``"126"``, measure ``=`` ``"LAM"``)``           ``# another column of the state table`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``bounds``, measure ``=`` ``"LAM"``)``                         ``# the intervals of another measure`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``groups``, measure ``=`` ``"DET"``)``                         ``# another measure by group`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"metrics"``, measure ``=`` ``"DET"``)``          ``# another measure across teams, by group`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shuffled``, type ``=`` ``"measures"``, unit ``=`` ``"126"``)``       ``# the team against shuffled surrogates`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"DET"``, unit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"126"``, ``"20"``)``)`` ``# two teams over their sessions`\
\
`# Other settings`\
[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``group_regulation_long``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``,`\
`    time ``=`` ``"Time"``, group ``=`` ``"Achiever"``)``                 ``# the student as the unit`\
[`heterogeneous`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)`(``fit``, order ``=`` ``2``)``                          ``# returns to pairs of consecutive states`\
[`compared`](https://pak.dynasite.org/DynRQA/reference/compared.md)`(``fit``, measures ``=`` ``"DET"``, interval ``=`` ``"bca"``, seed ``=`` ``1``)``   ``# bias-corrected and accelerated interval`\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``sample_fit``, min_vert ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``)``)``                 ``# another minimum length of a vertical line`

## Assumptions

- The sequence of a team merges the actions of its ten members in time
  order. Who acted is left out.
- Two actions recur only when they carry the same code, so every result
  depends on the nine categories.
- The main diagonal is kept (`theiler = 0`), so `maxL` equals the length
  of the sequence.
- The measures depend on the length of a sequence (Thaikkandi & Sharika,
  2023), and the teams have between 76 and 212 actions.
- `RR` of a categorical sequence follows from the frequencies of its
  states.
- The comparison treats the teams as independent and leaves the course
  out of the model.
- Heterogeneous recurrence depends on the order in which the states are
  coded.

## References

Altschul, S. F., & Erickson, B. W. (1985). Significance of nucleotide
sequence alignments: A method for random sequence permutation that
preserves dinucleotide and codon usage. *Molecular Biology and
Evolution, 2*(6), 526-538.

Braun, T., Unni, V. R., Sujith, R. I., Kurths, J., & Marwan, N. (2021).
Detection of dynamical regime transitions with lacunarity as a
multiscale recurrence quantification measure. *Nonlinear Dynamics,
104*(4), 3955-3973.

Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.

Hedges, L. V. (1981). Distribution theory for Glass’s estimator of
effect size and related estimators. *Journal of Educational Statistics,
6*(2), 107-128.

Leonardi, G. (2018). A method for the computation of entropy in the
recurrence quantification analysis of categorical time series. *Physica
A: Statistical Mechanics and its Applications, 512*, 824-836.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
statistics. *Physical Review E, 85*(2), 026217.

Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
bounds of recurrence-based complexity measures. *Physics Letters A,
373*(26), 2245-2250.

Thaikkandi, S., & Sharika, K. M. (2023). Analyzing time series of
unequal durations using multidimensional recurrence quantification
analysis (MdRQA): validation and implementation using Python. *arXiv*,
2307.11675.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.

Webber, C. L., Jr., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.

Yang, H., & Chen, Y. (2014). Heterogeneous recurrence monitoring and
control of nonlinear stochastic processes. *Chaos, 24*(1), 013138.
