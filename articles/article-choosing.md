# Choosing a recurrence analysis

DynRQA exports 34 verbs. Each verb serves one kind of question about
recurrence: how often a sequence returns to earlier states, how two
sequences repeat each other, how the members of a team move together, or
how far a result can be relied on. This article lists those questions
and names the verb for each.

The first section describes the data arguments shared by every verb that
reads data. The second maps questions to verbs in ten groups. The
remaining sections cover the type of data, the surrogate methods, series
of unequal length, the settings that change results, and the analyses
the package leaves out. The example calls use the bundled datasets and
are shown without output.

## The data and the unit

Twelve verbs read data directly, and the other twenty-two take the
result of one of them. The twelve share one set of arguments for naming
the columns of a long table, with one row per event or occasion.

| **Argument** | **Meaning** |
|----|----|
| `actor` | The column that identifies whose sequence a row belongs to. |
| `action` or `value` | The column of states (categorical) or of measured values (continuous). The two arguments mean the same thing, and one of them is given. |
| `time` | The column of event times. It orders the events and, without `session`, starts a new sequence at a gap longer than `time_threshold` seconds (900 by default). |
| `order` | The column of an explicit ordering key, such as an occasion number. |
| `session` | A further column that identifies sequences within an actor. |
| `group` | One or more columns to analyse by. The value is carried into the results as the `group` column. |
| `team` | The column of a team identifier, constant within an actor. Pairs are formed within teams, and in [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) the members of a team are its variables. |

The same verbs also accept a wide table with one row per sequence, a
list of sequences, a single vector or time series, and `tna`,
`group_tna`, `netobject`, `netobject_group`, `nestimate_data` and
`stslist` objects.

Each actor, divided further by `session` and by `group` where these are
given, is one sequence. Every sequence is analysed on its own, with its
own recurrence plot and its own row in
[`summary()`](https://rdrr.io/r/base/summary.html). For the verbs that
analyse pairs the unit is the pair, and for
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) it is
the team or the multivariate sequence.

The `type` argument sets how recurrence is defined. With the default
`"auto"`, numeric input is continuous and anything else is categorical.
Categorical sequences recur on exact matches. Continuous sequences recur
when two points lie within `radius` of each other, so continuous data
need either `radius` or `target_rr`.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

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

## Questions and verbs

### One sequence

| **Question** | **Verb** |
|----|----|
| How often each sequence returns to earlier states, and whether the returns form lines | [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) |
| The number of diagonal and vertical lines of each length | [`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md) |

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) returns
thirteen measures for each unit. `RR` is the percentage of recurrent
points, `DET` the percentage of recurrent points on diagonal lines, and
`LAM` the same percentage for vertical lines.
[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
others. The three results below are reused in the later examples.

\
`steps`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``step_data``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``5``)`\
`students`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``group_regulation_long``, ``Group`` ``<=`` ``10`` ``|`` ``Group`` ``>`` ``190``)`\
`coded`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``students``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``, group ``=`` ``"Achiever"``)`\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``)`

### Settings

| **Question** | **Verb** |
|----|----|
| The delay of the embedding | [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) |
| The mutual information or the autocorrelation at every lag | [`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md), [`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md) |
| The embedding dimension, by Cao’s method | [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) |
| Cao’s statistics at every dimension | [`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md) |
| The percentage of false nearest neighbours at every dimension | [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md) |
| The radius that gives a target recurrence rate | [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) |

[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) picks
the first minimum of the average mutual information, or with
`method = "acf"` the first lag at which the autocorrelation has fallen
to `crossing`.
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
returns the percentages and chooses no dimension.
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md),
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md),
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) and
the autocorrelation method need continuous data. The chosen values go
into [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) as
`delay`, `embed` and `radius`. The `target_rr` argument applies the rule
of [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md)
inside the call.

\
`lag`` ``<-`` `[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``step_data``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``)`\
[`mutual_information`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)`(``lag``)`\
`decay`` ``<-`` `[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``step_data``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, method ``=`` ``"acf"``, crossing ``=`` ``0.37``)`\
[`autocorrelation`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)`(``decay``)`\
`dimension`` ``<-`` `[`embedding`](https://pak.dynasite.org/DynRQA/reference/embedding.md)`(``step_data``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, delay ``=`` ``1``, dim_max ``=`` ``15``)`\
[`cao_statistics`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md)`(``dimension``)`\
[`false_neighbors`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)`(``step_data``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, delay ``=`` ``1``)`\
[`radius`](https://pak.dynasite.org/DynRQA/reference/radius.md)`(``step_data``, value ``=`` ``"Steps"``, order ``=`` ``"Seq"``, target ``=`` ``5``, normalize ``=`` ``"zscore"``)`

### Change over time

| **Question** | **Verb** |
|----|----|
| How the measures change along each sequence | [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) |
| How the lead and lag between two sequences change along them | [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md) |

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
takes a result of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) or
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and recomputes
the measures in windows of `window` consecutive positions, moved forward
by `step`.
[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
reads the data of a pair. A drift of the whole series is the subject of
[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md),
listed under the plot as a geometric object.

\
[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``steps``, window ``=`` ``90``, step ``=`` ``30``)`\
[`window_profile`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`               normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``, window ``=`` ``30``, step ``=`` ``10``, max_lag ``=`` ``3``)`

### Two sequences

| **Question** | **Verb** |
|----|----|
| How alike two sequences are at every pair of positions | [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) |
| Which sequence repeats the other, and how many steps later | [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md) |
| The recurrence at every lag behind that profile | [`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) |
| Whether one sequence stays in the shared states longer than the other | [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md) |

