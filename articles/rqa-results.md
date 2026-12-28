# Result objects and tables in recurrence quantification analysis

The functions of DynRQA that run an analysis return an object. Printing
the object shows its main table,
[`summary()`](https://rdrr.io/r/base/summary.html) returns that table as
a data frame, [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
draws the result, and
[`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
returns any of the tables the object holds by its name.

This page shows the tables of each kind of result while it analyses ten
learners at once. The series are the motivation ratings of the learners,
and one learner, Tariq, is followed through every step, because the
ratings of Tariq change from wide swings to a narrow band within the
study. The methods are explained at more length in the univariate and
multivariate pages.

## Data

`regulation_diary` is included in the package. It holds experience
sampling data: ten learners, listed under pseudonyms, rated six
variables on 78 or 79 occasions, each from 0 to 100.

- **Person:** `name`. Each person gives one series.
- **Order:** `occasion` numbers the occasions of a person.
- **Value:** `Motivation`. Step 9 uses the other variables as well.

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

The motivation of Tariq has a mean of 37.01 and a standard deviation of
33.55 over the first 29 occasions, and of 5.15 and 6.71 over the last
50.

## Step 1. Tables of a fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) analyses
every person of the data as one series (Marwan et al., 2007). Each
series is standardized with its own mean and standard deviation
(`normalize = "zscore"`), and `target_rr` gives each the smallest radius
at which at least 10% of the pairs of occasions recur.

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

The table has one row per person.
[`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
returns the same table as a data frame, and with `what = "all"` every
table of the object, so [`names()`](https://rdrr.io/r/base/names.html)
lists what there is.

\
[`names`](https://rdrr.io/r/base/names.html)`(`[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``fit``, what ``=`` ``"all"``)``)`\
`#> [1] "measures" "lines"`

\
`measures`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``fit``, what ``=`` ``"measures"``, digits ``=`` ``4``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`subset`](https://rdrr.io/r/base/subset.html)`(``measures``, ``unit`` ``==`` ``"Tariq"``, select ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``unit``, ``n``, ``radius``, ``RR``, ``DET``, ``LAM``, ``TT``)``)``,`\
`      digits ``=`` ``4``)`\
`#>   unit  n radius      RR     DET     LAM     TT`\
`#>  Tariq 79 0.0471 20.7178 57.4633 57.6179 2.7799`

`digits =` sets the number of decimals. A radius of 0.0471 standard
deviations is the smallest of the ten; those of the others lie between
0.09 and 0.19. The recurrence rate of Tariq, 20.72, is twice the target,
because the ratings take few distinct values and many pairs become
recurrent at the same radius.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"metrics"``, measure ``=`` ``"LAM"``)`

![](rqa-results_files/figure-html/plot-metrics-1.png)

`LAM`, the percentage of recurrent points on vertical lines, is 57.62
for Tariq and between 23.16 and 42.71 for the others. The point at the
top of the plot is Tariq.

The second table, `lines`, holds the number of lines of each length. A
table of the object can be asked for one person with `unit =`.

\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``fit``, what ``=`` ``"lines"``, unit ``=`` ``"Tariq"``)`\
`#>   unit     type length count counted`\
`#>  Tariq diagonal      1   550   FALSE`\
`#>  Tariq diagonal      2   182    TRUE`\
`#>  Tariq diagonal      3    60    TRUE`\
`#>  Tariq diagonal      4    10    TRUE`\
`#>  Tariq diagonal      5     6    TRUE`\
`#>  Tariq diagonal      6     6    TRUE`\
`#>  Tariq diagonal      7     2    TRUE`\
`#>  Tariq diagonal     79     1    TRUE`\
`#>  Tariq vertical      1   548   FALSE`\
`#>  Tariq vertical      2   153    TRUE`\
`#>  Tariq vertical      3    48    TRUE`\
`#>  Tariq vertical      4    49    TRUE`\
`#>  Tariq vertical      5     9    TRUE`\
`#>  Tariq vertical      6     9    TRUE`

One diagonal line has 79 points. This is the main diagonal, on which
every occasion is compared with itself. The other lines have at most
seven points, seven occasions whose ratings recur elsewhere in the same
order.

## Step 2. Styles of the recurrence plot

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a fit draws
the recurrence plot of one person. The default, `style = "clean"`, shows
the recurrent points alone.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``)`

![](rqa-results_files/figure-html/plot-clean-1.png)

With `style = "sequence"` the series is drawn along both axes.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"sequence"``)`

![](rqa-results_files/figure-html/plot-sequence-1.png)

The occasions after about 30 recur densely with each other. Of the
earlier ones only a few recur with them, such as occasions 17 and 26,
whose ratings were already low. The series along the axes shows why:
large swings at first, and values near the bottom of the scale
afterwards, with one peak at occasion 54, which leaves a white line
across the dense block.

`style = "difference"` shows the rating on the horizontal axis minus the
rating on the vertical axis. `scale = "linear"` places the colour steps
at equal differences, and `colors` replaces the palette, from the lowest
to the highest value.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"difference"``, scale ``=`` ``"linear"``,`\
`     colors ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"#D55E00"``, ``"#FFFFFF"``, ``"#0072B2"``)``)`

![](rqa-results_files/figure-html/plot-difference-1.png)

The blue columns on the left are early occasions with higher ratings
than most others. Between occasions after 30 the difference stays within
the middle step, which is white, except at occasion 54.

## Step 3. Tables of the radius

[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md)
returns the radius of each person as `radii` and the recurrence rate at
every radius as `curve`.

\
`chosen_radius`` ``<-`` `[`radius`](https://pak.dynasite.org/DynRQA/reference/radius.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                        order ``=`` ``"occasion"``, target ``=`` ``10``, normalize ``=`` ``"zscore"``)`\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``chosen_radius``)`\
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

\
`curve`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``chosen_radius``, what ``=`` ``"curve"``, unit ``=`` ``"Tariq"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``curve``, ``4``)`\
`#>   unit radius recurrent   cells    rr`\
`#>  Tariq      0       467 6241.00  7.48`\
`#>  Tariq   0.05      1293 6241.00 20.72`\
`#>  Tariq   0.09      2009 6241.00 32.19`\
`#>  Tariq   0.14      2589 6241.00 41.48`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``chosen_radius``, unit ``=`` ``"Tariq"``)`

![](rqa-results_files/figure-html/plot-radius-1.png)

At a radius of 0, where only equal ratings recur, 7.48% of the pairs of
Tariq recur already, and the next possible radius gives 20.72%. No
radius lies between the two, so the target of 10% cannot be met more
closely. The curve reaches 70.71% at a radius of 0.75 and rises slowly
after it: most ratings lie close together, and a few lie far away.

## Step 4. Tables of the delay and the dimension

[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) finds
the lag at which the average mutual information first stops decreasing
(Fraser & Swinney, 1986). Its tables are `delays` and `curve`.

\
`delays`` ``<-`` `[`delay`](https://pak.dynasite.org/DynRQA/reference/delay.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``, order ``=`` ``"occasion"``)`\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``delays``)`\
`#>    unit  actor delay  ami`\
`#>   Amara  Amara     3 0.67`\
`#>   Aroha  Aroha     3 0.57`\
`#>  Dmitri Dmitri     2 0.57`\
`#>   Kenji  Kenji     1 0.60`\
`#>    Kofi   Kofi     1 0.77`\
`#>   Leila  Leila     1 0.88`\
`#>  Nayeli Nayeli     1 0.97`\
`#>   Priya  Priya     2 0.68`\
`#>    Sven   Sven     1 0.94`\
`#>   Tariq  Tariq     2 0.65`

