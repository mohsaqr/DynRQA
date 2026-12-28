# A recurrence analysis, step by step

Recurrence quantification analysis (RQA) describes how a time series
returns to values it has taken before (Marwan et al., 2007). This
vignette carries out one complete analysis in five steps: the radius,
the fit, the recurrence plot, the change over time and a surrogate test.

## Data

`regulation_diary` has one row per person and occasion: 785 rows from
ten learners, with 78 or 79 occasions each. `name` identifies the
learner (the names are pseudonyms), `occasion` orders the answers and
`Motivation` is a self-report score from 0 to 100. Each learner is one
series and is analysed separately. The plots show one learner, Tariq,
selected with `unit`.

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

## Step 1. Radius

Two occasions recur when their scores differ by at most the radius.
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) finds,
for each learner, the smallest radius at which the recurrence rate
reaches `target`, here 10% of all pairs of occasions; a fixed rate keeps
the measures comparable across series (Marwan, 2011). With
`normalize = "zscore"` the radius is in standard deviations of the
learner’s own series.

\
`radii`` ``<-`` `[`radius`](https://pak.dynasite.org/DynRQA/reference/radius.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`                order ``=`` ``"occasion"``, target ``=`` ``10``, normalize ``=`` ``"zscore"``)`\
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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``radii``, unit ``=`` ``"Tariq"``)`

![](brief-analysis_files/figure-html/plot-radius-1.png)

The curve gives the recurrence rate at every radius, and the circle
marks the radius chosen. The curve rises in steps because the scale has
few distinct scores: many pairs become recurrent at the same radius, so
`RR` is above the target for every learner.

## Step 2. Fit

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) takes the
same settings, with the target as `target_rr`, and returns the measures
of Marwan et al. (2007), one row per learner.

\
`fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``regulation_diary``, actor ``=`` ``"name"``, value ``=`` ``"Motivation"``,`\
`           order ``=`` ``"occasion"``, normalize ``=`` ``"zscore"``, target_rr ``=`` ``10``)`\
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

- `RR`, the recurrence rate, is the percentage of pairs of occasions
  that recur.
- `DET`, determinism, is the percentage of recurrent points on diagonal
  lines, which form when a run of scores is repeated in the same order.
- `LAM`, laminarity, is the percentage of recurrent points on vertical
  lines, which form when the score stays near one level on consecutive
  occasions.

[`?rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md) defines the
other columns. `type = "metrics"` draws one measure for all learners.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, type ``=`` ``"metrics"``, measure ``=`` ``"DET"``)`

![](brief-analysis_files/figure-html/plot-metrics-1.png)

## Step 3. Recurrence plot

Both axes of the recurrence plot are the occasion, and a filled cell
shows two occasions that recur. The diagonal from corner to corner is
each occasion compared with itself.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``)`

![](brief-analysis_files/figure-html/plot-recurrence-1.png)

With `style = "structure"` each recurrent point takes the colour of the
structure it belongs to: a diagonal line, a vertical line, both, or
neither. These are the points that `DET` and `LAM` count, and the key
gives the share of each.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"structure"``)`

![](brief-analysis_files/figure-html/plot-structure-1.png)

The distance view colours every pair of occasions by the distance
between their scores, darkest where they are closest. It is the
recurrence plot before the radius is applied (Marwan et al., 2007), and
the key gives the share of pairs at or below each distance.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"distance"``)`

![](brief-analysis_files/figure-html/plot-distance-1.png)

The difference view, a display of this package, colours each pair by the
score on the horizontal axis minus the score on the vertical axis: blue
where the horizontal occasion was higher, red where it was lower and
white where the two were nearly equal.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``, unit ``=`` ``"Tariq"``, style ``=`` ``"difference"``)`

![](brief-analysis_files/figure-html/plot-difference-1.png)

## Step 4. Change over time

[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
recomputes the measures in windows of 30 occasions moved forward by 6,
with the radius of the fit. The result has one row per learner and
window.

\
`windows`` ``<-`` `[`windowed`](https://pak.dynasite.org/DynRQA/reference/windowed.md)`(``fit``, window ``=`` ``30``, step ``=`` ``6``)`\
`windows`\
`#>   unit actor window start end    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR`\
`#>  Amara Amara      1     1  30 16.67 32.00      9   30 5.33 0.85  0.77 34.67 2.00    2  1.92 0.03     0`\
`#>  Amara Amara      2     7  36 14.89 37.31      9   30 5.56 0.85  0.77 31.34 2.00    2  2.51 0.03     0`\
`#>  Amara Amara      3    13  42 14.22 32.81      5   30 8.40 1.05  0.96 20.31 2.00    2  2.31 0.03     0`\
`#>  Amara Amara      4    19  48 16.00 26.39      5   30 7.60 0.50  0.72 31.25 2.25    3  1.65 0.03  0.56`\
`#>  Amara Amara      5    25  54 17.56 30.38      9   30 5.33 0.85  0.77 29.75 2.24    3  1.73 0.03  0.55`\
`#>  Amara Amara      6    31  60 16.89 34.21     11   30 4.73 0.76  0.69 21.05 2.29    3  2.03 0.03  0.60`\
`#>  Amara Amara      7    37  66 15.56 38.57     13   30 4.15 0.27  0.39 20.71 2.42    3  2.48 0.03  0.68`\
`#>  Amara Amara      8    43  72 15.56 38.57     13   30 4.15 0.27  0.39 17.86 2.08    3  2.48 0.03  0.29`\
`#>  Amara Amara      9    49  78 14.22 40.62     11   30 4.73 0.76  0.69 17.97 2.09    3  2.86 0.03  0.30`\
`#>  Aroha Aroha      1     1  30 17.56 36.71     15   30 3.87 0.24  0.35 50.00 2.03    3  2.09 0.03  0.12`\
`#> # ... 80 more rows: summary() returns them all.`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"DET"``, unit ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Tariq"``, ``"Amara"``, ``"Kenji"``)``)`

