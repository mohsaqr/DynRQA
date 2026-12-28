# Multivariate recurrence quantification analysis of experience sampling data

Recurrence quantification analysis captures how a time series returns to
values it has taken before. With several series, the same measures
describe whether two occasions that are alike in one series are also
alike in another, and whether one series repeats another after a delay.

This page analyses experience sampling data of one learner: six
variables rated repeatedly over the study. The first part treats the six
variables as one state and follows it over time. The second part takes
the variables two at a time: whether they recur together, which of the
two comes first, and the network that the pairs form. The last part
compares the learner with nine others. One series alone is analysed in
the univariate page.

## Data

`regulation_diary` is included in the package. It holds experience
sampling data: ten learners, listed under pseudonyms, rated six
variables on 78 or 79 occasions, each from 0 to 100.

- **Person:** `name`. The analysis takes Kenji, who answered every
  variable on all 78 occasions.
- **Order:** `occasion` numbers the occasions of a person.
- **Values:** `Motivation`, `Enjoyment`, `Anxiety`, `Efficacy`, `Effort`
  and `Regulation`.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`

\
`variables`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``, ``"Anxiety"``, ``"Efficacy"``, ``"Effort"``, ``"Regulation"``)`\
`person`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``regulation_diary``, ``name`` ``==`` ``"Kenji"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``person``)`\
`#>      name occasion Motivation Enjoyment   Anxiety Efficacy   Effort Regulation`\
`#> 238 Kenji        1   71.15385  47.12644  69.09091 83.72093 82.53968   55.05618`\
`#> 239 Kenji        2   63.46154  64.36782 100.00000 76.74419 85.71429   55.05618`\
`#> 240 Kenji        3   44.23077  72.41379  81.81818 86.04651 80.95238   48.31461`\
`#> 241 Kenji        4   63.46154  64.36782  80.00000 95.34884 92.06349   56.17978`\
`#> 242 Kenji        5   61.53846  60.91954 100.00000 81.39535 80.95238   65.16854`\
`#> 243 Kenji        6   67.30769  68.96552 100.00000 74.41860 87.30159   62.92135`

Three of the variables fall during the study. The mean of `Efficacy` is
76.27 over the first 34 occasions and 38.64 over the last 44, that of
`Effort` 84.31 and 53.93, and that of `Enjoyment` 54.43 and 31.03.
`Anxiety` was rated at its maximum of 100 on 50 of the 78 occasions.

## Step 1. Multidimensional recurrence

[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) treats the
variables named in `value` as one series with several dimensions (Wallot
et al., 2016). Two occasions recur when the distance between their whole
sets of ratings is at most the radius. With `normalize = "zscore"` each
variable is standardized with its own mean and standard deviation, and
`target_rr` gives the smallest radius at which 10% of the pairs of
occasions recur. The columns are the measures of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md): `DET` is
the percentage of recurrent points on diagonal lines, which form when a
run of states is repeated in the same order, and `LAM` the percentage on
vertical lines, which form when the state stays near an earlier state on
consecutive occasions (Marwan et al., 2007).

\
`state`` ``<-`` `[`md`](https://pak.dynasite.org/DynRQA/reference/md.md)`(``person``, actor ``=`` ``"name"``, value ``=`` ``variables``, order ``=`` ``"occasion"``,`\
`            normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`state`\
`#>   unit actor                                                      members  n radius    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 78   1.57 10.03 40.00     73   78 3.34 0.76  0.47 48.85 2.81    7  3.99 0.01  1.18`

A recurrence is a return of the whole state. `DET` is 40.00 and `LAM` is
48.85, so about half of the recurrent points lie on vertical lines. The
longest of them, `maxV`, covers 7 occasions.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state``, style ``=`` ``"structure"``)`

![](rqa-multivariate_files/figure-html/plot-md-1.png)

The recurrences concentrate in one block over the first 34 occasions,
and most of the lines lie in it. The states of the later occasions recur
with each other in small scattered groups, and little with those of the
block. Occasion 53 recurs with no other: `Motivation`, `Anxiety` and
`Efficacy` were all rated 0 on it.

The `style = "distance"` view shades every pair of occasions by the
distance between their states, darkest where they are closest, so it
does not depend on the radius. The colour steps are placed at shares of
all pairs.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state``, style ``=`` ``"distance"``)`

![](rqa-multivariate_files/figure-html/plot-md-distance-1.png)

With `scale = "linear"` the steps are placed at equal distances, or at
the distances given in `breaks`.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state``, style ``=`` ``"distance"``, scale ``=`` ``"linear"``, breaks ``=`` ``1``:``6``)`

![](rqa-multivariate_files/figure-html/plot-md-linear-1.png)

Both views show the block of the first 34 occasions as the darkest
region. In the second, one shade is one unit of distance, in standard
deviations of the variables. Occasion 53 lies more than five units from
every other occasion.

## Step 2. Windowed analysis of the multidimensional state

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
recomputes the measures in windows of `window` consecutive occasions,
moved forward by `step`, with the radius of the fit (Webber & Zbilut,
2005).

\
`state_windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``state``, window ``=`` ``30``, step ``=`` ``6``)`\
`state_windows`\
`#>   unit actor                                                      members window start end    RR   DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      1     1  30 29.33 53.03     47   30  2.98 0.89  0.55 62.12 3.22    7  1.81 0.03  1.36`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      2     7  36 28.89 50.00     45   30  2.89 0.74  0.54 60.38 2.66    6  1.73 0.03  1.04`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      3    13  42 21.11 50.53     29   30  3.31 0.88  0.64 58.42 2.71    6  2.39 0.03  1.10`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      4    19  48 16.44 48.65     17   30  4.24 1.14  0.82 56.08 2.77    6  2.96 0.03  1.17`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      5    25  54 14.89 28.36      5   30  7.60 0.50  0.72 41.04 2.39    3  1.90 0.03  0.67`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      6    31  60 15.11 33.82      9   30  5.11 0.35  0.50 40.44 2.39    3  2.24 0.03  0.67`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      7    37  66 13.11 35.59      7   30  6.00 0.41  0.59 33.05 2.44    3  2.71 0.03  0.69`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      8    43  72 13.33 35.00      7   30  6.00 0.41  0.59 33.33 2.50    3  2.62 0.03  0.69`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      9    49  78 10.00 37.78      3   30 11.33 0.64  0.92 15.56 2.00    2  3.78 0.03     0`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state_windows``, measure ``=`` ``"RR"``)`

