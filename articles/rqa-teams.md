# Cross-recurrence quantification analysis of regulation sequences within teams

Recurrence quantification analysis of one sequence captures how a person
returns to the same action. Cross-recurrence analysis compares two
sequences: a point marks an action of one person and an action of the
other that are the same. The points on one diagonal lie at one lag, so
the plot also shows whether one person does what the other did, and how
much later.

This page analyses a team of ten students whose regulation actions were
coded during a collaborative task. It takes the members in pairs,
follows one pair through its recurrence plot, its actions and its lags,
combines the pairs into a network of the team, and tests the result
against shifted sequences. The last step compares the teams of two
achievement levels. The analysis of single students is in the
categorical page.

## Data

`group_regulation_long` is included in the package. It holds the actions
of 2,000 students who worked in 200 teams of ten, with one row per
action.

- **Actor:** `Actor`, the student. Each student gives one sequence.
- **Action:** `Action`, one of nine regulation actions.
- **Time:** `Time`, the time stamp that puts the actions in order.
- **Team:** `Group`. The analysis takes team 114.
- **Achievement:** `Achiever`, `High` or `Low`, the same for all members
  of a team.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
`team`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``group_regulation_long``, ``Group`` ``==`` ``114``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``team``)`\
`#>       Actor Achiever Group Course                Time    Action`\
`#> 15510  1131      Low   114      B 2025-01-01 10:23:09 consensus`\
`#> 15511  1131      Low   114      B 2025-01-01 10:23:40      plan`\
`#> 15512  1131      Low   114      B 2025-01-01 10:30:56      plan`\
`#> 15513  1131      Low   114      B 2025-01-01 10:32:40 consensus`\
`#> 15514  1131      Low   114      B 2025-01-01 10:34:38   discuss`\
`#> 15515  1131      Low   114      B 2025-01-01 10:41:52   discuss`

The ten members have between 12 and 24 actions each. In every other team
the shortest sequence is shorter, and the length of the sequences limits
what a pair can show.

## Step 1. Cross-recurrence of the pairs of a team

[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) compares
every action of one student with every action of another (Zbilut et al.,
1998; Coco et al., 2021). With `team =` it takes all pairs within a
team, 45 for ten members. `RR` is the percentage of pairs of actions
that are the same. `DET` (determinism) is the percentage of recurrent
points on diagonal lines of at least two points, which form when both
students go through the same actions in the same order. `LAM`
(laminarity) is the percentage on vertical lines, which form when one
action of `x` matches a run of the same action of `y`.
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns.

\
`pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``team``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``, team ``=`` ``"Group"``)`\
`pairs`\
`#>               unit team    x    y n_x n_y    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  114 | 1131 ~ 1132  114 1131 1132  21  12 22.22 48.21     13    3 2.08 0.27  0.39 17.86 2.00    2  2.17 0.33     0`\
`#>  114 | 1131 ~ 1133  114 1131 1133  21  13 17.95 38.78      9    3 2.11 0.35  0.50 57.14 2.00    2  2.16 0.33     0`\
`#>  114 | 1131 ~ 1134  114 1131 1134  21  24 19.25 39.18     17    3 2.24 0.55  0.79 46.39 2.50    3  2.04 0.33  0.69`\
`#>  114 | 1131 ~ 1135  114 1131 1135  21  24 15.28 32.47     11    4 2.27 0.60  0.55 40.26 2.58    3  2.13 0.25  0.68`\
`#>  114 | 1131 ~ 1136  114 1131 1136  21  23 15.53 42.67     13    4 2.46 0.86  0.78 45.33 2.00    2  2.75 0.25     0`\
`#>  114 | 1131 ~ 1137  114 1131 1137  21  23 18.43 35.96     16    2 2.00    0    NA 28.09 2.50    3  1.95 0.50  0.69`\
`#>  114 | 1131 ~ 1138  114 1131 1138  21  17 17.93 32.81      9    4 2.33 0.68  0.62 37.50 3.00    4  1.83 0.25  0.69`\
`#>  114 | 1131 ~ 1139  114 1131 1139  21  21 14.29 36.51     10    4 2.30 0.64  0.58 22.22 2.00    2  2.56 0.25     0`\
`#>  114 | 1131 ~ 1140  114 1131 1140  21  15 18.41 50.00     12    3 2.42 0.68  0.98 43.10 5.00    5  2.72 0.33     0`\
`#>  114 | 1132 ~ 1133  114 1132 1133  12  13 22.44 11.43      2    2 2.00    0    NA 62.86 2.00    2  0.51 0.50     0`\
`#> # ... 35 more rows: summary() returns them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, type ``=`` ``"metrics"``, measure ``=`` ``"RR"``)`