With `actor`, every pair of sequences is analysed, within each team when
`team` is given. Two sequences can also be passed directly as `data` and
`y`. In
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
a peak at a positive lag means that the second sequence follows the
first.
[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
takes a [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md)
result.

\
`pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`                   normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
[`anisotropy`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)`(``pairs``)`\
`profile`` ``<-`` `[`diagonal_profile`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`                            normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``, max_lag ``=`` ``5``, iter ``=`` ``199``, seed ``=`` ``1``)`\
[`lags`](https://pak.dynasite.org/DynRQA/reference/lags.md)`(``profile``)`

### Several variables or a team

| **Question** | **Verb** |
|----|----|
| Whether several variables recur together as one vector, under one radius | [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) |
| Whether several variables recur at the same times, each under its own radius | [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) |
| Who repeats whom in a team, as a directed network with a test of every edge | [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) |
| The network of one team as a `cograph_network` | [`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md) |

The variables are several `action` or `value` columns, the members of a
team, or the columns of a matrix.
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) suits
variables on different scales, because each variable keeps its own
radius or its own target rate. Both verbs need variables of equal
length. Without `team`,
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
places all sequences in one network, as in the call below.

\
[`md`](https://pak.dynasite.org/DynRQA/reference/md.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``, ``"Effort"``)``,`\
`       order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
[`joint`](https://pak.dynasite.org/DynRQA/reference/joint.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``)``,`\
`          order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`synchrony`` ``<-`` `[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`                          normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``, max_lag ``=`` ``3``, iter ``=`` ``199``, seed ``=`` ``1``)`\
[`team_network`](https://pak.dynasite.org/DynRQA/reference/team_network.md)`(``synchrony``)`

### States of a categorical sequence

| **Question** | **Verb** |
|----|----|
| Which states contribute the recurrent points and the lines | [`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md) |
| The time between successive occurrences of each state | [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md) |
| Whether a state is reached through the same history or through different ones | [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md) |
| How varied the rectangular blocks of the plot are | [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md) |

All four take a categorical result. The measures of
[`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
depend on the order in which the states are coded, which its `states`
argument sets.

\
[`state_measures`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)`(``coded``)`\
[`recurrence_times`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)`(``coded``)`\
[`heterogeneous`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)`(``coded``)`\
[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``coded``)`

### The plot as a geometric object

| **Question** | **Verb** |
|----|----|
| The recurrence plot read as a network of time points | [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md) |
| Degree, clustering, betweenness and closeness of every time point | [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md) |
| How unevenly the recurrent points fill boxes of several sizes | [`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md) |
| Whether recurrence fades with the distance in time | [`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md) |
| How long a series stays away from a state before it returns | [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md) |

[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
takes a continuous result of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) or
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md). The
other three verbs take any result of the four fitting verbs.

\
`network`` ``<-`` `[`recurrence_network`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)`(``fit``)`\
[`recurrence_nodes`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)`(``network``)`\
[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``fit``)`\
[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``steps``)`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``)`

### Testing against chance

| **Question** | **Verb** |
|----|----|
| Whether a measure differs from what sequences without the tested structure give | [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md) |
| Whether the peak of a lag profile exceeds what broken alignment gives | [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md) with `iter` |
| Whether an edge of a team network exceeds chance | [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) with `iter` |

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
takes a fitted result and a `method`. The section on surrogate methods
describes the six.

\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``coded``, method ``=`` ``"markov"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``pairs``, method ``=`` ``"shift"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``steps``, method ``=`` ``"iaaft"``, iter ``=`` ``199``, seed ``=`` ``1``)`

### Uncertainty and sensitivity

| **Question** | **Verb** |
|----|----|
| A confidence interval for a line measure of one plot | [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md) |
| Whether a result holds under other settings | [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md) |

[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
resamples the lines of a plot (Schinkel et al., 2009) and covers `DET`,
`L`, `ENTR`, `LAM`, `TT` and `VENTR`. Its intervals treat lines as
independent and are a lower bound on the uncertainty.
[`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
repeats a fit over every combination of the values given for `radius` or
`target_rr`, `embed`, `delay`, `min_diag`, `min_vert` and `theiler`.

\
`off_diagonal`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``,`\
`                    normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``, theiler ``=`` ``1``)`\
[`bootstrapped`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)`(``off_diagonal``, measures ``=`` ``"DET"``, iter ``=`` ``1000``, seed ``=`` ``1``)`\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, target_rr ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``10``, ``20``)``)`

### Comparing groups

| **Question** | **Verb** |
|----|----|
| The mean of each measure in each group, with a bootstrap interval | [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md) |
| The difference between two groups, with an effect size and a permutation test | [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) |

Both verbs take a result whose units carry a group. The measures are
computed per sequence and then averaged, with each unit counting once.
When an actor contributes several units, whole actors are resampled and
relabelled.
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
reports Hedges’ g with its interval and adjusts the p-values with the
Benjamini-Hochberg method.

\
[`group_measures`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)`(``coded``, iter ``=`` ``1000``, seed ``=`` ``1``)`\
[`compared`](https://pak.dynasite.org/DynRQA/reference/compared.md)`(``coded``, iter ``=`` ``1000``, seed ``=`` ``1``)`

## Categorical or continuous data

The type of data decides which arguments and which verbs apply.

|  | **Categorical** | **Continuous** |
|----|----|----|
| **Recurrence** | Two positions hold the same state. | Two points lie within the radius. |
| **Arguments that apply** | `embed`, `delay` | `radius` or `target_rr`, `normalize`, `rescale`, `metric`, `embed`, `delay` |
| **Verbs for this type only** | [`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md), [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md), [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md), [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md) | [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md), [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md), [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md), [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md), [`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md) |
| **Surrogate methods for this type only** | `"markov"` | `"fourier"`, `"aaft"`, `"iaaft"` |

With `embed` above 1, a categorical point is the run of `embed` states
spaced `delay` apart. Repeated states form rectangles in a categorical
plot, so the entropy of the line lengths says little about such data,
and
[`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)
summarizes the areas of the rectangles (Leonardi, 2018).
`type = "categorical"` reads numeric codes as states.