![](rqa-multivariate_files/figure-html/plot-md-windows-1.png)

The radius is the same in every window, so `RR` shows how closely the
states of a window lie together. It falls from 29.33 in the first window
to 14.89 in the fifth, which covers occasions 25 to 54, and to 10.00 in
the last.

For the measures of line lengths `interval = TRUE` adds the bootstrap
interval of each window, obtained by resampling its lines (Schinkel et
al., 2009). The dashed line is the value of the whole series.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state_windows``, measure ``=`` ``"LAM"``, interval ``=`` ``TRUE``, seed ``=`` ``1``)`

![](rqa-multivariate_files/figure-html/plot-md-windows-lam-1.png)

`LAM` is 62.12 in the first window and still 56.08 in the fourth, then
falls to 15.56 in the last. The intervals of the first and the last
window do not overlap: towards the end of the study the state seldom
stayed near one earlier state on consecutive occasions.

[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
summarizes the change in one number: the slope of the recurrence on each
diagonal against its distance from the main diagonal, multiplied by 1000
(Webber & Zbilut, 1994).

\
`state_trend`` ``<-`` `[`recurrence_trend`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)`(``state``)`\
`state_trend`\
`#>   unit actor                                                      members diagonals   TREND`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation        69 -313.22`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state_trend``)`

![](rqa-multivariate_files/figure-html/plot-md-trend-1.png)

`TREND` is -313.22. States up to about 20 occasions apart recur in 7 to
22% of the pairs and states more than 55 occasions apart in none, as in
a state that drifts away from where it began.

## Step 3. Recurrence network

[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
reads the plot as a network: occasions are nodes, and two occasions are
linked when their states recur (Marwan et al., 2009; Donner et al.,
2010).
[`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)
returns the measures of every occasion: `degree` is the number of its
links, `betweenness` the number of shortest paths between other
occasions that pass through it, and `closeness` the inverse of its mean
distance to the occasions it is connected with.

\
`state_network`` ``<-`` `[`recurrence_network`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)`(``state``)`\
`state_network`\
`#>   unit actor                                                      members nodes links density transitivity clustering path_length assortativity components`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation    78   266    0.09         0.63       0.45        3.21          0.53         14`

\
`occasions`` ``<-`` `[`recurrence_nodes`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)`(``state_network``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``occasions``, ``betweenness`` ``>`` ``220``)`\
`#>   unit actor                                                      members node degree local_clustering betweenness closeness`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation   13     19             0.62      225.35      0.44`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation   27     13             0.58      259.09      0.43`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation   48     10             0.38      318.44      0.40`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation   50     14             0.42      248.01      0.42`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation   56     15             0.36      230.55      0.39`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation   59      7             0.24      236.22      0.30`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation   68     13             0.40      390.72      0.44`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state_network``, measure ``=`` ``"betweenness"``)`

![](rqa-multivariate_files/figure-html/plot-md-betweenness-1.png)

The network has 266 links and 14 connected parts, of which 11 are single
occasions. The highest `betweenness` belongs to occasion 68, with
390.72. Its state recurs both with states of the early block and with
later ones, so the shortest paths between the two parts run through it.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state_network``, measure ``=`` ``"closeness"``)`

![](rqa-multivariate_files/figure-html/plot-md-closeness-1.png)

`closeness` is computed within the connected part of an occasion. The
values of 1 belong to small separate groups, whose members are all one
step apart, and the gaps to occasions without links. In the large part
the values lie between about 0.2 and 0.45.

## Step 4. Surrogate test of the multidimensional state

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
compares each measure with its values in surrogate series (Theiler et
al., 1992). With `method = "shuffle"` the occasions are put in random
order and the six ratings of an occasion stay together. The test
therefore concerns the order of the states in time and not the
association between the variables.

\
`state_null`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``state``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`state_tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``state_null``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``, ``"TT"``)``)`\
`state_tests`\
`#>   unit actor                                                      members measure observed surrogate_mean surrogate_sd    z surrogates     p p_adjusted`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation     DET    40.00          26.60         3.49 3.84        199 0.005      0.005`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation     LAM    48.85          27.11         5.82 3.73        199 0.005      0.005`\
`#>  Kenji Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation      TT     2.81           2.19         0.13 4.70        199 0.010      0.010`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state_null``, type ``=`` ``"measures"``)`

![](rqa-multivariate_files/figure-html/plot-md-surrogate-1.png)

`DET` of 40.00 compares with a mean of 26.60 over the shuffles, and
`LAM` of 48.85 with 27.11. Both have the smallest `p` that 199
surrogates allow, 0.005. The shuffle test responds to a change of level
as well as to repeated sequences, and this series has a change of level.

## Step 5. Joint recurrence

[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) gives
each variable its own radius, the smallest at which that variable
reaches the target rate (Romano et al., 2004). A pair of occasions
recurs jointly when it recurs in every variable. The functions for
several series of one team take one row per rating, so the six columns
are first stacked into one, with the variable as the actor and the
person as the team.

\
`ratings`` ``<-`` `[`reshape`](https://rdrr.io/r/stats/reshape.html)`(``person``, direction ``=`` ``"long"``, varying ``=`` ``variables``, v.names ``=`` ``"score"``,`\
`                   timevar ``=`` ``"variable"``, times ``=`` ``variables``, idvar ``=`` ``"occasion"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``ratings``, ``3``)`\
`#>               name occasion   variable    score`\
`#> 1.Motivation Kenji        1 Motivation 71.15385`\
`#> 2.Motivation Kenji        2 Motivation 63.46154`\
`#> 3.Motivation Kenji        3 Motivation 44.23077`

The three variables that fall during the study are analysed together, at
a target of 20% for each variable.