![](rqa-teams_files/figure-html/plot-metrics-1.png)

`RR` lies between 12.42 and 26.11 over the 45 pairs, with a median of
16.67. Two students who drew their actions independently would also
share actions, and more often the more unequal the frequencies of the
actions are, so `RR` alone does not indicate coordination.

The rest of the page follows students 1134 and 1135, who have 24 actions
each, the longest sequences of the team.

\
[`subset`](https://rdrr.io/r/base/subset.html)`(``measures``, ``unit`` ``==`` ``"114 | 1134 ~ 1135"``)`\
`#>               unit team    x    y n_x n_y    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  114 | 1134 ~ 1135  114 1134 1135  24  24 16.15 32.26     14    3 2.14 0.41  0.59 40.86 2.53    3  2.00 0.33  0.69`

Their `DET` is 32.26 and the longest run of actions they share, `maxL`,
has 3 actions.

## Step 2. Cross-recurrence plot

The horizontal axis is the sequence of `x`, student 1134, and the
vertical axis that of `y`, student 1135. With `style = "sequence"` the
actions are drawn along both axes, each in its own colour.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"114 | 1134 ~ 1135"``, style ``=`` ``"sequence"``)`

![](rqa-teams_files/figure-html/plot-sequence-1.png)

A filled cell marks two actions that are the same. The plot is not
symmetric and has no main diagonal of its own, because the two sequences
differ. With `style = "states"` each point takes the colour of the
action that recurs.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"114 | 1134 ~ 1135"``, style ``=`` ``"states"``)`

![](rqa-teams_files/figure-html/plot-states-1.png)

Below, over the first eight actions of student 1135, lie the blue points
of `plan` and the red points of `consensus`, and `plan` returns in the
band of actions 19 to 21. The green points of `discuss` lie in the upper
right: both students discussed mainly in the second half of their
sequence.

With `style = "structure"` the colour shows the line a point belongs to,
and the key gives the share of each. The share on diagonal lines plus
the share on both equals `DET`.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"114 | 1134 ~ 1135"``, style ``=`` ``"structure"``)`

![](rqa-teams_files/figure-html/plot-structure-1.png)

The points of `discuss` are almost all isolated, since student 1135
returned to it with another action in between each time. The lines lie
among `plan`, `consensus` and `emotion`.

## Step 3. Recurrence by state

[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
divides the recurrent points among the actions. `points` is the number
of points of an action and `share` its percentage of all points, and
`DET`, `LAM` and `TT` are computed over the points of that action alone.
For a pair, `occurrences` counts the action in the sequence of `x`.

\
`by_action`` ``<-`` `[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``pairs``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``by_action``, ``unit`` ``==`` ``"114 | 1134 ~ 1135"``)`\
`#>               unit team    x    y      state occurrences points share   DET   LAM   TT`\
`#>  114 | 1134 ~ 1135  114 1134 1135       plan           7     42 45.16 45.24 83.33 2.50`\
`#>  114 | 1134 ~ 1135  114 1134 1135  consensus           6     18 19.35 44.44     0   NA`\
`#>  114 | 1134 ~ 1135  114 1134 1135    monitor           3      3  3.23     0     0   NA`\
`#>  114 | 1134 ~ 1135  114 1134 1135    emotion           1      4  4.30 25.00 75.00 3.00`\
`#>  114 | 1134 ~ 1135  114 1134 1135   cohesion           1      2  2.15 50.00     0   NA`\
`#>  114 | 1134 ~ 1135  114 1134 1135    discuss           6     24 25.81  4.17     0   NA`\
`#>  114 | 1134 ~ 1135  114 1134 1135 coregulate           0      0     0    NA    NA   NA`\
`#>  114 | 1134 ~ 1135  114 1134 1135  synthesis           0      0     0    NA    NA   NA`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_action``, unit ``=`` ``"114 | 1134 ~ 1135"``)`

![](rqa-teams_files/figure-html/plot-states-share-1.png)

`plan` holds 45.16% of the points, `discuss` 25.81% and `consensus`
19.35%. The other actions contribute few, and `coregulate` and
`synthesis` none, because student 1134 never used them.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_action``, unit ``=`` ``"114 | 1134 ~ 1135"``, measure ``=`` ``"DET"``)`

