# Recurrence quantification analysis of timed speech turns in team meetings

A log of events with a start and an end, such as the turns of a
conversation, can enter a recurrence analysis in two forms. In the
first, every event is one position of a sequence, whatever its length.
In the second, time is cut into equal steps and each step has one state,
so a long event fills many steps and the time in which nothing happens
is a state of its own. Landfair et al. (2026) call these the sequential
and the time series structure of communication data, and show that the
measures of the two differ.

This page analyses the speech turns of a team of four in a meeting. It
fits the sequence of turns, turns the log into a series with one state
per second, follows that series through its recurrence plot, its states
and the course of the meeting, takes the speakers in pairs, and ends
with the four meetings of the team.

## Data

`meeting_turns` is included in the package. It holds the 2,109 stretches
of speech of one design team of the AMI Meeting Corpus (Carletta, 2007)
in its four meetings, with one row per stretch.

- **Team:** `meeting`, the code of the meeting. `ES2002a` is the project
  kick-off, and `ES2002b`, `ES2002c` and `ES2002d` are the three design
  meetings that follow.
- **Actor:** `speaker`, the role of the person: `PM` the project
  manager, `ME` the marketing expert, `UI` the user interface designer
  and `ID` the industrial designer.
- **Start and end:** `start` and `end`, in seconds from the start of the
  recording.

The members play roles they were given for the day, so the meetings are
elicited and not those of a standing team.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
`kickoff`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``meeting_turns``, ``meeting`` ``==`` ``"ES2002a"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``kickoff``, ``10``)`\
`#>    meeting speaker  start    end`\
`#> 1  ES2002a      PM 50.163 51.198`\
`#> 2  ES2002a      PM 53.487 54.269`\
`#> 3  ES2002a      PM 55.415 77.456`\
`#> 4  ES2002a      ME 66.942 67.755`\
`#> 5  ES2002a      ME 74.710 75.413`\
`#> 6  ES2002a      ID 77.408 80.955`\
`#> 7  ES2002a      PM 80.736 81.296`\
`#> 8  ES2002a      ME 81.575 84.576`\
`#> 9  ES2002a      UI 85.509 88.982`\
`#> 10 ES2002a      ME 86.048 86.912`

The first meeting has 277 turns. The third turn of the project manager
lasts from second 55.4 to second 77.5, and two turns of the marketing
expert fall inside it: turns overlap, and they differ in length.

## Step 1. The sequence of turns

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) takes the
turns in the order of their start, with the speaker as the state. A
recurrent point is a pair of turns of the same speaker. `RR` is the
percentage of pairs of positions that are recurrent. `DET` (determinism)
is the percentage of recurrent points on diagonal lines of at least two
points, which form when a run of speakers returns in the same order.
`LAM` (laminarity) is the percentage on vertical lines, which form when
one speaker takes several turns in a row, and `TT` is the mean length of
those lines (Webber & Zbilut, 1994; Marwan et al., 2007).
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns.

\
`by_turn`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``kickoff``, action ``=`` ``"speaker"``, order ``=`` ``"start"``)`\
`by_turn`\
`#>  unit   n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR`\
`#>     1 277 34.70 58.87   5979  277 2.62 1.03  0.47 59.27 2.48    5  1.70   0  0.89`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_turn``, style ``=`` ``"states"``)`

![](rqa-timed-events_files/figure-html/plot-turns-1.png)

Each point takes the colour of the speaker whose turns recur. The plot
has 277 positions, one per turn. A turn of half a second and a turn of a
minute are one position each, and the plot holds no trace of the time in
which nobody spoke.

## Step 2. One state for every second

[`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md)
cuts the time of the meeting into steps of `step` seconds, one second by
default, starting at the first turn. A speaker is active in a step when
one of their turns overlaps it. The state of a step names the active
speakers, in alphabetical order and joined by `+`, and a step without a
speaker has the state `silent`. `active` is the number of speakers in
the step.