\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``delays``, what ``=`` ``"curve"``, unit ``=`` ``"Tariq"``, digits ``=`` ``3``)`\
`#>   unit actor lag   ami`\
`#>  Tariq Tariq   0 1.497`\
`#>  Tariq Tariq   1 0.729`\
`#>  Tariq Tariq   2 0.648`\
`#>  Tariq Tariq   3 0.675`\
`#>  Tariq Tariq   4 0.608`\
`#>  Tariq Tariq   5 0.594`\
`#>  Tariq Tariq   6 0.600`\
`#>  Tariq Tariq   7 0.536`\
`#>  Tariq Tariq   8 0.518`\
`#>  Tariq Tariq   9 0.510`\
`#> # ... 11 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``delays``, unit ``=`` ``"Tariq"``)`

![](rqa-results_files/figure-html/plot-delay-1.png)

The delay lies between 1 and 3 occasions over the ten learners and is 2
for Tariq. After that lag the information keeps falling slowly, so the
choice rests on one small rise.

[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
finds the dimension at which the statistic `E1` of Cao (1997) stops
changing. Its tables are `dimensions` and `statistics`.

\
`dimensions`` ``<-`` `[`embedding`](https://pak.dynasite.org/DynRQA/reference/embedding.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                        order ``=`` ``"occasion"``, dim_max ``=`` ``8``)`\
`#> Warning: E1 does not saturate below dim_max = 8 for 8 sequence(s).`\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``dimensions``)`\
`#>    unit  actor dimension   E1`\
`#>   Amara  Amara        NA   NA`\
`#>   Aroha  Aroha         6 0.99`\
`#>  Dmitri Dmitri        NA   NA`\
`#>   Kenji  Kenji        NA   NA`\
`#>    Kofi   Kofi        NA   NA`\
`#>   Leila  Leila         5 0.96`\
`#>  Nayeli Nayeli        NA   NA`\
`#>   Priya  Priya        NA   NA`\
`#>    Sven   Sven        NA   NA`\
`#>   Tariq  Tariq        NA   NA`

\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``dimensions``, what ``=`` ``"statistics"``, unit ``=`` ``"Tariq"``)`\
`#>   unit actor dimension     E E_star   E1   E2`\
`#>  Tariq Tariq         1 13.44   1.02 0.72 0.74`\
`#>  Tariq Tariq         2  9.70   0.76 0.60 0.84`\
`#>  Tariq Tariq         3  5.77   0.64 0.59 0.89`\
`#>  Tariq Tariq         4  3.40   0.57 0.88 0.94`\
`#>  Tariq Tariq         5  2.98   0.54 0.95 1.19`\
`#>  Tariq Tariq         6  2.84   0.64 0.77 0.98`\
`#>  Tariq Tariq         7  2.19   0.63 0.93 0.99`\
`#>  Tariq Tariq         8  2.04   0.62   NA   NA`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dimensions``, unit ``=`` ``"Tariq"``)`

![](rqa-results_files/figure-html/plot-embedding-1.png)

For 8 of the ten learners `E1` does not settle at any dimension up to 8,
which the warning reports, and `NA` stands in their rows. The `E1` of
Tariq comes near 1 at dimension 5 and falls again. The dimension of
these short series thus remains open, and the fit of Step 1 uses no
embedding (`embed = 1`).

## Step 5. Table of a windowed analysis

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
recomputes the measures in windows of consecutive occasions, with the
radius of the fit (Webber & Zbilut, 2005). It has one table, `windows`,
with one row per person and window.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``fit``, window ``=`` ``30``, step ``=`` ``6``)`\
`by_window`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``windows``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``by_window``, ``unit`` ``==`` ``"Tariq"``)`\
`#>   unit actor window start end    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Tariq Tariq      1     1  30 10.89 38.78      5   30 7.60 0.50  0.72 22.45 2.75    3  3.56 0.03  0.56`\
`#>  Tariq Tariq      2     7  36 15.11 38.24     11   30 4.73 0.76  0.69 39.71 3.00    4  2.53 0.03  1.10`\
`#>  Tariq Tariq      3    13  42 21.56 49.48     27   30 3.56 0.92  0.66 54.12 2.76    5  2.30 0.03  1.14`\
`#>  Tariq Tariq      4    19  48 28.89 54.62     47   30 3.02 0.91  0.65 63.85 2.68    5  1.89 0.03  1.07`\
`#>  Tariq Tariq      5    25  54 36.44 61.59     67   30 3.01 1.07  0.67 72.56 2.90    5  1.69 0.03  1.20`\
`#>  Tariq Tariq      6    31  60 39.56 56.74     63   30 3.21 1.17  0.72 65.17 3.05    5  1.43 0.03  1.28`\
`#>  Tariq Tariq      7    37  66 41.11 67.57     81   30 3.09 1.16  0.60 68.65 3.06    6  1.64 0.03  1.24`\
`#>  Tariq Tariq      8    43  72 35.78 57.14     57   30 3.23 1.19  0.67 60.25 2.85    6  1.60 0.03  1.16`\
`#>  Tariq Tariq      9    49  78 38.22 61.05     73   30 2.88 0.98  0.61 54.65 2.72    6  1.60 0.03  1.01`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"RR"``)`

![](rqa-results_files/figure-html/plot-windows-1.png)

With more than eight persons the plot draws each in grey and their mean
in black. `unit =` names the persons to show, in colour.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"RR"``, unit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Tariq"``, ``"Kofi"``, ``"Amara"``)``)`