\
`falling`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``ratings``, ``variable`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"Enjoyment"``, ``"Efficacy"``, ``"Effort"``)``)`\
`together`` ``<-`` `[`joint`](https://pak.dynasite.org/DynRQA/reference/joint.md)`(``falling``, actor ``=`` ``"variable"``, value ``=`` ``"score"``, order ``=`` ``"occasion"``,`\
`                  team ``=`` ``"name"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``20``)`\
`together`\
`#>   unit  team                     members  n                  radii   RR   DET NRLINE maxL     L ENTR rENTR  LAM   TT maxV RATIO  DIV VENTR`\
`#>  Kenji Kenji Enjoyment, Efficacy, Effort 78 0.3485, 0.2653, 0.3230 2.96 43.33      1   78 78.00    0    NA 8.33 2.14    3 14.65 0.01  0.41`

[`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md)
lists the radius of each variable.

\
`own_radii`` ``<-`` `[`joint_radii`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md)`(``together``)`\
`own_radii`\
`#>   unit  variable radius scale target_rr`\
`#>  Kenji Enjoyment   0.35  1.00     20.00`\
`#>  Kenji  Efficacy   0.27  1.00     20.00`\
`#>  Kenji    Effort   0.32  1.00     20.00`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](rqa-multivariate_files/figure-html/plot-joint-1.png)

Each variable recurs in at least 20% of the pairs of occasions, and
2.96% of the pairs recur in all three. The main diagonal, on which every
occasion is compared with itself, accounts for 1.28 of these. The
remaining points are scattered, with some more in the early block; the
main diagonal is the only diagonal line (`NRLINE` is 1).

Joint recurrence asks for more than
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md): every
variable has to return on its own, while under one distance a close
return of some variables can make up for others.

## Step 6. Cross-recurrence of pairs of variables

[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) compares
every occasion of one series with every occasion of another (Zbilut et
al., 1998). With six variables it analyses 15 pairs. Each variable is
standardized on its own, so a recurrence marks an occasion of `x` and an
occasion of `y` at which the two variables are at a similar level in
relation to their own ratings. The vertical measures (`LAM`, `TT`,
`maxV`) describe runs of consecutive occasions of `y` that recur with
one occasion of `x`.

\
`pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``ratings``, actor ``=`` ``"variable"``, value ``=`` ``"score"``, order ``=`` ``"occasion"``,`\
`               team ``=`` ``"name"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``pairs``)``, n ``=`` ``15``)`\
`#>                             unit  team          x          y n_x n_y radius    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Kenji | Motivation ~ Enjoyment Kenji Motivation  Enjoyment  78  78   0.17 10.06 18.30     52    3 2.15 0.43  0.62 30.23 2.23    3  1.82 0.33  0.54`\
`#>     Kenji | Motivation ~ Anxiety Kenji Motivation    Anxiety  78  78   0.16 12.06 15.80     58    2 2.00    0    NA 80.93 6.60   19  1.31 0.50  1.81`\
`#>    Kenji | Motivation ~ Efficacy Kenji Motivation   Efficacy  78  78   0.15 10.09 20.20     59    3 2.10 0.33  0.47 38.11 2.44    4  2.00 0.33  0.79`\
`#>      Kenji | Motivation ~ Effort Kenji Motivation     Effort  78  78   0.20 10.06 21.57     61    3 2.16 0.45  0.64 30.07 2.42    4  2.14 0.33  0.83`\
`#>  Kenji | Motivation ~ Regulation Kenji Motivation Regulation  78  78   0.14 10.03 19.51     57    4 2.09 0.29  0.27 37.38 2.13    4  1.95 0.25  0.24`\
`#>      Kenji | Enjoyment ~ Anxiety Kenji  Enjoyment    Anxiety  78  78   0.22 10.04 11.29     33    4 2.09 0.27  0.25 69.39 5.37   23  1.12 0.25  1.51`\
`#>     Kenji | Enjoyment ~ Efficacy Kenji  Enjoyment   Efficacy  78  78   0.20 10.21 24.64     71    4 2.15 0.45  0.41 37.04 2.45    4  2.41 0.25  0.85`\
`#>       Kenji | Enjoyment ~ Effort Kenji  Enjoyment     Effort  78  78   0.18 10.17 24.88     69    4 2.23 0.55  0.50 29.24 2.29    4  2.45 0.25  0.66`\
`#>   Kenji | Enjoyment ~ Regulation Kenji  Enjoyment Regulation  78  78   0.18 10.03 20.16     59    3 2.08 0.29  0.42 28.69 2.13    4  2.01 0.33  0.35`\
`#>       Kenji | Anxiety ~ Efficacy Kenji    Anxiety   Efficacy  78  78   0.17 12.29 32.89    104    3 2.37 0.66  0.95 39.44 2.42    3  2.67 0.33  0.68`\
`#>         Kenji | Anxiety ~ Effort Kenji    Anxiety     Effort  78  78   0.17 10.62 15.48     50    2 2.00    0    NA 26.16 2.19    4  1.46 0.50  0.44`\
`#>     Kenji | Anxiety ~ Regulation Kenji    Anxiety Regulation  78  78   0.09 12.90 52.87    173    4 2.40 0.70  0.63 65.99 2.48    4  4.10 0.25  0.55`\
`#>        Kenji | Efficacy ~ Effort Kenji   Efficacy     Effort  78  78   0.19 10.31 22.97     65    4 2.22 0.56  0.51 28.23 2.19    4  2.23 0.25  0.51`\
`#>    Kenji | Efficacy ~ Regulation Kenji   Efficacy Regulation  78  78   0.15 10.03 25.08     70    3 2.19 0.48  0.69 32.62 2.21    4  2.50 0.33  0.48`\
`#>      Kenji | Effort ~ Regulation Kenji     Effort Regulation  78  78   0.18 10.01 21.84     64    3 2.08 0.27  0.40 37.27 2.18    4  2.18 0.33  0.44`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, type ``=`` ``"metrics"``, measure ``=`` ``"LAM"``)`

![](rqa-multivariate_files/figure-html/plot-cross-metrics-1.png)

`LAM` ranges from 26.16 to 80.93 over the 15 pairs. The three points at
the top are `Motivation`, `Enjoyment` and `Regulation`, each paired with
`Anxiety`.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"Kenji | Enjoyment ~ Anxiety"``, style ``=`` ``"structure"``)`