![](rqa-teams_files/figure-html/plot-states-det-1.png)

Of the points of `plan`, 45.24% lie on diagonal lines, and of those of
`consensus` 44.44%: these two actions recur as parts of the same runs,
such as planning several times in a row. Of the points of `discuss` only
4.17% do, so the students shared discussion without sharing what came
before or after it. The value for `cohesion` rests on 2 points.

## Step 4. Line lengths

[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
counts the lines of each length behind `DET` and `LAM`, and `counted`
marks the lengths that reach the minimum of two points.

\
`shared_runs`` ``<-`` `[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``pairs``, unit ``=`` ``"114 | 1134 ~ 1135"``)`\
`shared_runs`\
`#>               unit     type length count counted`\
`#>  114 | 1134 ~ 1135 diagonal      1    63   FALSE`\
`#>  114 | 1134 ~ 1135 diagonal      2    12    TRUE`\
`#>  114 | 1134 ~ 1135 diagonal      3     2    TRUE`\
`#>  114 | 1134 ~ 1135 vertical      1    55   FALSE`\
`#>  114 | 1134 ~ 1135 vertical      2     7    TRUE`\
`#>  114 | 1134 ~ 1135 vertical      3     8    TRUE`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"114 | 1134 ~ 1135"``, type ``=`` ``"lines"``)`

![](rqa-teams_files/figure-html/plot-lengths-1.png)

The pair shares 12 runs of two actions and 2 of three. The vertical
lines of three points come from the two runs of three equal actions of
student 1135, one of `emotion` and one of `plan`.

## Step 5. Anisotropy

[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
compares the horizontal with the vertical lines of each plot (Cox et
al., 2016). Each column is a ratio from -1 to 1 for one property of the
lines: the recurrent points on them (`points_anisotropy`), laminarity,
the mean length (`TT`), the longest line (`maxV`) and the entropy of the
lengths (`VENTR`). A ratio is 0 when the two directions are equal,
negative when the vertical lines dominate (`y` repeats an action that
`x` used once) and positive when the horizontal lines do.

\
`line_balance`` ``<-`` `[`anisotropy`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)`(``pairs``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``line_balance``, ``unit`` ``==`` ``"114 | 1134 ~ 1135"``)`\
`#>               unit team    x    y points_anisotropy LAM_anisotropy TT_anisotropy maxV_anisotropy VENTR_anisotropy`\
`#>  114 | 1134 ~ 1135  114 1134 1135              0.07           0.07          0.01               0            -0.01`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``line_balance``)`

![](rqa-teams_files/figure-html/plot-anisotropy-1.png)

The pair is close to balance, with a `LAM_anisotropy` of 0.07. The plot
shows the 20 pairs furthest from it. 5 pairs reach -1 or 1, and all of
them include student 1138: their plots have lines in one direction only.

`measure =` selects another property and `top =` the number of pairs,
here the ten pairs furthest from 0 in the longest line.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``line_balance``, measure ``=`` ``"maxV"``, top ``=`` ``10``)`

![](rqa-teams_files/figure-html/plot-anisotropy-maxv-1.png)

Five pairs with student 1140 have the same ratio, -0.43. The longest run
of one action has five actions in the sequence of student 1140 and two
in that of the partner, and (2 - 5) / (2 + 5) is -0.43.

## Step 6. Diagonal recurrence profile

Each diagonal of the plot is one lag between the students.
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
measures how often `y` does, `k` actions later, what `x` did, for every
`k` up to `max_lag` in both directions (Richardson & Dale, 2005; Wallot
& Leonardi, 2018). `peak_excess` is the largest recurrence above the
rate of the whole plot, in percentage points, at the lag in `peak_lag`.
The test shifts one sequence against the other, which keeps both
sequences and breaks their alignment.

\
`profiles`` ``<-`` `[`diagonal_profile`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)`(``team``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`                             team ``=`` ``"Group"``, max_lag ``=`` ``3``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`peaks`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``profiles``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``peaks``, ``unit`` ``==`` ``"114 | 1134 ~ 1135"``)`\
`#>               unit team    x    y peak_lag peak_excess leader surrogates          p p_adjusted`\
`#>  114 | 1134 ~ 1135  114 1134 1135        1       18.64   1134         17 0.05555556        0.6`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``profiles``, unit ``=`` ``"114 | 1134 ~ 1135"``)`

![](rqa-teams_files/figure-html/plot-profile-1.png)

[`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) returns
the values behind the plot. `chance` is the recurrence rate of the whole
plot and `excess` the difference from it.