![](rqa-results_files/figure-html/plot-windows-three-1.png)

`RR` of Tariq rises from 10.89 in the first window to 41.11 in the
seventh. That of Kofi rises in the last windows and that of Amara stays
between 14.22 and 17.56. The mean over the ten hides these courses: it
lies between 16.42 and 19.49.

## Step 6. Tables of a surrogate test

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
compares each measure with its values in surrogate series. Its tables
are `tests`, one row per person and measure, and `draws`, one row per
surrogate. The method decides what the surrogates share with the series,
and so what the test is about. Three methods keep the autocorrelation.

`"fourier"` keeps the power spectrum of the series and draws its phases
at random, which gives values with a normal distribution (Theiler et
al., 1992).

\
`fourier`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"fourier"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`of_fourier`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``fourier``, what ``=`` ``"tests"``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``of_fourier``, ``unit`` ``==`` ``"Tariq"`` ``&`` ``measure`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`#>   unit actor measure observed surrogate_mean surrogate_sd    z surrogates     p p_adjusted`\
`#>  Tariq Tariq     DET    57.46          36.36         3.01 7.01        199 0.005 0.05000000`\
`#>  Tariq Tariq     LAM    57.62           8.55         5.03 9.75        199 0.005 0.01666667`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fourier``, unit ``=`` ``"Tariq"``, measure ``=`` ``"LAM"``)`

![](rqa-results_files/figure-html/plot-fourier-1.png)

`LAM` of Tariq is far above every surrogate, whose mean is 8.55. This
does not show that the order of the ratings is unusual. Most ratings of
Tariq lie close together near 0 and normally distributed values do not,
so the surrogates differ from the series already in their values.

`"aaft"` rescales the surrogates to the values of the series (Theiler et
al., 1992), and `"iaaft"` repeats this until the spectrum fits as well
(Schreiber & Schmitz, 1996).

\
`aaft`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"aaft"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`of_aaft`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``aaft``, what ``=`` ``"tests"``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``of_aaft``, ``unit`` ``==`` ``"Tariq"`` ``&`` ``measure`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`#>   unit actor measure observed surrogate_mean surrogate_sd     z surrogates     p p_adjusted`\
`#>  Tariq Tariq     DET    57.46          47.70         3.44  2.83        199 0.005       0.05`\
`#>  Tariq Tariq     LAM    57.62          58.90         4.74 -0.27        199 0.805       1.00`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``aaft``, unit ``=`` ``"Tariq"``, measure ``=`` ``"LAM"``)`

![](rqa-results_files/figure-html/plot-aaft-1.png)

\
`iaaft`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"iaaft"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`of_iaaft`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``iaaft``, what ``=`` ``"tests"``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``of_iaaft``, ``unit`` ``==`` ``"Tariq"`` ``&`` ``measure`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`#>   unit actor measure observed surrogate_mean surrogate_sd    z surrogates     p p_adjusted`\
`#>  Tariq Tariq     DET    57.46          46.34         4.22 2.64        199 0.025       0.25`\
`#>  Tariq Tariq     LAM    57.62          55.95         6.15 0.27        199 0.760       0.98`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``iaaft``, unit ``=`` ``"Tariq"``, type ``=`` ``"measures"``)`

![](rqa-results_files/figure-html/plot-iaaft-1.png)

With the same ratings in every surrogate, `LAM` lies in the middle of
the surrogates, with a `p` of 0.805 for `"aaft"` and 0.760 for
`"iaaft"`. `DET` is higher than in most surrogates: its `p` is 0.025 for
`"iaaft"`, and 0.250 after the correction over the ten persons, which
gives no support at the usual level. In the plot `DET`, `NRLINE` and
`RATIO` lie outside the band of 1.96 standard deviations, and no point
is filled, because no adjusted `p` is below .05.

The `draws` are the values behind a histogram.

\
`draws`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``iaaft``, what ``=`` ``"draws"``, unit ``=`` ``"Tariq"``, measure ``=`` ``"DET"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``draws``, ``3``)`\
`#>   unit measure draw value observed`\
`#>  Tariq     DET    1 45.24    57.46`\
`#>  Tariq     DET    2 43.70    57.46`\
`#>  Tariq     DET    3 49.27    57.46`