![](rqa-multivariate_files/figure-html/plot-cross-structure-1.png)

The plot of `Enjoyment` against `Anxiety` shows where the vertical lines
come from. `Anxiety` stayed at 100 for long runs of occasions, so
whenever `Enjoyment` was at the matching level, it recurs with the whole
run. The longest line covers 23 occasions. A high `LAM` here describes
the ceiling of one variable and not a relation between the two.

`style = "difference"` shows the value on the horizontal axis minus the
value on the vertical axis, blue where `x` is higher and red where it is
lower.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"Kenji | Efficacy ~ Effort"``, style ``=`` ``"difference"``)`

![](rqa-multivariate_files/figure-html/plot-cross-difference-1.png)

The plot of `Efficacy` against `Effort` falls into four parts. In the
upper left early `Efficacy` is compared with late `Effort` and is mostly
higher, and in the lower right late `Efficacy` is compared with early
`Effort` and is mostly lower. The horizontal border lies at occasion 35,
where `Effort` fell. The vertical border lies a few occasions later,
near occasion 43, so `Efficacy` reached its low level after `Effort`
did.

## Step 7. Anisotropy

[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
compares the horizontal and the vertical lines of each cross-recurrence
plot (Cox et al., 2016). Each column is a ratio from -1 to 1 for one
property of the lines: the recurrent points on them
(`points_anisotropy`), laminarity, the mean length (`TT`), the longest
line (`maxV`) and the entropy of the lengths (`VENTR`). A ratio is 0
when the two directions are equal, negative when the vertical lines
dominate (`y` stays while `x` passes) and positive when the horizontal
lines do.

\
`line_balance`` ``<-`` `[`anisotropy`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)`(``pairs``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``line_balance``, n ``=`` ``15``)`\
`#>                             unit  team          x          y points_anisotropy LAM_anisotropy TT_anisotropy maxV_anisotropy VENTR_anisotropy`\
`#>   Kenji | Motivation ~ Enjoyment Kenji Motivation  Enjoyment             -0.14          -0.14         -0.04               0            -0.50`\
`#>     Kenji | Motivation ~ Anxiety Kenji Motivation    Anxiety             -0.65          -0.65         -0.53           -0.81            -1.00`\
`#>    Kenji | Motivation ~ Efficacy Kenji Motivation   Efficacy             -0.29          -0.29         -0.09           -0.14            -0.61`\
`#>      Kenji | Motivation ~ Effort Kenji Motivation     Effort             -0.14          -0.14         -0.05           -0.14            -0.29`\
`#>  Kenji | Motivation ~ Regulation Kenji Motivation Regulation             -0.38          -0.38         -0.02           -0.14            -0.03`\
`#>      Kenji | Enjoyment ~ Anxiety Kenji  Enjoyment    Anxiety             -0.67          -0.67         -0.43           -0.77            -0.60`\
`#>     Kenji | Enjoyment ~ Efficacy Kenji  Enjoyment   Efficacy             -0.14          -0.14         -0.04           -0.14            -0.19`\
`#>       Kenji | Enjoyment ~ Effort Kenji  Enjoyment     Effort              0.03           0.03         -0.02           -0.14            -0.13`\
`#>   Kenji | Enjoyment ~ Regulation Kenji  Enjoyment Regulation             -0.03          -0.03          0.01           -0.14             0.16`\
`#>       Kenji | Anxiety ~ Efficacy Kenji    Anxiety   Efficacy              0.35           0.35          0.44            0.73             0.45`\
`#>         Kenji | Anxiety ~ Effort Kenji    Anxiety     Effort              0.46           0.46          0.45            0.70             0.62`\
`#>     Kenji | Anxiety ~ Regulation Kenji    Anxiety Regulation              0.12           0.12          0.46            0.65             0.53`\
`#>        Kenji | Efficacy ~ Effort Kenji   Efficacy     Effort              0.19           0.19          0.06               0             0.25`\
`#>    Kenji | Efficacy ~ Regulation Kenji   Efficacy Regulation              0.04           0.04          0.09               0             0.34`\
`#>      Kenji | Effort ~ Regulation Kenji     Effort Regulation             -0.17          -0.17          0.01               0             0.12`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``line_balance``)`

![](rqa-multivariate_files/figure-html/plot-anisotropy-1.png)

`LAM_anisotropy` is most negative for `Enjoyment` and `Anxiety`, at
-0.67, and most positive for `Anxiety` and `Effort`, at 0.46. In every
pair with `Anxiety` the longer runs are those of `Anxiety`: the ratio is
negative where it is `y` and positive where it is `x`. The mean length
of the lines (`TT`) separates these five pairs from the others more
sharply. Their ratios are at least 0.43 in absolute value, and that of
no other pair exceeds 0.09.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``line_balance``, measure ``=`` ``"TT"``, top ``=`` ``8``)`

![](rqa-multivariate_files/figure-html/plot-anisotropy-tt-1.png)

## Step 8. Diagonal recurrence profile

Each diagonal of a cross-recurrence plot is one lag between the two
series.
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
measures how often the second variable of a pair is, `k` occasions
later, at the level the first was at, for every `k` up to `max_lag` in
both directions (Richardson & Dale, 2005; Wallot & Leonardi, 2018). The
column `peak_excess` is the largest recurrence above the rate of the
whole plot, in percentage points, at the lag in `peak_lag`. The test
shifts one series against the other, which keeps both series and breaks
their alignment, and `p_adjusted` corrects `p` over the 15 pairs with
the Benjamini-Hochberg method.