![](brief-analysis_files/figure-html/plot-windows-1.png)

Each line follows `DET` of one learner from one window to the next.
Changes of a measure across windows are used to detect transitions in
the dynamics of a series (Marwan et al., 2007). With `interval = TRUE`
the plot adds, for one learner, a bootstrap interval of each window,
from resampling the lines of its recurrence plot (Schinkel et al.,
2009), and a dashed line at the value of the whole series.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``windows``, measure ``=`` ``"DET"``, unit ``=`` ``"Tariq"``, interval ``=`` ``TRUE``, seed ``=`` ``1``)`

![](brief-analysis_files/figure-html/plot-windows-interval-1.png)

## Step 5. Surrogate test

[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
compares each measure with its values in surrogate series (Theiler et
al., 1992). With `method = "shuffle"` the order of the scores is
permuted `iter` times: the scores and the recurrence rate stay the same,
and any dependence on order is removed. `p_adjusted` is the *p*-value
adjusted over the ten learners (Benjamini & Hochberg, 1995).

\
`null`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"shuffle"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
`tests`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``null``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"LAM"``)``)`\
`tests`\
`#>    unit  actor measure observed surrogate_mean surrogate_sd     z surrogates     p p_adjusted`\
`#>   Amara  Amara     DET    29.40          31.02         2.61 -0.62        199 0.565  0.8550000`\
`#>   Amara  Amara     LAM    29.40          31.16         6.69 -0.26        199 0.825  0.9166667`\
`#>   Aroha  Aroha     DET    30.33          31.74         2.85 -0.50        199 0.620  0.8550000`\
`#>   Aroha  Aroha     LAM    42.71          31.74         7.28  1.51        199 0.120  0.4666667`\
`#>  Dmitri Dmitri     DET    31.18          31.74         2.59 -0.22        199 0.855  0.8550000`\
`#>  Dmitri Dmitri     LAM    28.88          32.45         6.42 -0.56        199 0.585  0.8357143`\
`#>   Kenji  Kenji     DET    28.43          29.55         2.77 -0.40        199 0.695  0.8550000`\
`#>   Kenji  Kenji     LAM    23.16          27.70         6.38 -0.71        199 0.430  0.8357143`\
`#>    Kofi   Kofi     DET    29.29          30.89         2.48 -0.64        199 0.535  0.8550000`\
`#>    Kofi   Kofi     LAM    32.15          28.45         5.81  0.64        199 0.515  0.8357143`\
`#>   Leila  Leila     DET    35.93          34.33         2.80  0.57        199 0.590  0.8550000`\
`#>   Leila  Leila     LAM    36.69          34.16         6.13  0.41        199 0.685  0.8562500`\
`#>  Nayeli Nayeli     DET    28.59          28.04         2.51  0.22        199 0.845  0.8550000`\
`#>  Nayeli Nayeli     LAM    29.55          24.21         5.72  0.93        199 0.370  0.8357143`\
`#>   Priya  Priya     DET    30.08          28.91         2.86  0.41        199 0.685  0.8550000`\
`#>   Priya  Priya     LAM    36.86          27.72         5.80  1.57        199 0.140  0.4666667`\
`#>    Sven   Sven     DET    27.39          28.64         2.90 -0.43        199 0.720  0.8550000`\
`#>    Sven   Sven     LAM    24.87          25.11         6.51 -0.04        199 0.980  0.9800000`\
`#>   Tariq  Tariq     DET    57.46          38.72         3.85  4.87        199 0.005  0.0500000`\
`#>   Tariq  Tariq     LAM    57.62          48.11         6.38  1.49        199 0.120  0.4666667`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``null``, measure ``=`` ``"DET"``, unit ``=`` ``"Tariq"``)`

![](brief-analysis_files/figure-html/plot-surrogate-1.png)

The histogram is `DET` in Tariq’s shuffled series and the dashed line is
`DET` of his observed series. With `type = "measures"` the plot shows
every measure at once, as the observed value in standard deviations of
its surrogates; a filled point has an adjusted *p*-value below .05.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``null``, type ``=`` ``"measures"``, unit ``=`` ``"Tariq"``)`

![](brief-analysis_files/figure-html/plot-surrogate-measures-1.png)

`RR`, `maxL` and `DIV` take one value in every shuffled series, because
shuffling keeps the scores and the main diagonal, so they have no
deviation to show.

## Result

For Tariq the radius was 0.05 standard deviations, at a recurrence rate
of 20.72%. His determinism was 57.46% against a mean of 38.72% in the
shuffled series (*p* = 0.005, adjusted 0.05), and his laminarity 57.62%
against 48.11% (*p* = 0.12). His `DET` rose across the windows of 30
occasions. The table of step 5 gives the tests of the other nine
learners.

## References

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B, 57*(1), 289-300.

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