In 4 of the 199 surrogates `DET` is at least as high as that of Tariq.

## Step 7. Tables of a recurrence network

[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
reads each plot as a network in which occasions that recur are linked
(Donner et al., 2010). Its tables are `measures`, one row per person,
and `nodes`, one row per occasion.

\
`network`` ``<-`` `[`recurrence_network`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)`(``fit``)`\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``network``)`\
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

\
`nodes`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``network``, what ``=`` ``"nodes"``, unit ``=`` ``"Tariq"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``nodes``, n ``=`` ``5``)`\
`#>   unit actor node degree local_clustering betweenness closeness`\
`#>  Tariq Tariq    1      0               NA           0        NA`\
`#>  Tariq Tariq    2      0               NA           0        NA`\
`#>  Tariq Tariq    3      0               NA           0        NA`\
`#>  Tariq Tariq    4      0               NA           0        NA`\
`#>  Tariq Tariq    5      2             1.00           0      1.00`\
`#> # ... 74 more rows: print(x, n = Inf) shows them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, unit ``=`` ``"Tariq"``, measure ``=`` ``"degree"``)`

![](rqa-results_files/figure-html/plot-network-1.png)

The network of Tariq has the most links of the ten, 607, and also the
most connected parts, 15. The two come from different parts of the
study. An occasion is linked with 5.79 others on average over the first
29 occasions, where 10 have no link at all, and with 20.92 over the last
50. An occasion without links counts as a part of its own.

