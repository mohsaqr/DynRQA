# Reproducing the chapter

This page repeats the tutorial of Dever, *Detecting nonlinear patterns
in education research: A tutorial on recurrence quantification
analysis*, with DynRQA. The chapter gives three tutorials:
auto-recurrence quantification analysis (aRQA), cross-recurrence
quantification analysis (cRQA) and multidimensional recurrence
quantification analysis (MdRQA).

The page follows the chapter step by step and in the same order. It uses
the data of the chapter, the parameters of the chapter and the object
names of the chapter. After each analysis a table compares the values of
DynRQA with the values printed in the chapter.

## aRQA Tutorial

The chapter computes the measures of two participants, each from their
own categorical series, and compares them.

### Loading the package

\
`# Load and activate DynRQA package`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`'DynRQA'`](https://pak.dynasite.org/DynRQA/)`)`

### Calling the data

The chapter uses the `eyemovement` dataset of the crqa package (Coco et
al., 2021).

\
[`data`](https://rdrr.io/r/utils/data.html)`(``crqa``, package ``=`` ``"crqa"``)`` ``# calling data`

### Viewing the dataset

\
[`head`](https://rdrr.io/r/utils/head.html)`(``eyemovement``)`` ``#View the dataset`\
`#>   listener narrator`\
`#> 1       10        2`\
`#> 2        2        2`\
`#> 3        2       11`\
`#> 4       10       11`\
`#> 5       10       11`\
`#> 6       10       11`

The dataset has 2000 rows and two columns, `listener` and `narrator`.
The chapter treats the listener as Participant 1 and the narrator as
Participant 2. Each number is a category.

### One dataset per participant

The chapter keeps one dataset per participant and changes each column to
a factor.

\
`#Keeping the listener column, changed to factor`\
`eyemovement_onlylistener`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(`\
`  `[`subset`](https://rdrr.io/r/base/subset.html)`(``eyemovement``, select ``=`` ``listener``)``, listener ``=`` `[`as.factor`](https://rdrr.io/r/base/factor.html)`(``listener``)`\
`)`\
`#Keeping the narrator column, changed to factor`\
`eyemovement_onlynarrator`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(`\
`  `[`subset`](https://rdrr.io/r/base/subset.html)`(``eyemovement``, select ``=`` ``narrator``)``, narrator ``=`` `[`as.factor`](https://rdrr.io/r/base/factor.html)`(``narrator``)`\
`)`

### Setting the parameters

The parameters of the chapter that DynRQA takes, under the names of the
chapter.

\
`#aRQA Parameters`\
`delay`` ``=`` ``1``; ``embed`` ``=`` ``1``;`\
`mindiagline`` ``=`` ``2``; ``minvertline`` ``=`` ``2``;`\
`tw`` ``=`` ``0``;`\
`datatype`` ``=`` ``"categorical"`

A delay and an embedding dimension of 1 identify sequential patterns.
Lines of at least two points are counted. The data are categorical, so
only matching states recur.

### aRQA of the listener

The series is given once, and `action` names its column.

\
`# Renaming our dataset for ease of use`\
`ts1`` ``<-`` ``eyemovement_onlylistener`\
`# Running aRQA on time series`\
`Listener_aRQA`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``ts1``, action ``=`` ``"listener"``,`\
`                     delay ``=`` ``delay``, embed ``=`` ``embed``,`\
`                     min_diag ``=`` ``mindiagline``, min_vert ``=`` ``minvertline``,`\
`                     theiler ``=`` ``tw``, type ``=`` ``datatype``)`

The chapter notes a warning that factors are recoded as numerical
identifiers. [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md)
reads the states as they are and gives no warning.

### Saving the result

\
[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``Listener_aRQA``, file ``=`` ``"Listener_aRQA.rds"``)`` ``#Save Data`

### Viewing the result

Printing the result shows the table of measures.

\
`Listener_aRQA`` ``#View the measures`\
`#>  unit    n    RR   DET NRLINE maxL     L ENTR rENTR   LAM    TT maxV RATIO DIV VENTR`\
`#>     1 2000 15.13 95.91  53581 2000 10.83 3.18  0.66 98.02 19.66  124  6.34   0  3.42`

### aRQA of the narrator

\
`ts2`` ``<-`` ``eyemovement_onlynarrator`\
`narrator_aRQA`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``ts2``, action ``=`` ``"narrator"``,`\
`                     delay ``=`` ``delay``, embed ``=`` ``embed``,`\
`                     min_diag ``=`` ``mindiagline``, min_vert ``=`` ``minvertline``,`\
`                     theiler ``=`` ``tw``, type ``=`` ``datatype``)`

\
[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``narrator_aRQA``, file ``=`` ``"narrator_aRQA.rds"``)`

### Output of the narrator

The chapter prints the output of the narrator.
[`summary()`](https://rdrr.io/r/base/summary.html) returns the table
with the number of decimals asked for.

\
[`summary`](https://rdrr.io/r/base/summary.html)`(``narrator_aRQA``, digits ``=`` ``6``)`\
`#>  unit    n        RR       DET NRLINE maxL         L     ENTR    rENTR       LAM        TT maxV    RATIO      DIV    VENTR`\
`#>     1 2000 19.984500 98.575146  54541 2000 14.447663 3.349063 0.632698 99.388776 26.132092  200 4.932580 0.000500 3.350124`

The table holds the first nine measures of the chapter. `maxV`, `RATIO`,
`DIV` and `VENTR` are further measures that the chapter does not report.
The tenth measure of the chapter, `catH`, is returned by
[`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md).

\
[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``narrator_aRQA``, digits ``=`` ``6``)`\
`#>  unit blocks     catH`\
`#>     1   2723 4.514792`

### Definitions of the measures

The chapter defines its measures in a table (see also Coco et al.,
2021). The measures have the same names in DynRQA.

| Measure | Definition in the chapter |
|----|----|
| `RR`, recurrence rate | The percentage of recurrent points within the recurrence plot. |
| `DET`, percent determinism | The percentage of recurrent points on diagonal line structures. |
| `NRLINE` | Number of lines within the recurrence plot. |
| `maxL` | The number of recurrent points on the longest diagonal line. |
| `L` | The average length of all line structures. |
| `ENTR`, entropy | The Shannon entropy of the diagonal line structures. |
| `rENTR` | Normalized entropy measure. |
| `LAM`, laminarity | Proportion of recurrent points on vertical line structures. |
| `TT`, trapping time | The average length of vertical line structures. |
| `catH` | Entropy of the rectangular block structures of categorical recurrence plots (Leonardi, 2018). |

### Agreement with the chapter

The narrator, for whom the chapter prints ten values:

| Measure |  Chapter |   DynRQA | Agreement |
|:--------|---------:|---------:|:---------:|
| RR      |  19.9845 |  19.9845 |    yes    |
| DET     | 98.57515 | 98.57515 |    yes    |
| NRLINE  |    54541 |    54541 |    yes    |
| maxL    |     2000 |     2000 |    yes    |
| L       | 14.44766 | 14.44766 |    yes    |
| ENTR    | 3.349063 | 3.349063 |    yes    |
| rENTR   | 0.632698 | 0.632698 |    yes    |
| LAM     | 99.38878 | 99.38878 |    yes    |
| TT      | 26.13209 | 26.13209 |    yes    |
| catH    | 4.514792 | 4.514792 |    yes    |

The ten values of DynRQA are those printed in the chapter.

The listener, for whom the chapter gives two values in its text:

| Measure | Chapter | DynRQA | Agreement |
|:--------|--------:|-------:|:---------:|
| RR      |   15.13 |  15.13 |    yes    |
| DET     |    95.9 |   95.9 |    yes    |

### Recurrence plots

The result is plotted directly. These are the two plots of Figure 2 of
the chapter: the listener (Participant 1) on the left and the narrator
(Participant 2) on the right.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``Listener_aRQA``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``narrator_aRQA``)`

![](reproducing-the-chapter_files/figure-html/plots-1.png)![](reproducing-the-chapter_files/figure-html/plots-2.png)

The chapter compares the two participants on these measures. Participant
1 has an `RR` of 15.13 and a `DET` of 95.9%. Participant 2 has an `RR`
of 19.98 and a `DET` of 98.6%. The chapter reads the higher values of
Participant 2 as more repetition and more predictable behaviour, and it
notes the concentrations of recurrent points in the plot of the
narrator.

## cRQA Tutorial

The chapter runs a categorical cross-recurrence analysis of the two
participants, with the narrator as the first series and the listener as
the second.

### Calling and viewing the data

\
[`data`](https://rdrr.io/r/utils/data.html)`(``crqa``, package ``=`` ``"crqa"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``eyemovement``)`` ``#View the dataset`\
`#>   listener narrator`\
`#> 1       10        2`\
`#> 2        2        2`\
`#> 3        2       11`\
`#> 4       10       11`\
`#> 5       10       11`\
`#> 6       10       11`

### Setting the parameters

The same parameters as in the aRQA tutorial.

\
`#cRQA parameters`\
`delay`` ``=`` ``1``; ``embed`` ``=`` ``1``;`\
`mindiagline`` ``=`` ``2``; ``minvertline`` ``=`` ``2``;`\
`tw`` ``=`` ``0``;`\
`datatype`` ``=`` ``"categorical"`

### cRQA of the narrator and the listener

The narrator is the first series and the listener is `y`.
[`with()`](https://rdrr.io/r/base/with.html) reads the two columns from
the dataset.

\
`Tutorial_cRQA`` ``<-`` `[`with`](https://rdrr.io/r/base/with.html)`(``eyemovement``,`\
`                      `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``narrator``, y ``=`` ``listener``,`\
`                            delay ``=`` ``delay``, embed ``=`` ``embed``,`\
`                            min_diag ``=`` ``mindiagline``, min_vert ``=`` ``minvertline``,`\
`                            theiler ``=`` ``tw``, type ``=`` ``datatype``)``)`

### Recurrence rate and determinism

The chapter extracts two measures, the recurrence rate and the percent
determinism.

\
`crqaMetrics`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(`[`summary`](https://rdrr.io/r/base/summary.html)`(``Tutorial_cRQA``)``, select ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``RR``, ``DET``)``)`\
`crqaMetrics`\
`#>     RR   DET`\
`#>  12.52 98.96`

| Measure |  Chapter |   DynRQA | Agreement |
|:--------|---------:|---------:|:---------:|
| RR      |  12.5229 |  12.5229 |    yes    |
| DET     | 98.95931 | 98.95931 |    yes    |

Both values are those printed in the chapter, which reports them as a
recurrence rate of 12.5% and a percent determinism of 99.0%. The chapter
reads them as few repeated states that follow a predictable pattern when
they occur.

### Cross-recurrence plot

Figure 3 of the chapter.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``Tutorial_cRQA``)`

![](reproducing-the-chapter_files/figure-html/cross-plot-1.png)

The horizontal axis (`x`) holds the narrator and the vertical axis (`y`)
the listener. The figure of the chapter holds the same points with the
two axes exchanged, because it places the listener on the horizontal
axis. As the chapter notes, the plot is not symmetric, because the two
axes hold different series.

## MdRQA Tutorial

The chapter examines three participants of a team at once. Two time
points recur when all three participants are in the same states at both
(Wallot & Leonardi, 2018).

### Loading the function

The chapter loads a script and the SDMTools package for this analysis.
No step is needed here:
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) is part of
DynRQA.

### Creating the dataset

The chapter draws a random dataset of three participants with 2,000
learning strategies each. It sets no seed, so its draws cannot be
repeated. This page adds one line, a seed of 2026.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``2026``)`\
`# Set the number of rows`\
`num_rows`` ``<-`` ``2000`\
\
`# Define the strategies`\
`strategies`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"planning"``, ``"monitoring"``, ``"goalsetting"``, ``"contentevaluation"``, ``"notetaking"``, ``"rereading"``)`\
\
`# Create the dataset`\
`dataset`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  ParticipantA ``=`` `[`sample`](https://rdrr.io/r/base/sample.html)`(``strategies``, ``num_rows``, replace ``=`` ``TRUE``)``,`\
`  ParticipantB ``=`` `[`sample`](https://rdrr.io/r/base/sample.html)`(``strategies``, ``num_rows``, replace ``=`` ``TRUE``)``,`\
`  ParticipantC ``=`` `[`sample`](https://rdrr.io/r/base/sample.html)`(``strategies``, ``num_rows``, replace ``=`` ``TRUE``)`\
`)`

### Viewing the dataset

\
[`head`](https://rdrr.io/r/utils/head.html)`(``dataset``)`\
`#>   ParticipantA ParticipantB      ParticipantC`\
`#> 1   notetaking   monitoring        monitoring`\
`#> 2     planning   notetaking          planning`\
`#> 3     planning    rereading          planning`\
`#> 4    rereading   notetaking contentevaluation`\
`#> 5   notetaking     planning         rereading`\
`#> 6  goalsetting  goalsetting       goalsetting`

### MdRQA of the three participants

The embedding dimension and the delay are 1, as in the chapter. The data
frame is read as it is, with one column per participant.

\
`mdrqa_res`` ``<-`` `[`md`](https://pak.dynasite.org/DynRQA/reference/md.md)`(``data ``=`` ``dataset``, embed ``=`` ``1``, delay ``=`` ``1``)`\
`mdrqa_res`\
`#>  unit                                  members    n   RR   DET NRLINE maxL     L ENTR rENTR  LAM   TT maxV RATIO DIV VENTR`\
`#>     1 ParticipantA, ParticipantB, ParticipantC 2000 0.51 10.53     83 2000 26.07 0.07  0.09 1.13 2.00    2 20.50   0     0`

\
[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``mdrqa_res``)`\
`#>  unit                                  members blocks catH`\
`#>     1 ParticipantA, ParticipantB, ParticipantC    202 0.20`

### Agreement with the chapter

| Measure |   Chapter |    DynRQA | Agreement |
|:--------|----------:|----------:|:---------:|
| RR      |   10.0483 |    0.5137 |    no     |
| DET     |  19.47543 |  10.53144 |    no     |
| NRLINE  |     36115 |        83 |    no     |
| maxL    |      2000 |      2000 |    yes    |
| L       |  2.167465 | 26.072289 |    no     |
| ENTR    | 0.3638623 | 0.0652144 |    no     |
| rENTR   | 0.2030754 | 0.0940844 |    no     |
| LAM     |  19.58814 |   1.12906 |    no     |
| TT      |  2.132071 |  2.000000 |    no     |
| catH    | 0.6078642 | 0.1970550 |    no     |

Only `maxL` agrees. The data of the chapter are random draws without a
seed, so its values cannot be repeated digit for digit. The difference
is larger than the draws explain, however. Two time points recur when
the three participants use the same three strategies at both. For three
independent series drawn evenly from six strategies the probability is
(1/6)³, or 0.46%. The 2,000 points of the main diagonal add 0.05%, so
the expected recurrence rate is 0.51%. DynRQA gives 0.51%. The chapter
prints 10.05%, which exact matching of three participants does not give
on data drawn in this way.

### Recurrence plot

Figure 4 of the chapter.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``mdrqa_res``)`

![](reproducing-the-chapter_files/figure-html/md-plot-1.png)

Apart from the main diagonal the plot holds few points, in line with a
recurrence rate of 0.51%. The figure of the chapter is densely filled,
in line with its printed rate of 10.05%. The chapter reads its plot and
measures as showing no decipherable pattern; the same reading holds
here, since the three series are random.

## Summary of the reproduction

| Analysis | Values in the chapter | DynRQA |
|----|----|----|
| aRQA, listener | `RR` and `DET`, in the text | the same values |
| aRQA, narrator | ten, printed | the same ten values |
| cRQA, narrator and listener | `RR` and `DET`, printed | the same values |
| MdRQA, three participants | ten, printed | `maxL` agrees; the others differ, as the printed values are not those of exact matching on such data |

## Correspondence of the arguments

The chapter passes sixteen arguments by position. DynRQA takes them by
name. Those that concern distances are not needed for categorical data,
which recur on exact matches.

| Argument in the chapter | DynRQA | Difference |
|----|----|----|
| `ts1`, `ts2` | `data`, `y` | auto-recurrence takes the series once; cross-recurrence takes the second series as `y` |
| `delay = 1` | `delay` | none |
| `embed = 1` | `embed` | none |
| `mindiagline = 2` | `min_diag` | renamed |
| `minvertline = 2` | `min_vert` | renamed |
| `tw = 0` | `theiler` | renamed |
| `datatype = "categorical"` | `type` | renamed |
| `rescale = 0`, `radius = 0`, `normalize = 0`, `metric = 'euclidean'` | left out | exact matching has no distance |
| `whiteline = FALSE` | left out | white lines have a function of their own, [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md) |
| `recpt = FALSE`, `side = "both"` | left out | the input is always the series, and the whole plot is always used |
| `method = 'crqa'` | left out | the function names the analysis: [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md), [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) |

## References

Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.

Dever, D. Detecting nonlinear patterns in education research: A tutorial
on recurrence quantification analysis. In M. Saqr & S. López-Pernas
(Eds.), *Advanced learning analytics methods* (chapter 14, pp. 353-370).
Springer. <https://doi.org/10.1007/978-3-031-95365-1_14>.
<https://lamethods.org/book2/chapters/ch14-rqa/ch14-rqa.html>

Leonardi, G. (2018). A method for the computation of entropy in the
recurrence quantification analysis of categorical time series. *Physica
A: Statistical Mechanics and its Applications, 512*, 824-836.

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, 2232.