\
`profiles`` ``<-`` `[`diagonal_profile`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)`(``ratings``, actor ``=`` ``"variable"``, value ``=`` ``"score"``,`\
`                             order ``=`` ``"occasion"``, team ``=`` ``"name"``, normalize ``=`` ``"zscore"``,`\
`                             target_rr ``=`` ``10``, max_lag ``=`` ``7``, iter ``=`` ``199``, seed ``=`` ``1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``profiles``)``, n ``=`` ``15``)`\
`#>                             unit  team          x          y peak_lag peak_excess     leader surrogates        p p_adjusted`\
`#>   Kenji | Motivation ~ Enjoyment Kenji Motivation  Enjoyment        1        4.23 Motivation         63 0.828125 1.00000000`\
`#>     Kenji | Motivation ~ Anxiety Kenji Motivation    Anxiety       -7        3.43    Anxiety         63 0.609375 0.83096591`\
`#>    Kenji | Motivation ~ Efficacy Kenji Motivation   Efficacy       -7       -0.23       none         63 1.000000 1.00000000`\
`#>      Kenji | Motivation ~ Effort Kenji Motivation     Effort       -7        1.21     Effort         63 1.000000 1.00000000`\
`#>  Kenji | Motivation ~ Regulation Kenji Motivation Regulation       -6        2.47 Regulation         63 1.000000 1.00000000`\
`#>      Kenji | Enjoyment ~ Anxiety Kenji  Enjoyment    Anxiety        0       10.47       none         63 0.015625 0.03348214`\
`#>     Kenji | Enjoyment ~ Efficacy Kenji  Enjoyment   Efficacy        5       13.08  Enjoyment         63 0.015625 0.03348214`\
`#>       Kenji | Enjoyment ~ Effort Kenji  Enjoyment     Effort        1       13.20  Enjoyment         63 0.015625 0.03348214`\
`#>   Kenji | Enjoyment ~ Regulation Kenji  Enjoyment Regulation       -4       10.24 Regulation         63 0.015625 0.03348214`\
`#>       Kenji | Anxiety ~ Efficacy Kenji    Anxiety   Efficacy       -5       13.73   Efficacy         63 0.031250 0.05859375`\
`#>         Kenji | Anxiety ~ Effort Kenji    Anxiety     Effort       -2        7.80     Effort         63 0.218750 0.36458333`\
`#>     Kenji | Anxiety ~ Regulation Kenji    Anxiety Regulation       -7        4.00 Regulation         63 0.531250 0.79687500`\
`#>        Kenji | Efficacy ~ Effort Kenji   Efficacy     Effort       -4       12.67     Effort         63 0.015625 0.03348214`\
`#>    Kenji | Efficacy ~ Regulation Kenji   Efficacy Regulation       -5       13.26 Regulation         63 0.015625 0.03348214`\
`#>      Kenji | Effort ~ Regulation Kenji     Effort Regulation        5       11.91     Effort         63 0.015625 0.03348214`

Every pair has a peak, since one of the 15 lags is always the highest. 7
of the 15 pairs have an adjusted `p` below 0.05. A series of 78
occasions allows only 63 shifts longer than the largest lag, so the
smallest possible `p` is 0.0156, and all 7 pairs have it. The
`peak_excess` of `Enjoyment` and `Effort`, 13.20 at lag 1, is one of
them.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``profiles``, unit ``=`` ``"Kenji | Enjoyment ~ Effort"``)`

![](rqa-multivariate_files/figure-html/plot-profile-1.png)

[`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) returns
the whole profile behind a peak, with one row per lag. The column
`recurrence` is the percentage of cells on that diagonal that recur,
`chance` is the recurrence rate of the whole plot and `excess` is their
difference. A positive lag means that `y` comes later than `x`.

\
`by_lag`` ``<-`` `[`lags`](https://pak.dynasite.org/DynRQA/reference/lags.md)`(``profiles``, unit ``=`` ``"Kenji | Enjoyment ~ Effort"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``by_lag``, n ``=`` ``15``)`\
`#>                        unit  team         x      y lag recurrence chance excess`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort  -7      18.31  10.17   8.14`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort  -6      15.28  10.17   5.10`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort  -5      16.44  10.17   6.26`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort  -4      10.81  10.17   0.64`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort  -3      18.67  10.17   8.49`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort  -2      17.11  10.17   6.93`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort  -1      12.99  10.17   2.81`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   0      21.79  10.17  11.62`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   1      23.38  10.17  13.20`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   2      17.11  10.17   6.93`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   3      12.00  10.17   1.83`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   4      16.22  10.17   6.04`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   5      23.29  10.17  13.11`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   6       8.33  10.17  -1.84`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort   7       8.45  10.17  -1.72`

The profile has no single clear peak. It is 13.20 points above chance at
lag 1, 13.11 at lag 5 and 11.62 at lag 0, and `excess` is positive at 13
of the 15 lags. Recurrence above chance over a wide range of lags is
what two series produce when their level changes at the same time, and
both variables fall during the study. The profile therefore supports a
shared course over the study and does not establish that `Enjoyment`
leads `Effort` by one occasion.

## Step 9. Windowed diagonal recurrence profile

[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
computes the same profile inside windows of `window` consecutive
occasions, moved forward by `step` (Coco & Dale, 2014). The radius is
found once for the whole pair and used in every window. The result has
one row per pair, window and lag.

\
`moving`` ``<-`` `[`window_profile`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)`(``ratings``, actor ``=`` ``"variable"``, value ``=`` ``"score"``,`\
`                         order ``=`` ``"occasion"``, team ``=`` ``"name"``, normalize ``=`` ``"zscore"``,`\
`                         target_rr ``=`` ``10``, window ``=`` ``26``, step ``=`` ``13``, max_lag ``=`` ``3``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``moving``, ``unit`` ``==`` ``"Kenji | Enjoyment ~ Effort"`` ``&`` ``lag`` ``==`` ``1``)`\
`#>                        unit  team         x      y window start end lag recurrence`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort      1     1  26   1      16.00`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort      2    14  39   1      16.00`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort      3    27  52   1      36.00`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort      4    40  65   1      32.00`\
`#>  Kenji | Enjoyment ~ Effort Kenji Enjoyment Effort      5    66  78   1       8.33`

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
recurrence of one pair in every window and at every lag, with the lag of
the highest recurrence of each window outlined.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moving``, unit ``=`` ``"Kenji | Enjoyment ~ Effort"``)`

![](rqa-multivariate_files/figure-html/plot-window-profile-1.png)

The highest recurrence lies at lag -2 in the first two windows, in the
first of them tied with lag 2, at lag 1 in the next two and at lag 0 in
the last, so the order of the two variables is not stable over the
study. The last window holds only the 13 occasions that remain after the
last full one, and a cell in it rests on few pairs of occasions.

## Step 10. Synchrony network

[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
builds a directed network from the profiles. The `weight` of the edge
from one variable to another is the largest excess recurrence over the
lags 1 to `max_lag`: how much more often than chance the second is,
within five occasions, at the level the first was at. The edge from a
variable to itself is kept; it is the same quantity for the variable and
its own earlier levels. Each edge is tested with shifted series, and
`p_adjusted` corrects `p` over the 36 edges. An edge describes timing
and does not establish that one variable influences the other.

\
`scale_network`` ``<-`` `[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``ratings``, actor ``=`` ``"variable"``, value ``=`` ``"score"``,`\
`                              order ``=`` ``"occasion"``, team ``=`` ``"name"``,`\
`                              normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``, max_lag ``=`` ``5``,`\
`                              iter ``=`` ``199``, seed ``=`` ``1``)`\
`scale_network`\
`#>   team       from         to weight lag recurrence chance surrogates          p p_adjusted`\
`#>  Kenji Motivation Motivation   6.59   3      20.00  13.41        199 0.30500000 0.49909091`\
`#>  Kenji Motivation  Enjoyment   4.23   1      14.29  10.06         67 0.41176471 0.61764706`\
`#>  Kenji Motivation    Anxiety   2.80   4      14.86  12.06         67 0.45588235 0.63122172`\
`#>  Kenji Motivation   Efficacy  -0.50   5       9.59  10.09         67 0.98529412 0.98529412`\
`#>  Kenji Motivation     Effort  -0.97   1       9.09  10.06         67 0.95588235 0.98529412`\
`#>  Kenji Motivation Regulation   2.14   4      12.16  10.03         67 0.77941176 0.90512334`\
`#>  Kenji  Enjoyment Motivation   2.93   1      12.99  10.06         67 0.75000000 0.90000000`\
`#>  Kenji  Enjoyment  Enjoyment   8.61   3      21.33  12.72        199 0.08500000 0.21176471`\
`#>  Kenji  Enjoyment    Anxiety   4.24   1      14.29  10.04         67 0.26470588 0.45378151`\
`#>  Kenji  Enjoyment   Efficacy  13.08   5      23.29  10.21         67 0.01470588 0.05294118`\
`#> # ... 26 more rows: summary() returns them all.`