\
`series`` ``<-`` `[`event_series`](https://pak.dynasite.org/DynRQA/reference/event_series.md)`(``kickoff``, actor ``=`` ``"speaker"``, start ``=`` ``"start"``, end ``=`` ``"end"``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``series``, ``time`` ``>=`` ``80`` ``&`` ``time`` ``<=`` ``91``)`\
`#>    time             state active`\
`#> 81   80                PM      1`\
`#> 82   81                PM      1`\
`#> 83   82           ID + PM      2`\
`#> 84   83                ID      1`\
`#> 85   84           ID + PM      2`\
`#> 86   85           ID + PM      2`\
`#> 87   86           ID + ME      2`\
`#> 88   87           ID + ME      2`\
`#> 89   88           ID + ME      2`\
`#> 90   89      ID + ME + PM      3`\
`#> 91   90 ID + ME + PM + UI      4`\
`#> 92   91      ID + ME + PM      3`

\
[`table`](https://rdrr.io/r/base/table.html)`(`[`subset`](https://rdrr.io/r/base/subset.html)`(``series``, select ``=`` ``active``)``)`\
`#> active`\
`#>   0   1   2   3   4 `\
`#> 118 660 238  44   1`

The series has 1,061 seconds. In 660 of them one person speaks, in 238
two, in 44 three and in 1 all four. 118 seconds are silent.

## Step 3. Recurrence of the states of the team

In the series a recurrent point is a pair of seconds with the same
speakers. Silent seconds are alike, so they recur with one another and
add to `RR` and to the line measures, although a silence does not repeat
anything the team did (Duong et al., 2024; Landfair et al., 2026).
`non_recurrent = "silent"` keeps the silent seconds in the series, where
they hold their place in time, and lets them recur with nothing.

\
`per_second`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``series``, action ``=`` ``"state"``, order ``=`` ``"time"``, non_recurrent ``=`` ``"silent"``)`\
`per_second`\
`#>  unit    n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>     1 1061 19.51 80.65  45699   81 3.88 1.81  0.50 91.66 5.59   25  4.13 0.01  2.20`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``per_second``, style ``=`` ``"states"``)`

![](rqa-timed-events_files/figure-html/plot-seconds-1.png)

The blue blocks are the stretches in which the project manager speaks
alone and the red blocks those of the marketing expert. The empty bands
across the plot are the silent seconds and the seconds with rare
combinations of speakers. `DET` is 80.65 against 58.87 for the sequence
of turns, and `LAM` is 91.66 against 59.27. A turn of several seconds
repeats its state over several steps, and these repetitions form lines.
`maxL` is 81: the main diagonal is broken at every silent second, so its
longest part is the longest stretch of the meeting without silence.

With `style = "structure"` the colour shows the line a point belongs to.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``per_second``, style ``=`` ``"structure"``)`

![](rqa-timed-events_files/figure-html/plot-structure-1.png)

Leaving out `non_recurrent` counts silence as a state like the others.

\
`with_silence`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``series``, action ``=`` ``"state"``, order ``=`` ``"time"``)`\
`with_silence`\
`#>  unit    n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO DIV VENTR`\
`#>     1 1061 20.75 80.30  48515 1061 3.87 1.80  0.54 91.25 5.57   29  3.87   0  2.19`

`RR` rises from 19.51 to 20.75, and `maxL` becomes the length of the
series, because the main diagonal is whole again.

## Step 4. Recurrence by state