The
[`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)
function turns a continuous series into a categorical one. Each run of
`embed` values is replaced by its order pattern, the rank order of the
values (Bandt & Pompe, 2002): `"123"` is a rise and `"321"` a fall. Two
time points then recur when they have the same pattern. The analysis
needs no radius, does not change under any increasing transformation of
the data, and is little affected by a slow drift. For a long table the
verb returns one row per sequence and position, which
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) reads with
`actor = "unit"` and `action = "pattern"`.

\
`patterns`` ``<-`` `[`order_patterns`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                           order ``=`` ``"occasion"``, embed ``=`` ``3``)`\
[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``patterns``, actor ``=`` ``"unit"``, action ``=`` ``"pattern"``)`

## Surrogate methods and their hypotheses

Each method of
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
keeps part of the data and removes the rest. A measure that differs from
the surrogates reflects the part that was removed (Theiler et al.,
1992).

| **Method** | **Keeps** | **Removes** | **Data** |
|----|----|----|----|
| `"shuffle"` | The states or values and their frequencies | Every dependence on order | Any result. For pairs, the second sequence is permuted. |
| `"markov"` | The transition counts, the first state and the last state | Structure beyond first-order dependence | Categorical only |
| `"shift"` | Both sequences intact | The alignment between them | [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) results only |
| `"fourier"` | The power spectrum, and with it the linear autocorrelation, exactly | The values, which become Gaussian-like, and any structure outside a linear Gaussian process | Continuous, one variable, no missing values |
| `"aaft"` | The values exactly and the power spectrum approximately | Structure outside a linear Gaussian process seen through a monotonic measurement function | Continuous, one variable, no missing values |
| `"iaaft"` | The values exactly and the power spectrum more closely than `"aaft"` | The same as `"aaft"` | Continuous, one variable, no missing values |

- **Recurrence rate:** `RR` cannot change under `"shuffle"` for
  categorical sequences, or under `"shuffle"`, `"aaft"` and `"iaaft"`
  for a continuous series without embedding at a fixed radius. The line
  measures `DET` and `LAM` carry the test there.
- **Exact tests:** when a sequence admits at most `iter` distinct
  shuffles or shifts, each is used once and the test is exact. The
  Markov test is exact under a first-order Markov chain.
- **Periodic ends:** the three Fourier methods treat the series as
  periodic, so a large mismatch between its two ends adds spurious
  high-frequency power.

## Series of unequal length

RQA measures depend on the size of the plot, so sequences of unequal
length are not directly comparable (Thaikkandi & Sharika, 2023).
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) accepts
two sequences of unequal length and gives a rectangular plot.
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) need
variables of equal length. No verb cuts a sequence to make lengths
match, and sequences are never joined, which would create recurrences
across the seams. The help pages give three options.

- **A common target recurrence rate:** `target_rr` gives each unit the
  smallest radius that reaches the same recurrence rate, which keeps the
  measures comparable across sequences (Marwan, 2011).
- **Windows of equal size:**
  [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
  computes the measures in windows of one size for every unit. A unit
  shorter than `window` has no window and is named in a warning. In the
  call below, 76 of the 200 students have fewer than ten actions and are
  reported this way.
- **Group summaries of windows:**
  [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
  accepts a
  [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
  result. Each unit is summarized by the mean of its windows, and the
  units are then averaged. The help page states that this route rests on
  one preprint and has no reference implementation, and that its rows
  are descriptive.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``coded``, window ``=`` ``10``, step ``=`` ``5``)`\
[`group_measures`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)`(``windows``, iter ``=`` ``1000``, seed ``=`` ``1``)`

## Settings that change results

- **Theiler window:** the default `theiler = 0` keeps every cell of the
  plot, including the main diagonal, where each point recurs with
  itself. In the plot of one sequence, `maxL` then equals the series
  length and `DIV` is one over that length. `theiler = 1` leaves out the
  main diagonal, and a larger value leaves out every pair closer than
  that many steps. A fit with `theiler = 1` is needed before
  [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md),
  which otherwise warns that the main diagonal dominates the resampled
  `DET` and `L`. Cross plots have no such line.
  [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
  always leaves self-links out, following the definition of a recurrence
  network.
- **Normalization:** `normalize` is `"none"` by default. `"zscore"` and
  `"unit"` rescale each unit with its own statistics, so a radius is
  then expressed on the scale of that unit. `normalize = "none"` with a
  fixed `radius` gives the same absolute distance in every unit.
- **Radius or target rate:** a fixed `radius` applies one distance to
  every unit, and the recurrence rate differs between units. `target_rr`
  fixes the rate, and the radius used for each unit is reported in the
  `radius` column. Ties between distances can push the rate above the
  target.
- **Minimum line lengths:** `min_diag` and `min_vert` are 2 by default.
  `DET` and `LAM` count only lines of at least that many points.
  [`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
  also lists the shorter runs, marked `counted = FALSE`.
- **Rounding at the radius:** a distance that exceeds the radius by
  rounding error alone counts as within it, so a result does not depend
  on the unit in which decimal data are stored.
- **Group:** in
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), `group`
  divides each actor and session into one sequence per group value, and
  a group that is constant within a sequence only labels it. Each piece
  is normalized on its own and, with `target_rr`, receives its own
  radius. A group value that returns after another one within a sequence
  is an error, and a `session` column that numbers the runs resolves it.
- **White lines at the border:**
  [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
  leaves out lines that touch the edge of the plot by default, and
  `border = "keep"` counts them at their visible length. Reference
  programs differ on this point.

\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, theiler ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``1``)``)`\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, min_diag ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``)``)`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``fit``, border ``=`` ``"keep"``)`

## What the package leaves out

- **Transformations of the data:** smoothing, differencing and velocity
  transforms are applied before the call, because the package never
  alters the data it is given.
- **Fixed number of neighbours:** this threshold needs one radius per
  point and gives an asymmetric plot, while the measures, the network
  and the plots assume a symmetric one.
- **Corridor threshold:** the recurrence-plot directory describes it as
  unsuitable for quantification.
- **Twin surrogates:** a single implementation was available, so the
  values could not be checked against a second one.
- **Group within pairs and teams:** `group` only labels pairs and teams,
  because no reference defines how to pair the pieces of divided
  sequences.
  [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
  has no `group` argument.
- **Recurrence-time measures:** the mean recurrence time, the recurrence
  time entropy and the number of the most probable recurrence time are
  absent, because the two reference implementations give different
  values.
  [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
  reports the number, mean, maximum and entropy of the white lines.
- **Categorical recurrence networks:** exact matching links every pair
  of equal states, so the network would restate the state frequencies.

## References

Bandt, C., & Pompe, B. (2002). Permutation entropy: A natural complexity
measure for time series. *Physical Review Letters, 88*(17), 174102.

Leonardi, G. (2018). A method for the computation of entropy in the
recurrence quantification analysis of categorical time series. *Physica
A: Statistical Mechanics and its Applications, 512*, 824-836.

Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
based data analysis. *International Journal of Bifurcation and Chaos,
21*(4), 1003-1017.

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