The largest weight between two variables is 13.73, from `Efficacy` to
`Anxiety` at lag 5. 10 of the 36 edges have a `p` below 0.05 before the
correction and 0 after it; the smallest adjusted value is 0.0529. The
network has no supported edge at the usual level, and the weights below
are descriptive.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``scale_network``, type ``=`` ``"heatmap"``)`

![](rqa-multivariate_files/figure-html/plot-heatmap-1.png)

The rows are the leading variables. The weights between `Motivation` and
another variable are the smallest, from -0.97 to 4.23. Those between
`Efficacy` and one of the other four variables lie between 9.45 and
13.73.

The network view draws the same weights as arrows. It needs the cograph
package.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``scale_network``)`

![](rqa-multivariate_files/figure-html/plot-sync-1.png)

All arrows are faded because no edge passes the corrected test. The ring
around each variable is its own recurrence rate, which
[`summary()`](https://rdrr.io/r/base/summary.html) returns with
`table = "nodes"`.

\
`members`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``scale_network``, table ``=`` ``"nodes"``)`\
`members`\
`#>   team     member  n    RR`\
`#>  Kenji Motivation 78 13.41`\
`#>  Kenji  Enjoyment 78 12.72`\
`#>  Kenji    Anxiety 78 41.95`\
`#>  Kenji   Efficacy 78 15.19`\
`#>  Kenji     Effort 78 12.89`\
`#>  Kenji Regulation 78 11.83`

`Anxiety` recurs in 41.95% of the pairs of occasions, far above the
target of 10%, because the equal ratings of 100 recur at any radius.