[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
divides the recurrent points among the states. `occurrences` is the
number of seconds in the state, `points` the number of recurrent points
of the state and `share` its percentage of all points. `DET`, `LAM` and
`TT` are computed over the points of that state alone.

\
`by_state`` ``<-`` `[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``per_second``)`\
`by_state`\
`#>  unit             state occurrences points share    DET    LAM   TT`\
`#>     1                PM         349 121801 55.45  84.31  92.84 7.20`\
`#>     1           ME + PM         173  29929 13.62  60.21  83.24 2.82`\
`#>     1           ID + PM          30    900  0.41  38.00  60.00 2.25`\
`#>     1                ID          39   1521  0.69  66.34  82.05 4.57`\
`#>     1                ME         253  64009 29.14  84.85  94.47 5.69`\
`#>     1           ME + UI          11    121  0.06  58.68  81.82 3.00`\
`#>     1                UI          19    361  0.16  78.39  94.74 3.60`\
`#>     1           ID + ME          18    324  0.15  49.38  72.22 3.25`\
`#>     1      ID + ME + PM          23    529  0.24  34.97  56.52 2.60`\
`#>     1 ID + ME + PM + UI           1      1     0 100.00      0   NA`\
`#>     1      ME + PM + UI           7     49  0.02  51.02  57.14 2.00`\
`#>     1      ID + PM + UI           9     81  0.04  58.02  88.89 2.67`\
`#>     1           ID + UI           5     25  0.01  68.00 100.00 2.50`\
`#>     1           PM + UI           1      1     0 100.00      0   NA`\
`#>     1      ID + ME + UI           5     25  0.01  44.00  60.00 3.00`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_state``)`

![](rqa-timed-events_files/figure-html/plot-states-1.png)

The project manager speaking alone holds 55.45% of the recurrent points,
the marketing expert alone 29.14% and the two speaking at once 13.62%.
The share of a state grows with the square of its seconds, so the states
of the two members who speak most hold almost all points. `TT` is in
seconds here: the state `PM` lasts 7.20 seconds on average once it lasts
at least two. Two states occur in one second only. Their single point
lies on the main diagonal, which gives a `DET` of 100.

## Step 5. Line lengths

[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
counts the lines of each length behind `DET` and `LAM`.

\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``per_second``)`\
`#>  unit     type length count counted`\
`#>     1 diagonal      1 42497   FALSE`\
`#>     1 diagonal      2 19455    TRUE`\
`#>     1 diagonal      3  9544    TRUE`\
`#>     1 diagonal      4  6387    TRUE`\
`#>     1 diagonal      5  2728    TRUE`\
`#>     1 diagonal      6  2488    TRUE`\
`#>     1 diagonal      7   987    TRUE`\
`#>     1 diagonal      8   745    TRUE`\
`#>     1 diagonal      9   672    TRUE`\
`#>     1 diagonal     10   531    TRUE`\
`#> # ... 49 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``per_second``, type ``=`` ``"lines"``)`

![](rqa-timed-events_files/figure-html/plot-lengths-1.png)

A vertical line of 20 points is a state held for 20 seconds. A diagonal
line of 20 points is a stretch of 20 seconds whose states return, second
by second, somewhere else in the meeting.

## Step 6. The course of the meeting

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
recomputes the measures in windows of `window` consecutive seconds,
moved forward by `step`. The columns `start` and `end` give the
positions covered.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``per_second``, window ``=`` ``120``, step ``=`` ``30``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``windows``)``)`\
`#>  unit window start end    RR   DET NRLINE maxL    L ENTR rENTR   LAM    TT maxV RATIO  DIV VENTR`\
`#>     1      1     1 120 53.46 95.77   1068   61 6.90 2.52  0.78 98.47 11.64   24  1.79 0.02  1.75`\
`#>     1      2    31 150 33.31 96.44    575   61 8.05 2.63  0.83 98.64 13.48   24  2.89 0.02  1.47`\
`#>     1      3    61 180 26.64 93.72    561   59 6.41 2.40  0.77 97.78 10.30   24  3.52 0.02  1.98`\
`#>     1      4    91 210 21.58 90.38    564   35 4.98 2.12  0.67 96.81  7.78   24  4.19 0.03  1.88`\
`#>     1      5   121 240 18.67 84.42    513   35 4.42 1.97  0.67 94.16  6.65   20  4.52 0.03  1.85`\
`#>     1      6   151 270 10.84 79.50    345   35 3.60 1.46  0.50 93.40  4.60   20  7.33 0.03  1.38`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"DET"``)`

![](rqa-timed-events_files/figure-html/plot-windows-1.png)

`DET` is 95.77 in the first two minutes and falls to 70.84 in its lowest
window. `measure =` selects another measure.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"RR"``)`

![](rqa-timed-events_files/figure-html/plot-windows-rr-1.png)

## Step 7. The length of the step

A longer step gives a shorter series. With `step = 5` a speaker is
active in a step when they speak at any moment of its five seconds: a
turn of half a second fills the whole step, and more steps have several
speakers.

\
`coarse`` ``<-`` `[`event_series`](https://pak.dynasite.org/DynRQA/reference/event_series.md)`(``kickoff``, actor ``=`` ``"speaker"``, start ``=`` ``"start"``, end ``=`` ``"end"``,`\
`                       step ``=`` ``5``)`\
`per_five`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``coarse``, action ``=`` ``"state"``, order ``=`` ``"time"``, non_recurrent ``=`` ``"silent"``)`\
`per_five`\
`#>  unit   n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>     1 213 20.33 59.41   1953  115 2.81 1.16  0.47 76.97 3.58   11  2.92 0.01  1.58`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``per_five``, style ``=`` ``"states"``)`

![](rqa-timed-events_files/figure-html/plot-coarse-1.png)