## Step 8. Table of a sensitivity analysis

[`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
repeats the fit over every combination of the settings named. Its table,
`settings`, has one row per person and combination.

\
`alternatives`` ``<-`` `[`varied`](https://pak.dynasite.org/DynRQA/reference/varied.md)`(``fit``, target_rr ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``10``, ``15``, ``20``)``, min_vert ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``)``)`\
`settings`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``alternatives``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``settings``, ``unit`` ``==`` ``"Tariq"``)`\
`#>  setting target_rr min_vert  unit actor    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>        1      5.00        2 Tariq Tariq  7.48 34.05     39   79 4.08 0.45  0.41 25.70 2.00    2  4.55 0.01     0`\
`#>        2     10.00        2 Tariq Tariq 20.72 57.46    267   79 2.78 0.95  0.49 57.62 2.78    6  2.77 0.01  1.17`\
`#>        3     15.00        2 Tariq Tariq 20.72 57.46    267   79 2.78 0.95  0.49 57.62 2.78    6  2.77 0.01  1.17`\
`#>        4     20.00        2 Tariq Tariq 20.72 57.46    267   79 2.78 0.95  0.49 57.62 2.78    6  2.77 0.01  1.17`\
`#>        5      5.00        3 Tariq Tariq  7.48 34.05     39   79 4.08 0.45  0.41     0   NA   NA  4.55 0.01    NA`\
`#>        6     10.00        3 Tariq Tariq 20.72 57.46    267   79 2.78 0.95  0.49 33.95 3.82    6  2.77 0.01  1.13`\
`#>        7     15.00        3 Tariq Tariq 20.72 57.46    267   79 2.78 0.95  0.49 33.95 3.82    6  2.77 0.01  1.13`\
`#>        8     20.00        3 Tariq Tariq 20.72 57.46    267   79 2.78 0.95  0.49 33.95 3.82    6  2.77 0.01  1.13`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``alternatives``, measure ``=`` ``"LAM"``)`

![](rqa-results_files/figure-html/plot-varied-1.png)

The plot shows the mean over the ten persons. `LAM` rises with the
target rate, and with lines of at least three points it is less than
half as high at every rate. For Tariq the targets of 10, 15 and 20 give
the same radius, and so the same values. The step from two to three
points lowers it from 57.62 to 33.95 at the target of the fit. The value
of Tariq is highest among the ten at 4 of the 8 settings.

## Step 9. Tables of analyses of several series

The functions for several series take one row per rating. Here the six
variables of Tariq are stacked, with the variable as the actor and the
person as the team.

\
`variables`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``, ``"Anxiety"``, ``"Efficacy"``, ``"Effort"``, ``"Regulation"``)`\
`person`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``regulation_diary``, ``name`` ``==`` ``"Tariq"``)`\
`ratings`` ``<-`` `[`reshape`](https://rdrr.io/r/stats/reshape.html)`(``person``, direction ``=`` ``"long"``, varying ``=`` ``variables``, v.names ``=`` ``"score"``,`\
`                   timevar ``=`` ``"variable"``, times ``=`` ``variables``, idvar ``=`` ``"occasion"``)`

A [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) result
(Romano et al., 2004) has the tables of a fit and `radii`, the radius of
each variable.

\
`three`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``ratings``, ``variable`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"Motivation"``, ``"Enjoyment"``, ``"Effort"``)``)`\
`together`` ``<-`` `[`joint`](https://pak.dynasite.org/DynRQA/reference/joint.md)`(``three``, actor ``=`` ``"variable"``, value ``=`` ``"score"``, order ``=`` ``"occasion"``,`\
`                  team ``=`` ``"name"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``together``)`\
`#>   unit  team                       members  n                     radii   RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Tariq Tariq Motivation, Enjoyment, Effort 79 0.04708, 0.05077, 0.03804 4.37 37.00     11   79 9.18 0.76  0.69 16.48 2.05    3  8.46 0.01  0.18`