\
`by_lag`` ``<-`` `[`lags`](https://pak.dynasite.org/DynRQA/reference/lags.md)`(``profiles``, unit ``=`` ``"114 | 1134 ~ 1135"``)`\
`by_lag`\
`#>               unit team    x    y lag recurrence chance excess`\
`#>  114 | 1134 ~ 1135  114 1134 1135  -3      14.29  16.15  -1.86`\
`#>  114 | 1134 ~ 1135  114 1134 1135  -2      18.18  16.15   2.04`\
`#>  114 | 1134 ~ 1135  114 1134 1135  -1      26.09  16.15   9.94`\
`#>  114 | 1134 ~ 1135  114 1134 1135   0      25.00  16.15   8.85`\
`#>  114 | 1134 ~ 1135  114 1134 1135   1      34.78  16.15  18.64`\
`#>  114 | 1134 ~ 1135  114 1134 1135   2      13.64  16.15  -2.51`\
`#>  114 | 1134 ~ 1135  114 1134 1135   3       9.52  16.15  -6.62`

At lag 1 the two students show the same action in 34.78% of the
positions, against 16.15% over the whole plot: an action of student 1134
reappears one position later in the sequence of student 1135 more often
than at any other lag. The excess is positive from lag -2 to lag 1 and
negative at the other three lags.

`p` is 0.056, and no shift of this pair could have given a smaller one.
Sequences of 24 actions allow only 17 shifts longer than the largest
lag, so the smallest possible `p` is 1 / 18. Over the 45 pairs of the
team the smallest adjusted `p` is 0.60. The sequences are too short for
this test to support a lead of any student.

## Step 7. Windowed diagonal recurrence profile

[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
computes the profile inside windows of `window` consecutive actions,
moved forward by `step` (Coco & Dale, 2014). It reports the pairs whose
sequences are too short for the windows.

\
`moving`` ``<-`` `[`window_profile`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)`(``team``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`                         team ``=`` ``"Group"``, window ``=`` ``12``, step ``=`` ``4``, max_lag ``=`` ``3``)`\
`#> Warning: 17 pair(s) shorter than window + 2 = 14 have no window: 114 | 1131 ~ 1132, 114 | 1131 ~ 1133, 114 | 1132 ~ 1133, 114 | 1132 ~ 1134, 114 | 1132 ~ 1135.`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``moving``, ``unit`` ``==`` ``"114 | 1134 ~ 1135"`` ``&`` ``lag`` ``==`` ``1``)`\
`#>               unit team    x    y window start end lag recurrence`\
`#>  114 | 1134 ~ 1135  114 1134 1135      1     1  12   1      45.45`\
`#>  114 | 1134 ~ 1135  114 1134 1135      2     5  16   1      27.27`\
`#>  114 | 1134 ~ 1135  114 1134 1135      3     9  20   1      18.18`\
`#>  114 | 1134 ~ 1135  114 1134 1135      4    21  24   1      33.33`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moving``, unit ``=`` ``"114 | 1134 ~ 1135"``)`

![](rqa-teams_files/figure-html/plot-window-profile-1.png)

The recurrence at lag 1 is highest in the first window, 45.45% over
actions 1 to 12, and falls to 18.18% over actions 9 to 20. The peak of
the whole sequence in Step 6 thus comes mainly from the beginning of the
task, where both students moved between `plan` and `consensus`. The last
window holds only the four actions that remain, so its values rest on
one to four cells each.

## Step 8. Synchrony network

[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
combines the pairs into a directed network. The `weight` of the edge
from one student to another is the largest excess recurrence over the
lags 1 to `max_lag`: how much more often than chance the second student
used, within three actions, the action the first had used. The edge from
a student to themselves is kept and measures how much they repeat their
own earlier actions.

\
`team_sync`` ``<-`` `[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``team``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`                          team ``=`` ``"Group"``, max_lag ``=`` ``3``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`edges`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``team_sync``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``edges``, ``from`` ``==`` ``"1134"``)`\
`#>  team from   to weight lag recurrence chance surrogates          p p_adjusted`\
`#>   114 1134 1131   2.98   3      22.22  19.25         14 0.93333333          1`\
`#>   114 1134 1132  37.94   1      63.64  25.69          5 0.16666667          1`\
`#>   114 1134 1133   8.85   3      30.00  21.15          6 0.71428571          1`\
`#>   114 1134 1134   3.17   1      26.09  22.92        199 0.78000000          1`\
`#>   114 1134 1135  18.64   1      34.78  16.15         17 0.05555556          1`\
`#>   114 1134 1136  10.61   1      27.27  16.67         16 0.47058824          1`\
`#>   114 1134 1137  19.89   1      40.91  21.01         16 0.05882353          1`\
`#>   114 1134 1138   0.15   2      20.00  19.85         10 0.27272727          1`\
`#>   114 1134 1139  -8.13   3       5.56  13.69         14 1.00000000          1`\
`#>   114 1134 1140  25.60   2      46.15  20.56          8 0.11111111          1`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``team_sync``, type ``=`` ``"heatmap"``)`

![](rqa-teams_files/figure-html/plot-heatmap-1.png)

The rows are the leading students. The largest weight is 37.94, from
student 1134 to student 1132 at lag 1. It rests on the 12 actions of
student 1132, the shortest sequence of the team, and its test has only 5
shifts to compare with. The mean weight of the edges leaving a student
is largest for student 1134, at 12.95. The largest of several lags is
taken for every edge, so most weights are positive in any network, also
without coordination. The test takes this into account. The lowest `p`
of the 100 edges is 0.056, and the lowest after the correction over all
edges is 1.000, so the test supports none of them.

The network view draws the same weights as arrows, blue above chance and
red below. It needs the cograph package.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``team_sync``)`