The series has 213 steps. `DET` is 59.41 against 80.65 with steps of one
second, and `TT` is 3.58 steps. The line measures depend on the step,
and values from series with different steps are not comparable.

## Step 8. One series for each speaker

With `by = "actor"` every speaker has a series of their own, with the
states `active` and `silent`.

\
`speakers`` ``<-`` `[`event_series`](https://pak.dynasite.org/DynRQA/reference/event_series.md)`(``kickoff``, actor ``=`` ``"speaker"``, start ``=`` ``"start"``, end ``=`` ``"end"``,`\
`                         by ``=`` ``"actor"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``speakers``)`\
`#>   actor time  state`\
`#> 1    ID    0 silent`\
`#> 2    ID    1 silent`\
`#> 3    ID    2 silent`\
`#> 4    ID    3 silent`\
`#> 5    ID    4 silent`\
`#> 6    ID    5 silent`

[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) compares
the series of two speakers (Zbilut et al., 1998; Coco et al., 2021).
With `non_recurrent = "silent"` a recurrent point is a pair of seconds
in which both speak: one second of `x` and one second of `y`.

\
`pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``speakers``, actor ``=`` ``"actor"``, action ``=`` ``"state"``, order ``=`` ``"time"``,`\
`               non_recurrent ``=`` ``"silent"``)`\
`pairs`\
`#>     unit  x  y  n_x  n_y    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV  RATIO  DIV VENTR`\
`#>  ID ~ ME ID ME 1061 1061  5.67 90.66  14501   24 3.99 1.80  0.57 96.54 7.77   49  15.99 0.04  2.16`\
`#>  ID ~ PM ID PM 1061 1061  6.85 93.32  17972   24 4.00 1.81  0.58 99.33 7.85   47  13.63 0.04  2.30`\
`#>  ID ~ UI ID UI 1061 1061  0.67 86.05   1973   13 3.29 1.51  0.61 94.83 4.58   13 128.47 0.08  1.63`\
`#>  ME ~ PM ME PM 1061 1061 25.86 92.74  57754   47 4.68 1.99  0.52 99.33 7.85   47   3.59 0.02  2.30`\
`#>  ME ~ UI ME UI 1061 1061  2.53 86.40   6847   13 3.59 1.62  0.65 94.83 4.58   13  34.15 0.08  1.63`\
`#>  PM ~ UI PM UI 1061 1061  3.06 88.95   8493   13 3.60 1.63  0.66 94.83 4.58   13  29.11 0.08  1.63`

`RR` is the product of the shares of the meeting in which each of the
two speaks, so it is largest for the marketing expert and the project
manager, at 25.86. It does not show whether two people speak at the same
moments.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"ME ~ PM"``)`

![](rqa-timed-events_files/figure-html/plot-cross-1.png)

The columns of the plot are the seconds in which the marketing expert
speaks and the rows those in which the project manager speaks.

## Step 9. Diagonal recurrence profile

Each diagonal of the cross-recurrence plot is one lag between the two
speakers.
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
measures in how many seconds `y` speaks `k` seconds after `x` speaks,
for every `k` up to `max_lag` in both directions (Richardson & Dale,
2005; Wallot & Leonardi, 2018). `chance` is the recurrence rate of the
whole plot. `peak_excess` is the largest recurrence above it, in
percentage points, at the lag in `peak_lag`. The test shifts one series
against the other, which keeps both series and breaks their alignment.

\
`profiles`` ``<-`` `[`diagonal_profile`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)`(``speakers``, actor ``=`` ``"actor"``, action ``=`` ``"state"``,`\
`                             order ``=`` ``"time"``, non_recurrent ``=`` ``"silent"``,`\
`                             max_lag ``=`` ``30``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`profiles`\
`#>     unit  x  y peak_lag peak_excess leader surrogates     p p_adjusted`\
`#>  ID ~ ME ID ME        6       -0.08   none        199 0.890       1.00`\
`#>  ID ~ PM ID PM      -10        1.14     PM        199 0.585       1.00`\
`#>  ID ~ UI ID UI        0        1.22   none        199 0.155       0.93`\
`#>  ME ~ PM ME PM       26       -0.36   none        199 1.000       1.00`\
`#>  ME ~ UI ME UI       30        0.67     ME        199 0.800       1.00`\
`#>  PM ~ UI PM UI      -20        0.98     UI        199 0.675       1.00`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``profiles``, unit ``=`` ``"ME ~ PM"``)`

![](rqa-timed-events_files/figure-html/plot-profile-1.png)

\
`by_lag`` ``<-`` `[`lags`](https://pak.dynasite.org/DynRQA/reference/lags.md)`(``profiles``, unit ``=`` ``"ME ~ PM"``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``by_lag``, ``lag`` ``>=`` ``-``3`` ``&`` ``lag`` ``<=`` ``3``)`\
`#>     unit  x  y lag recurrence chance excess`\
`#>  ME ~ PM ME PM  -3      19.19  25.86  -6.68`\
`#>  ME ~ PM ME PM  -2      18.79  25.86  -7.07`\
`#>  ME ~ PM ME PM  -1      18.21  25.86  -7.66`\
`#>  ME ~ PM ME PM   0      19.23  25.86  -6.64`\
`#>  ME ~ PM ME PM   1      20.09  25.86  -5.77`\
`#>  ME ~ PM ME PM   2      20.40  25.86  -5.47`\
`#>  ME ~ PM ME PM   3      20.04  25.86  -5.83`