\
[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``together``, what ``=`` ``"radii"``)`\
`#>   unit   variable radius scale target_rr`\
`#>  Tariq Motivation   0.05  1.00     10.00`\
`#>  Tariq  Enjoyment   0.05  1.00     10.00`\
`#>  Tariq     Effort   0.04  1.00     10.00`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](rqa-results_files/figure-html/plot-joint-1.png)

In all three variables together, 4.37% of the pairs of occasions recur.
Away from the main diagonal nearly all of these points join two
occasions after about 30, so the three variables were steady in the same
part of the study.

A
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
result has `peaks`, one row per pair with the test of its highest lag,
and `profile`, one row per pair and lag (Wallot & Leonardi, 2018).

\
`profiles`` ``<-`` `[`diagonal_profile`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)`(``ratings``, actor ``=`` ``"variable"``, value ``=`` ``"score"``, order ``=`` ``"occasion"``,`\
`                             team ``=`` ``"name"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``,`\
`                             max_lag ``=`` ``5``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`peaks`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``profiles``, what ``=`` ``"peaks"``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``peaks``, ``x`` ``==`` ``"Motivation"``)`\
`#>                             unit  team          x          y peak_lag peak_excess     leader surrogates          p p_adjusted`\
`#>   Tariq | Motivation ~ Enjoyment Tariq Motivation  Enjoyment       -3       10.59  Enjoyment         68 0.05797101  0.2898551`\
`#>     Tariq | Motivation ~ Anxiety Tariq Motivation    Anxiety       -1        5.11    Anxiety         68 0.40579710  0.5072464`\
`#>    Tariq | Motivation ~ Efficacy Tariq Motivation   Efficacy        0        7.31       none         68 0.20289855  0.3381643`\
`#>      Tariq | Motivation ~ Effort Tariq Motivation     Effort        0       12.75       none         68 0.01449275  0.2173913`\
`#>  Tariq | Motivation ~ Regulation Tariq Motivation Regulation        5       10.50 Motivation         68 0.13043478  0.3105590`