![](rqa-teams_files/figure-html/plot-network-1.png)

All arrows are faded, which marks edges without support from the
corrected test. The ring around each student is their own recurrence
rate, which [`summary()`](https://rdrr.io/r/base/summary.html) returns
with `table = "nodes"`.

\
`members`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``team_sync``, table ``=`` ``"nodes"``)`\
`members`\
`#>  team member  n    RR`\
`#>   114   1131 21 17.91`\
`#>   114   1132 12 36.11`\
`#>   114   1133 13 23.08`\
`#>   114   1134 24 22.92`\
`#>   114   1135 24 15.97`\
`#>   114   1136 23 17.20`\
`#>   114   1137 23 22.87`\
`#>   114   1138 17 32.87`\
`#>   114   1139 21 14.29`\
`#>   114   1140 15 23.56`

Student 1132 returned most to the same actions, with an `RR` of 36.11,
and student 1139 least, with 14.29.

[`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md)
returns one team of the result as a `cograph_network`, the class of the
cograph package: the matrix of weights, a table of members and a table
of edges.

\
[`team_network`](https://pak.dynasite.org/DynRQA/reference/team_network.md)`(``team_sync``, team ``=`` ``"114"``)`\
`#>  from   to weight lag recurrence chance surrogates          p p_adjusted`\
`#>  1131 1131   7.09   1      25.00  17.91        199 0.59500000          1`\
`#>  1131 1132  27.78   2      50.00  22.22          5 0.33333333          1`\
`#>  1131 1133  12.05   3      30.00  17.95          6 0.71428571          1`\
`#>  1131 1134  14.09   3      33.33  19.25         17 0.38888889          1`\
`#>  1131 1135  -0.99   1      14.29  15.28         17 0.88888889          1`\
`#>  1131 1136  -1.24   2      14.29  15.53         16 1.00000000          1`\
`#>  1131 1137   5.38   2      23.81  18.43         16 0.82352941          1`\
`#>  1131 1138   3.50   3      21.43  17.93         10 0.90909091          1`\
`#>  1131 1139  22.56   2      36.84  14.29         14 0.06666667          1`\
`#>  1131 1140  14.92   3      33.33  18.41          8 0.55555556          1`\
`` #> # ... 90 more rows: the element `edges` returns them all. ``

## Step 9. Surrogate test of the pairs

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
with `method = "shift"` recomputes all measures of a
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) result
after shifting one sequence against the other. Each student keeps the
order of their own actions.