At lag 0 the marketing expert and the project manager speak in the same
second in 19.23% of the seconds, against a rate of 25.86% over the whole
plot. The recurrence is lowest near lag 0 and rises with the distance in
both directions: the two speak at the same moment less often than their
shares of the meeting would give. All values of this pair lie below
`chance`, and the test supports a lead of neither.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``profiles``, unit ``=`` ``"ID ~ UI"``)`

![](rqa-timed-events_files/figure-html/plot-profile-second-1.png)

The profile of the two designers peaks at lag 0, where both speak in
1.89% of the seconds against a rate of 0.67%. They speak least of the
four, so the profile rests on few seconds, and its `p` is 0.155.

## Step 10. Synchrony network

[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
combines the pairs into a directed network. The `weight` of the edge
from one speaker to another is the largest excess recurrence over the
lags 1 to `max_lag`: how much more often than chance the second speaks
within 30 seconds after the first. The edge from a speaker to themselves
is kept and measures how much their own speech continues.

\
`team_sync`` ``<-`` `[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``speakers``, actor ``=`` ``"actor"``, action ``=`` ``"state"``, order ``=`` ``"time"``,`\
`                          non_recurrent ``=`` ``"silent"``, max_lag ``=`` ``30``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`team_sync`\
`#>  from to weight lag recurrence chance surrogates     p p_adjusted`\
`#>    ID ID   8.40   1       9.91   1.50        199 0.005  0.0200000`\
`#>    ID ME  -0.08   6       5.59   5.67        199 0.805  1.0000000`\
`#>    ID PM   0.65  21       7.50   6.85        199 0.540  0.9440000`\
`#>    ID UI   0.84   1       1.51   0.67        199 0.235  0.6266667`\
`#>    ME ID  -0.55  25       5.12   5.67        199 0.940  1.0000000`\
`#>    ME ME  17.55   1      38.96  21.42        199 0.005  0.0200000`\
`#>    ME PM  -0.36  26      25.51  25.86        199 0.900  1.0000000`\
`#>    ME UI   0.67  30       3.20   2.53        199 0.590  0.9440000`\
`#>    PM ID   1.14  10       7.99   6.85        199 0.500  0.9440000`\
`#>    PM ME  -1.71  30      24.15  25.86        199 1.000  1.0000000`\
`#>    PM PM  17.25   1      48.49  31.24        199 0.005  0.0200000`\
`#>    PM UI  -0.26  25       2.80   3.06        199 0.910  1.0000000`\
`#>    UI ID   1.12   1       1.79   0.67        199 0.130  0.4160000`\
`#>    UI ME   0.28  28       2.81   2.53        199 0.780  1.0000000`\
`#>    UI PM   0.98  20       4.03   3.06        199 0.475  0.9440000`\
`#>    UI UI   3.76   1       4.06   0.30        199 0.005  0.0200000`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``team_sync``, type ``=`` ``"heatmap"``)`

![](rqa-timed-events_files/figure-html/plot-heatmap-1.png)

The rows are the leading speakers. The four edges from a speaker to
themselves have the largest weights, from 3.76 to 17.55, all at lag 1: a
speaker who speaks in one second often speaks in the next. Their
adjusted `p` is 0.02. Among the twelve edges between two speakers the
largest weight is 1.14 and the smallest adjusted `p` is 0.416, so the
test supports none of them.

## Step 11. The four meetings

With `team = "meeting"` every meeting has its own time axis, which
starts at its first turn. `session = "team"` then makes each meeting one
unit of [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md).

\
`all_series`` ``<-`` `[`event_series`](https://pak.dynasite.org/DynRQA/reference/event_series.md)`(``meeting_turns``, actor ``=`` ``"speaker"``, start ``=`` ``"start"``,`\
`                           end ``=`` ``"end"``, team ``=`` ``"meeting"``)`\
`meetings`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``all_series``, action ``=`` ``"state"``, order ``=`` ``"time"``, session ``=`` ``"team"``,`\
`                non_recurrent ``=`` ``"silent"``)`\
`meetings`\
`#>     unit session    n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  ES2002a ES2002a 1061 19.51 80.65  45699   81 3.88 1.81  0.50 91.66 5.59   25  4.13 0.01  2.20`\
`#>  ES2002b ES2002b 2152 13.71 84.36 120042 1198 4.46 2.01  0.51 93.22 6.33   46  6.15    0  2.33`\
`#>  ES2002c ES2002c 2407 13.85 84.95 156918  393 4.35 2.00  0.49 93.27 6.41   49  6.13    0  2.39`\
`#>  ES2002d ES2002d 2399 13.30 71.80 158370  339 3.47 1.63  0.39 85.30 4.75   56  5.40    0  2.04`