\
`by_lag`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``profiles``, what ``=`` ``"profile"``, unit ``=`` ``"Tariq | Motivation ~ Effort"``)`\
`by_lag`\
`#>                         unit  team          x      y lag recurrence chance excess`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort  -5      14.86  11.30   3.57`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort  -4      14.67  11.30   3.37`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort  -3      17.11  11.30   5.81`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort  -2      12.99  11.30   1.69`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort  -1      20.51  11.30   9.22`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort   0      24.05  11.30  12.75`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort   1      17.95  11.30   6.65`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort   2      11.69  11.30   0.39`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort   3      17.11  11.30   5.81`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort   4      16.00  11.30   4.70`\
`#>  Tariq | Motivation ~ Effort Tariq Motivation Effort   5      10.81  11.30  -0.49`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``profiles``, unit ``=`` ``"Tariq | Motivation ~ Effort"``)`

![](rqa-results_files/figure-html/plot-profile-1.png)

`Motivation` and `Effort` are most often at a similar level on the same
occasion, with a recurrence of 24.05% at lag 0 against 11.30% over the
whole plot. The `p` of this peak is 0.014, and 0.217 after the
correction over the 15 pairs.

A
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
result has `edges`, one row per ordered pair, and `nodes`, one row per
member.

\
`scale_network`` ``<-`` `[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``ratings``, actor ``=`` ``"variable"``, value ``=`` ``"score"``, order ``=`` ``"occasion"``,`\
`                              team ``=`` ``"name"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``,`\
`                              max_lag ``=`` ``3``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`edges`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``scale_network``, what ``=`` ``"edges"``)`\
[`subset`](https://rdrr.io/r/base/subset.html)`(``edges``, ``from`` ``==`` ``"Motivation"``)`\
`#>   team       from         to weight lag recurrence chance surrogates         p p_adjusted`\
`#>  Tariq Motivation Motivation  16.94   2      37.66  20.72        199 0.0050000  0.0900000`\
`#>  Tariq Motivation  Enjoyment   6.17   1      17.95  11.78         72 0.2054795  0.3945205`\
`#>  Tariq Motivation    Anxiety   2.72   2      12.99  10.27         72 0.3561644  0.4755382`\
`#>  Tariq Motivation   Efficacy   4.06   3      14.47  10.41         72 0.2602740  0.4461840`\
`#>  Tariq Motivation     Effort   6.65   1      17.95  11.30         72 0.1232877  0.3170254`\
`#>  Tariq Motivation Regulation   5.55   1      16.67  11.12         72 0.2191781  0.3945205`

\
`members`` ``<-`` `[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``scale_network``, what ``=`` ``"nodes"``)`\
`members`\
`#>   team     member  n    RR`\
`#>  Tariq Motivation 79 20.72`\
`#>  Tariq  Enjoyment 79 23.60`\
`#>  Tariq    Anxiety 79 24.79`\
`#>  Tariq   Efficacy 79 17.13`\
`#>  Tariq     Effort 79 18.54`\
`#>  Tariq Regulation 79 24.27`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``scale_network``, type ``=`` ``"heatmap"``)`

![](rqa-results_files/figure-html/plot-sync-1.png)

The two largest weights lie on the diagonal, from `Motivation` and from
`Regulation` to themselves, both at lag 2: two occasions later these
variables were at a similar level more often than over the whole plot.
The lowest adjusted `p` of the 36 edges is 0.090, so the network gives
no support for a lead of one variable over another.

## Step 10. Tables by type of result

The names below are those `get_results(x, what = "all")` returns for the
objects of this page. The first table of each is its main one.

| Result of | Tables |
|:---|:---|
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) | `measures`, `lines` |
| [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) | `measures`, `lines`, `radii` |
| [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) | `radii`, `curve` |
| [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) | `delays`, `curve` |
| [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) | `dimensions`, `statistics` |
| [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) | `windows` |
| [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md) | `tests`, `draws` |
| [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md) | `measures`, `nodes` |
| [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md) | `settings` |
| [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md) | `peaks`, `profile` |
| [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) | `edges`, `nodes` |

The result of
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md),
shown in the categorical page, has one table, `comparisons`. The other
functions, such as
[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md),
[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
and
[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md),
return their table directly, and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws it.

## Reference

The calls below list other ways to reach the tables. Each comment states
what the call returns.

\
`# The same tables from their own functions`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)``                                     ``# measures`\
[`line_lengths`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)`(``fit``, unit ``=`` ``"Tariq"``)``                ``# lines`\
[`radius_curve`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md)`(``chosen_radius``, unit ``=`` ``"Tariq"``)``      ``# curve of the radius`\
[`mutual_information`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md)`(``delays``, unit ``=`` ``"Tariq"``)``       ``# curve of the delay`\
[`cao_statistics`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md)`(``dimensions``, unit ``=`` ``"Tariq"``)``       ``# statistics`\
[`surrogate_draws`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md)`(``iaaft``, unit ``=`` ``"Tariq"``)``           ``# draws`\
[`recurrence_nodes`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md)`(``network``, unit ``=`` ``"Tariq"``)``        ``# nodes of the recurrence network`\
[`lags`](https://pak.dynasite.org/DynRQA/reference/lags.md)`(``profiles``, unit ``=`` ``"Tariq | Motivation ~ Effort"``)``   ``# profile`\
[`joint_radii`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md)`(``together``)``                            ``# radii of the joint plot`\
\
`# Printing and saving`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``windows``)``, n ``=`` ``Inf``)``             ``# every row`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``, digits ``=`` ``4``)``                         ``# four decimals`\
[`write.csv`](https://rdrr.io/r/utils/write.table.html)`(`[`get_results`](https://pak.dynasite.org/DynRQA/reference/get_results.md)`(``fit``)``, ``"measures.csv"``, row.names ``=`` ``FALSE``)``   ``# a file of the measures`\
\
`# Other plots`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Kofi"``, style ``=`` ``"structure"``)``    ``# another person`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"LAM"``, unit ``=`` ``"Tariq"``, interval ``=`` ``TRUE``)``  ``# with bootstrap intervals`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``network``, unit ``=`` ``"Tariq"``, measure ``=`` ``"local_clustering"``)``      ``# another node measure`

## Assumptions

- Each series is standardized with one mean and one standard deviation.
  The level and the spread of the ratings of Tariq changed during the
  study, so one radius does not fit both parts equally.
- Equal ratings recur at any radius, so the recurrence rates exceed the
  target by different amounts in different persons.
- The measures depend on the target rate, the minimum line length of two
  and the absence of embedding (`embed = 1`).
- The surrogates of Step 6 take the series as stationary. A change of
  level or spread also makes a measure differ from them.
- Time is counted in occasions, and the interval between two occasions
  is not known.
- Tables hold their numbers with the decimals asked for, two by default.
  `p` is never rounded.

## References

Cao, L. (1997). Practical method for determining the minimum embedding
dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.

Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
Recurrence networks: A novel paradigm for nonlinear time series
analysis. *New Journal of Physics, 12*(3), 033025.

Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
strange attractors from mutual information. *Physical Review A, 33*(2),
1134-1140.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004).
Multivariate recurrence plots. *Physics Letters A, 330*(3-4), 214-223.

Schreiber, T., & Schmitz, A. (1996). Improved surrogate data for
nonlinearity tests. *Physical Review Letters, 77*(4), 635-638.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.

Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification
analysis of nonlinear dynamical systems. In M. A. Riley & G. C. Van
Orden (Eds.), *Tutorials in contemporary nonlinear methods for the
behavioral sciences* (pp. 26-94). National Science Foundation.