\
`shifted`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``pairs``, method ``=`` ``"shift"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``shifted``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``tests``, ``unit`` ``==`` ``"114 | 1134 ~ 1135"``)`\
`#>               unit team    x    y measure observed surrogate_mean surrogate_sd     z surrogates         p p_adjusted`\
`#>  114 | 1134 ~ 1135  114 1134 1135     DET    32.26          33.10         2.17 -0.39         23 1.0000000          1`\
`#>  114 | 1134 ~ 1135  114 1134 1135     LAM    40.86          39.46         3.67  0.38         23 0.9166667          1`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shifted``, unit ``=`` ``"114 | 1134 ~ 1135"``, measure ``=`` ``"DET"``)`

![](rqa-teams_files/figure-html/plot-surrogate-1.png)

The observed `DET` of 32.26 lies below the mean of the shifted
sequences, 33.10, and most shifts give a higher value. The 23 possible
shifts of this pair take only five distinct values.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shifted``, unit ``=`` ``"114 | 1134 ~ 1135"``, type ``=`` ``"measures"``)`

![](rqa-teams_files/figure-html/plot-surrogate-measures-1.png)

With `type = "measures"` the plot shows every measure at once, as the
observed value in standard deviations of its surrogates. No measure of
the pair lies outside the band of 1.96 standard deviations. A shift
moves the lines to other lags and keeps most of them, so these measures
describe what the two students did and respond little to when they did
it. Over the 45 pairs the smallest `p` of `DET` is 0.059.

## Step 10. Comparison of groups of teams

Without the [`subset()`](https://rdrr.io/r/base/subset.html) the same
call analyses the pairs of all 200 teams. `group =` names the
achievement level, which is the same for both members of a pair.

\
`all_pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``group_regulation_long``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`                   team ``=`` ``"Group"``, group ``=`` ``"Achiever"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``all_pairs``)``, n ``=`` ``4``)`\
`#>       unit team x y group n_x n_y    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  1 | 1 ~ 2    1 1 2  High   8   7 12.50 57.14      1    4 4.00    0    NA     0   NA   NA  4.57 0.25    NA`\
`#>  1 | 1 ~ 3    1 1 3  High   8  26 15.87 42.42      7    2 2.00    0    NA 12.12 2.00    2  2.67 0.50     0`\
`#>  1 | 1 ~ 4    1 1 4  High   8  12 13.54 61.54      4    2 2.00    0    NA 15.38 2.00    2  4.54 0.50     0`\
`#>  1 | 1 ~ 5    1 1 5  High   8   3  8.33     0      0   NA   NA   NA    NA     0   NA   NA     0   NA    NA`\
`#> # ... 8996 more rows: print(x, n = Inf) shows them all.`