The series of the kick-off has 1,061 seconds and those of the three
design meetings between 2,152 and 2,407. `DET` lies between 71.80 and
84.95, and is lowest in the last meeting. These are four meetings of one
team, so the differences describe this team and support no statement
about the phases of a design project.

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
follows every meeting through its own course.

\
`meeting_windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``meetings``, window ``=`` ``120``, step ``=`` ``30``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``meeting_windows``)``)`\
`#>     unit session window start end    RR   DET NRLINE maxL    L ENTR rENTR   LAM    TT maxV RATIO  DIV VENTR`\
`#>  ES2002a ES2002a      1     1 120 53.46 95.77   1068   61 6.90 2.52  0.78 98.47 11.64   24  1.79 0.02  1.75`\
`#>  ES2002a ES2002a      2    31 150 33.31 96.44    575   61 8.05 2.63  0.83 98.64 13.48   24  2.89 0.02  1.47`\
`#>  ES2002a ES2002a      3    61 180 26.64 93.72    561   59 6.41 2.40  0.77 97.78 10.30   24  3.52 0.02  1.98`\
`#>  ES2002a ES2002a      4    91 210 21.58 90.38    564   35 4.98 2.12  0.67 96.81  7.78   24  4.19 0.03  1.88`\
`#>  ES2002a ES2002a      5   121 240 18.67 84.42    513   35 4.42 1.97  0.67 94.16  6.65   20  4.52 0.03  1.85`\
`#>  ES2002a ES2002a      6   151 270 10.84 79.50    345   35 3.60 1.46  0.50 93.40  4.60   20  7.33 0.03  1.38`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``meeting_windows``, measure ``=`` ``"DET"``)`

![](rqa-timed-events_files/figure-html/plot-meeting-windows-1.png)

## References

Carletta, J. (2007). Unleashing the killer corpus: Experiences in
creating the multi-everything AMI Meeting Corpus. *Language Resources
and Evaluation, 41*(2), 181-190.

Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.

Duong, S., Davis, T. J., Bachman, H. J., Votruba-Drzal, E., & Libertus,
M. E. (2024). Exploring dynamic structures of dyadic conversations using
categorical cross recurrence quantification analysis: A tutorial. *The
Quantitative Methods for Psychology, 20*(2), 121-136.

Landfair, J. T., Peel, M. A., Johnson, C. J., Amazeen, P. G., & Cooke,
N. J. (2026). Applications of categorical recurrence quantification
analysis to communications in teams: Lessons learned and best practices.
*Journal of Cognitive Engineering and Decision Making*.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Richardson, D. C., & Dale, R. (2005). Looking to understand: The
coupling between speakers’ and listeners’ eye movements and its
relationship to discourse comprehension. *Cognitive Science, 29*(6),
1045-1060.

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.

Webber, C. L., Jr., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.

Zbilut, J. P., Giuliani, A., & Webber, C. L. (1998). Detecting
deterministic signals in exceptionally noisy environments using
cross-recurrence quantification. *Physics Letters A, 246*(1-2), 122-128.