[`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md)
returns the network as a `cograph_network`: the matrix of weights, a
table of members and a table of edges with the lag and the test.

\
[`team_network`](https://pak.dynasite.org/DynRQA/reference/team_network.md)`(``scale_network``)`\
`#>        from         to weight lag recurrence chance surrogates          p p_adjusted`\
`#>  Motivation Motivation   6.59   3      20.00  13.41        199 0.30500000 0.49909091`\
`#>  Motivation  Enjoyment   4.23   1      14.29  10.06         67 0.41176471 0.61764706`\
`#>  Motivation    Anxiety   2.80   4      14.86  12.06         67 0.45588235 0.63122172`\
`#>  Motivation   Efficacy  -0.50   5       9.59  10.09         67 0.98529412 0.98529412`\
`#>  Motivation     Effort  -0.97   1       9.09  10.06         67 0.95588235 0.98529412`\
`#>  Motivation Regulation   2.14   4      12.16  10.03         67 0.77941176 0.90512334`\
`#>   Enjoyment Motivation   2.93   1      12.99  10.06         67 0.75000000 0.90000000`\
`#>   Enjoyment  Enjoyment   8.61   3      21.33  12.72        199 0.08500000 0.21176471`\
`#>   Enjoyment    Anxiety   4.24   1      14.29  10.04         67 0.26470588 0.45378151`\
`#>   Enjoyment   Efficacy  13.08   5      23.29  10.21         67 0.01470588 0.05294118`\
`` #> # ... 26 more rows: the element `edges` returns them all. ``

## Step 11. Surrogate test of the pairs

For a [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md)
result,
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
with `method = "shift"` shifts one series against the other. Each series
keeps its own order, and the alignment between the two is broken.

\
`pair_null`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``pairs``, method ``=`` ``"shift"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`pair_tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``pair_null``, measures ``=`` ``"DET"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``pair_tests``, n ``=`` ``15``)`\
`#>                             unit  team          x          y measure observed surrogate_mean surrogate_sd     z surrogates         p p_adjusted`\
`#>   Kenji | Motivation ~ Enjoyment Kenji Motivation  Enjoyment     DET    18.30          18.73         0.30 -1.43         77 0.1923077          1`\
`#>     Kenji | Motivation ~ Anxiety Kenji Motivation    Anxiety     DET    15.80          15.60         0.16  1.28         77 0.3717949          1`\
`#>    Kenji | Motivation ~ Efficacy Kenji Motivation   Efficacy     DET    20.20          19.95         0.34  0.73         77 0.6794872          1`\
`#>      Kenji | Motivation ~ Effort Kenji Motivation     Effort     DET    21.57          21.31         0.34  0.77         77 0.7179487          1`\
`#>  Kenji | Motivation ~ Regulation Kenji Motivation Regulation     DET    19.51          19.59         0.31 -0.28         77 0.9871795          1`\
`#>      Kenji | Enjoyment ~ Anxiety Kenji  Enjoyment    Anxiety     DET    11.29          11.15         0.26  0.53         77 0.9871795          1`\
`#>     Kenji | Enjoyment ~ Efficacy Kenji  Enjoyment   Efficacy     DET    24.64          24.66         0.36 -0.07         77 1.0000000          1`\
`#>       Kenji | Enjoyment ~ Effort Kenji  Enjoyment     Effort     DET    24.88          24.59         0.31  0.95         77 0.5769231          1`\
`#>   Kenji | Enjoyment ~ Regulation Kenji  Enjoyment Regulation     DET    20.16          19.91         0.35  0.71         77 0.6794872          1`\
`#>       Kenji | Anxiety ~ Efficacy Kenji    Anxiety   Efficacy     DET    32.89          32.53         1.53  0.24         77 0.7948718          1`\
`#>         Kenji | Anxiety ~ Effort Kenji    Anxiety     Effort     DET    15.48          15.28         1.38  0.15         77 0.8846154          1`\
`#>     Kenji | Anxiety ~ Regulation Kenji    Anxiety Regulation     DET    52.87          52.55         2.13  0.15         77 1.0000000          1`\
`#>        Kenji | Efficacy ~ Effort Kenji   Efficacy     Effort     DET    22.97          22.70         0.36  0.74         77 0.6923077          1`\
`#>    Kenji | Efficacy ~ Regulation Kenji   Efficacy Regulation     DET    25.08          24.78         0.38  0.78         77 0.7051282          1`\
`#>      Kenji | Effort ~ Regulation Kenji     Effort Regulation     DET    21.84          21.57         0.40  0.68         77 0.7435897          1`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pair_null``, unit ``=`` ``"Kenji | Efficacy ~ Effort"``, measure ``=`` ``"DET"``)`

![](rqa-multivariate_files/figure-html/plot-cross-surrogate-1.png)

The observed `DET` of every pair lies close to the mean of its shifted
series, and the smallest `p` is 0.192. `DET` of a cross-recurrence plot
counts diagonal lines at every lag, and a shift moves the lines to other
lags, so `DET` changes little. The profile of Step 8 is the test that
concerns the lag.

## Step 12. Comparison across persons

The call of Step 1 fits every learner of the data when it is given all
of them, each with their own radius.

\
`everyone`` ``<-`` `[`md`](https://pak.dynasite.org/DynRQA/reference/md.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``variables``, order ``=`` ``"occasion"``,`\
`               normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
`everyone`\
`#>    unit  actor                                                      members  n radius    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>   Amara  Amara Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 79   1.95 10.01 33.44     61   79 3.43 0.54  0.39 28.00 2.19    8  3.34 0.01  0.42`\
`#>   Aroha  Aroha Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 79   1.73 10.01 38.24     73   79 3.27 0.64  0.46 40.32 2.31    4  3.82 0.01  0.70`\
`#>  Dmitri Dmitri Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 79   1.58 10.01 25.44     35   79 4.54 0.82  0.59 30.88 2.64    8  2.54 0.01  1.06`\
`#>   Kenji  Kenji Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 78   1.57 10.03 40.00     73   78 3.34 0.76  0.47 48.85 2.81    7  3.99 0.01  1.18`\
`#>    Kofi   Kofi Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 78   1.57 10.03 42.62     83   78 3.13 0.63  0.45 44.43 2.51    5  4.25 0.01  0.94`\
`#>   Leila  Leila Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 78   1.76 10.03 27.54     43   78 3.91 0.51  0.47 36.39 2.41    5  2.75 0.01  0.80`\
`#>  Nayeli Nayeli Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 79   1.73 10.03 45.05     76   45 3.71 1.28  0.66 53.99 2.96   11  4.49 0.02  1.23`\
`#>   Priya  Priya Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 78   1.56 10.01 33.33     62   39 3.27 0.48  0.35 51.40 2.45    5  3.33 0.03  0.84`\
`#>    Sven   Sven Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 78   1.73 10.03 36.07     57   78 3.86 0.98  0.55 43.77 2.87   10  3.60 0.01  1.12`\
`#>   Tariq  Tariq Motivation, Enjoyment, Anxiety, Efficacy, Effort, Regulation 79   0.27 10.01 43.36     81   79 3.35 0.84  0.52 48.16 2.69    8  4.33 0.01  1.07`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(`[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``everyone``, window ``=`` ``30``, step ``=`` ``6``)``, measure ``=`` ``"RR"``,`\
`     unit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Kenji"``, ``"Tariq"``, ``"Nayeli"``, ``"Amara"``)``)`

![](rqa-multivariate_files/figure-html/plot-everyone-1.png)

`DET` ranges from 25.44 to 45.05 over the ten learners, and Kenji has
the 4th highest value. The plot shows four learners whose states
followed different courses. `RR` of Kenji falls from 29.33 in the first
window to 10.00 in the last. That of Tariq rises from 3.78 to 20.67 and
that of Nayeli from 6.67 to 29.33, and that of Amara stays between 9.11
and 18.89.

[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) with
several columns in `value` compares the states of two persons (Wallot,
2019). Here no team is named, so all 45 pairs of learners are analysed.

\
`person_pairs`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``variables``,`\
`                      order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`

\
[`subset`](https://rdrr.io/r/base/subset.html)`(`[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``person_pairs``, ``"measures"``)``, ``x`` ``==`` ``"Kenji"`` ``|`` ``y`` ``==`` ``"Kenji"``,`\
`       select ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``unit``, ``radius``, ``RR``, ``DET``, ``maxL``, ``LAM``, ``TT``, ``maxV``)``)`\
`#>            unit radius    RR   DET maxL   LAM   TT maxV`\
`#>   Amara ~ Kenji   1.94 10.01 18.48    3 47.33 2.75    6`\
`#>   Aroha ~ Kenji   1.77 10.01 18.48    4 45.06 2.70    6`\
`#>  Dmitri ~ Kenji   1.87 10.01 18.64    3 47.81 2.76    8`\
`#>    Kenji ~ Kofi   1.88 10.01 23.81    3 43.02 2.59   17`\
`#>   Kenji ~ Leila   1.94 10.01 16.58    3 30.71 2.43    7`\
`#>  Kenji ~ Nayeli   2.01 10.01 20.42    4 38.90 2.73   12`\
`#>   Kenji ~ Priya   1.81 10.01 37.27    5 57.14 2.56    5`\
`#>    Kenji ~ Sven   1.98 10.01 22.00    5 36.12 2.89    7`\
`#>   Kenji ~ Tariq   1.66 10.01 11.35    3 70.83 5.83   25`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``person_pairs``, unit ``=`` ``"Kenji ~ Priya"``, style ``=`` ``"structure"``)`

![](rqa-multivariate_files/figure-html/plot-persons-1.png)

Among the pairs with Kenji, `DET` is highest with Priya, at 37.27, and
the longest run of states the two went through in the same order has 5
occasions. More than half of the recurrences join the first 34 occasions
of Kenji with the occasions of Priya after about 45: the state that
Kenji left is similar, in relation to the ratings of each, to the one
Priya arrived at. The occasions are numbered within each person and
carry no date, so a recurrence states that the two were in a similar
state in relation to their own ratings, and not that they were so at the
same time.

## Reference

The calls below list other tables, views and settings available for
these objects. Each comment states what the call returns.

\
`# Tables`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``profiles``)``                                ``# the peak and its test for all 15 pairs`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``scale_network``)``                           ``# all 36 edges`\
[`white_lines`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)`(``state``)``                               ``# times between recurrences of the state`\
[`lacunarity`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)`(``state``)``                                ``# unevenness of the plot of the state`\
[`bootstrapped`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)`(``state``, seed ``=`` ``1``)``                    ``# intervals of LAM and TT; warns that the main diagonal dominates DET and L`\
\
`# Plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``state``)``                                      ``# the recurrence plot of the state`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pairs``, unit ``=`` ``"Kenji | Efficacy ~ Effort"``)``  ``# another pair`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``profiles``, unit ``=`` ``"Kenji | Efficacy ~ Effort"``)``   ``# its profile`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``line_balance``, measure ``=`` ``"maxV"``)``             ``# anisotropy of the longest line`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``pair_null``, type ``=`` ``"measures"``, unit ``=`` ``"Kenji | Efficacy ~ Effort"``)``   ``# every measure of one pair`\
\
`# Other settings`\
[`md`](https://pak.dynasite.org/DynRQA/reference/md.md)`(``person``, actor ``=`` ``"name"``, value ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Enjoyment"``, ``"Effort"``)``, order ``=`` ``"occasion"``,`\
`   normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)``                    ``# two variables as one state`\
[`joint`](https://pak.dynasite.org/DynRQA/reference/joint.md)`(``ratings``, actor ``=`` ``"variable"``, value ``=`` ``"score"``, order ``=`` ``"occasion"``,`\
`      team ``=`` ``"name"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``25``)``  ``# all six, at a higher rate`\
[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``state``, target_rr ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``10``, ``15``)``)``                     ``# other target rates`

## Assumptions

- Each variable is standardized with one mean and one standard
  deviation, which suits a series with a stable level. The level of
  three variables changed during the study.
- The measures depend on the target rate and the minimum line length of
  two.
- `Anxiety` stayed at its maximum on most occasions, so its recurrences
  describe a ceiling of the scale.
- Time is counted in occasions, and the interval between two occasions
  is not known.
- The shuffle surrogates keep the ratings of an occasion together and
  concern order in time. The shift surrogates concern the alignment of
  two variables. Neither tells a change of level from another form of
  dependence.
- An edge of the network describes timing, not influence, and the
  analysis describes one person.

## References

Coco, M. I., & Dale, R. (2014). Cross-recurrence quantification analysis
of categorical and continuous time series: An R package. *Frontiers in
Psychology, 5*, 510.

Cox, R. F. A., van der Steen, S., Guevara, M., de Jonge-Hoekstra, L., &
van Dijk, M. (2016). Chromatic and anisotropic cross-recurrence
quantification analysis of interpersonal behavior. In C. L. Webber, C.
Ioana, & N. Marwan (Eds.), *Recurrence plots and their quantifications:
Expanding horizons* (pp. 209-225). Springer.

Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
Recurrence networks: A novel paradigm for nonlinear time series
analysis. *New Journal of Physics, 12*(3), 033025.

Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
Complex network approach for recurrence analysis of time series.
*Physics Letters A, 373*(46), 4246-4254.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Richardson, D. C., & Dale, R. (2005). Looking to understand: The
coupling between speakers’ and listeners’ eye movements and its
relationship to discourse comprehension. *Cognitive Science, 29*(6),
1045-1060.

Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004).
Multivariate recurrence plots. *Physics Letters A, 330*(3-4), 214-223.

Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
bounds of recurrence-based complexity measures. *Physics Letters A,
373*(26), 2245-2250.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.

Wallot, S. (2019). Multidimensional cross-recurrence quantification
analysis (MdCRQA): a method for quantifying correlation between
multivariate time-series. *Multivariate Behavioral Research, 54*(2),
173-191.

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.

Wallot, S., Roepstorff, A., & Mønster, D. (2016). Multidimensional
recurrence quantification analysis (MdRQA) for the analysis of
multidimensional time-series: A software implementation in MATLAB and
its application to group-level data in joint action. *Frontiers in
Psychology, 7*, 1835.

Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.

Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification
analysis of nonlinear dynamical systems. In M. A. Riley & G. C. Van
Orden (Eds.), *Tutorials in contemporary nonlinear methods for the
behavioral sciences* (pp. 26-94). National Science Foundation.

Zbilut, J. P., Giuliani, A., & Webber, C. L. (1998). Detecting
deterministic signals in exceptionally noisy environments using
cross-recurrence quantification. *Physics Letters A, 246*(1-2), 122-128.