[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
returns the mean of each measure per group with a bootstrap interval.
The nine pairs of one student are not independent, and neither are the
pairs of one team, so whole teams are resampled (`block = "team"`).

\
`levels_of_teams`` ``<-`` `[`group_measures`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)`(``all_pairs``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"RR"``, ``"DET"``, ``"LAM"``)``,`\
`                                  block ``=`` ``"team"``, seed ``=`` ``1``)`\
`levels_of_teams`\
`#>  group measure    n n_blocks  mean    sd lower upper`\
`#>   High      RR 4500      100 17.15  5.89 16.84 17.46`\
`#>   High     DET 4433      100 31.02 18.61 30.04 31.98`\
`#>   High     LAM 4433      100 22.79 23.53 21.30 24.25`\
`#>    Low      RR 4500      100 16.59  7.07 16.12 17.08`\
`#>    Low     DET 4428      100 32.19 19.63 31.12 33.38`\
`#>    Low     LAM 4428      100 30.03 26.82 28.08 32.06`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``levels_of_teams``, measure ``=`` ``"LAM"``)`

![](rqa-teams_files/figure-html/plot-group-measures-1.png)

[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
tests the difference with permutations of the achievement level over
whole teams and reports Hedges’ `g` (Hedges, 1981) with its bootstrap
interval. `p_adjusted` corrects `p` over the three measures (Benjamini &
Hochberg, 1995).

\
`achievement`` ``<-`` `[`compared`](https://pak.dynasite.org/DynRQA/reference/compared.md)`(``all_pairs``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"RR"``, ``"DET"``, ``"LAM"``)``, block ``=`` ``"team"``, seed ``=`` ``1``)`\
`achievement`\
`#>  measure group_a group_b  n_a  n_b n_blocks_a n_blocks_b mean_a mean_b difference ci_lower ci_upper     g g_lower g_upper effect_size permutations           p  p_adjusted`\
`#>       RR    High     Low 4500 4500        100        100  17.15  16.59       0.57    -0.02     1.17  0.09       0    0.18        1.89         1000 0.054945055 0.082417582`\
`#>      DET    High     Low 4433 4428        100        100  31.02  32.19      -1.17    -2.69     0.37 -0.06   -0.14    0.02       -1.52         1000 0.131868132 0.131868132`\
`#>      LAM    High     Low 4433 4428        100        100  22.79  30.03      -7.24    -9.63    -4.82 -0.29   -0.38   -0.19       -5.37         1000 0.000999001 0.002997003`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``achievement``)`

![](rqa-teams_files/figure-html/plot-compared-1.png)

The 9,000 pairs come from 100 teams per group. 139 pairs share no
action, so their `DET` and `LAM` are not defined and `n` is smaller for
these measures. `LAM` is 7.24 percentage points lower in the
high-achieving teams, with a `g` of -0.29 and an adjusted `p` of 0.003.
`RR` and `DET` do not differ at the usual level. A vertical line needs a
student who repeats an action, so the difference may lie in how the
students of the two groups regulated on their own and does not indicate
stronger coupling in either.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``pairs``)``                                   ``# the measures of all 45 pairs`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``profiles``)``                                ``# the peak and its test for all pairs`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``pairs``)``                               ``# runs without a shared action`\
[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``pairs``)``                          ``# slope on each side of lag 0`\
[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``pairs``)``                             ``# entropy of the blocks of one action`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"114 | 1132 ~ 1134"``)``          ``# another pair, in one colour`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_action``, unit ``=`` ``"114 | 1134 ~ 1135"``, measure ``=`` ``"TT"``)``   ``# length of the runs per action`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``all_pairs``, type ``=`` ``"metrics"``, measure ``=`` ``"LAM"``)``            ``# every pair by achievement`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shifted``, unit ``=`` ``"114 | 1132 ~ 1134"``, type ``=`` ``"measures"``)``  ``# the test of another pair`\
\
`# Other settings`\
[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``team``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``)``      ``# pairs of any students`\
[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``group_regulation_long``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``,`\
`             time ``=`` ``"Time"``, team ``=`` ``"Group"``, iter ``=`` ``0``)``                ``# all teams, without tests`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``pairs``, method ``=`` ``"markov"``, iter ``=`` ``199``, seed ``=`` ``1``)``            ``# sequences with the same transitions`

## Assumptions

- A position is the number of an action within the sequence of a
  student. Two actions at the same position did not happen at the same
  moment, and a lag of one action is not a fixed time.
- Two actions recur only when their codes are the same. Similar actions
  with different codes do not count.
- The measures depend on the minimum line length of two.
- The shift test needs long sequences. With 24 actions it cannot give a
  `p` below 0.05, and with fewer actions the smallest possible value is
  larger.
- An edge describes timing and does not establish that one student
  influenced another.
- [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md), which
  analyse a team as one system, need the same number of values from
  every member. The members of these teams differ in their number of
  actions.
- The comparison of the two achievement levels treats teams as
  independent.

## References

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B, 57*(1), 289-300.

Coco, M. I., & Dale, R. (2014). Cross-recurrence quantification analysis
of categorical and continuous time series: An R package. *Frontiers in
Psychology, 5*, 510.

Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.

Cox, R. F. A., van der Steen, S., Guevara, M., de Jonge-Hoekstra, L., &
van Dijk, M. (2016). Chromatic and anisotropic cross-recurrence
quantification analysis of interpersonal behavior. In C. L. Webber, C.
Ioana, & N. Marwan (Eds.), *Recurrence plots and their quantifications:
Expanding horizons* (pp. 209-225). Springer.

Hedges, L. V. (1981). Distribution theory for Glass’s estimator of
effect size and related estimators. *Journal of Educational Statistics,
6*(2), 107-128.

Richardson, D. C., & Dale, R. (2005). Looking to understand: The
coupling between speakers’ and listeners’ eye movements and its
relationship to discourse comprehension. *Cognitive Science, 29*(6),
1045-1060.

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.

Zbilut, J. P., Giuliani, A., & Webber, C. L. (1998). Detecting
deterministic signals in exceptionally noisy environments using
cross-recurrence quantification. *Physics Letters A, 246*(1-2), 122-128.
