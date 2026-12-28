# Reproducing the RQA chapter with DynRQA, line by line

This document follows the tutorial code of the chapter in its own order.
For every step it shows the chapter’s lines as they are printed there,
and then the same step with DynRQA. Objects keep the chapter’s names,
and an argument is replaced only where DynRQA names it differently or
does not need it. The chapter’s printed numbers are quoted under each
result.

The second part adds the tests that the chapter’s interpretations need.
It is not in the chapter.

To render this document you need the crqa package, which holds the
chapter’s gaze data, besides DynRQA. Like the chapter, the third example
draws its data at random.

## Part 1. The chapter, line by line

### How the arguments map

The chapter calls `crqa()` with sixteen arguments given by position.
DynRQA takes them by name:

| crqa argument (chapter value) | DynRQA | Change |
|----|----|----|
| `ts1`, `ts2` | `data`, `y` | auto-RQA takes the series once; cross-RQA takes the second as `y` |
| `delay = 1` | `delay = delay` | same name |
| `embed = 1` | `embed = embed` | same name |
| `rescale = 0` | `rescale`, left out | applies to distances; exact matching has none |
| `radius = 0` | `radius`, left out | categorical data recur on exact matches |
| `normalize = 0` | `normalize`, left out | applies to continuous data |
| `mindiagline = 2` | `min_diag = mindiagline` | renamed |
| `minvertline = 2` | `min_vert = minvertline` | renamed |
| `tw = 0` | `theiler = tw` | renamed |
| `whiteline = FALSE` | none | white lines have their own verb, [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md) |
| `recpt = FALSE` | none | the input is always the series |
| `side = "both"` | none | the whole plot is always used |
| `method = 'crqa'` | none | the verb says it: [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md), [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) |
| `metric = 'euclidean'` | `metric`, left out | no distance in exact matching |
| `datatype = "categorical"` | `type = datatype` | renamed |

### aRQA tutorial

#### Load the package

Chapter:

    # Load and activate crqa package
    # install.packages('crqa')
    library('crqa')

DynRQA:

\
`# Load and activate DynRQA package`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`'DynRQA'`](https://pak.dynasite.org/DynRQA/)`)`

#### Call the data

Chapter:

    data(crqa) # calling data

DynRQA: the gaze data belong to the crqa package, so the call names it.

\
[`data`](https://rdrr.io/r/utils/data.html)`(``crqa``, package ``=`` ``"crqa"``)`` ``# calling data`

#### View the dataset

Chapter:

    View(eyemovement) #View the dataset

DynRQA: unchanged. Here the first rows are printed instead of opening
the viewer.

\
[`head`](https://rdrr.io/r/utils/head.html)`(``eyemovement``)`` ``#View the dataset`

      listener narrator
    1       10        2
    2        2        2
    3        2       11
    4       10       11
    5       10       11
    6       10       11

#### One dataset per participant

Chapter:

    #Deleting the second column
    eyemovement_onlylistener <- eyemovement[-c(2)]
    #Deleting the first column
    eyemovement_onlynarrator <- eyemovement[-c(1)]
    #changed to factor
    eyemovement_onlylistener$listener<-as.factor(eyemovement_onlylistener$listener)
    #changed to factor
    eyemovement_onlynarrator$narrator<-as.factor(eyemovement_onlynarrator$narrator)

DynRQA: the same two datasets with the same names.
[`subset()`](https://rdrr.io/r/base/subset.html) and
[`transform()`](https://rdrr.io/r/base/transform.html) do in one call
what the chapter does in two.

\
`#Keeping the listener column, changed to factor`\
`eyemovement_onlylistener`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(`\
`  `[`subset`](https://rdrr.io/r/base/subset.html)`(``eyemovement``, select ``=`` ``listener``)``, listener ``=`` `[`as.factor`](https://rdrr.io/r/base/factor.html)`(``listener``)`\
`)`\
`#Keeping the narrator column, changed to factor`\
`eyemovement_onlynarrator`` ``<-`` `[`transform`](https://rdrr.io/r/base/transform.html)`(`\
`  `[`subset`](https://rdrr.io/r/base/subset.html)`(``eyemovement``, select ``=`` ``narrator``)``, narrator ``=`` `[`as.factor`](https://rdrr.io/r/base/factor.html)`(``narrator``)`\
`)`

#### aRQA parameters

Chapter and DynRQA: unchanged.

\
`#aRQA Parameters`\
`delay`` ``=`` ``1``; ``embed`` ``=`` ``1``; ``rescale`` ``=`` ``0``; ``radius`` ``=`` ``0``;`\
`normalize`` ``=`` ``0``; ``mindiagline`` ``=`` ``2``; ``minvertline`` ``=`` ``2``;`\
`tw`` ``=`` ``0``; ``whiteline`` ``=`` ``FALSE``; ``recpt`` ``=`` ``FALSE``; ``side`` ``=`` ``"both"`\
`method`` ``=`` ``'crqa'``; ``metric`` ``=`` ``'euclidean'``;`\
`datatype`` ``=`` ``"categorical"`

#### Run aRQA on the listener

Chapter:

    # Renaming our dataset for ease of use
    ts1 <- eyemovement_onlylistener
    # Running aRQA on time series
    Listener_aRQA <- crqa(ts1, ts1,
                             delay, embed, rescale, radius, normalize,
                             mindiagline, minvertline, tw, whiteline,
                             recpt, side, method, metric, datatype)

DynRQA: the series is given once, `action` names its column, and the
parameters go by name.

\
`# Renaming our dataset for ease of use`\
`ts1`` ``<-`` ``eyemovement_onlylistener`\
`# Running aRQA on time series`\
`Listener_aRQA`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``ts1``, action ``=`` ``"listener"``,`\
`                     delay ``=`` ``delay``, embed ``=`` ``embed``,`\
`                     min_diag ``=`` ``mindiagline``, min_vert ``=`` ``minvertline``,`\
`                     theiler ``=`` ``tw``, type ``=`` ``datatype``)`

The chapter notes a warning that factors are recoded as numerical
identifiers. DynRQA reads the states as they are and gives no warning.

#### Save the data

Chapter and DynRQA: unchanged.

\
[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``Listener_aRQA``, file ``=`` ``"Listener_aRQA.rds"``)`` ``#Save Data`

#### View the results

Chapter:

    View(Listener_aRQA) #View dataframe
    gt::gt_preview(Listener_aRQA) #View dataframe

DynRQA: printing the result shows the settings and the table of
measures.

\
`Listener_aRQA`` ``#View the measures`

     unit    n    RR   DET NRLINE maxL     L ENTR rENTR   LAM    TT maxV RATIO DIV VENTR
        1 2000 15.13 95.91  53581 2000 10.83 3.18  0.66 98.02 19.66  124  6.34   0  3.42

#### Repeat for the narrator

Chapter:

    ts2 <- eyemovement_onlynarrator
    narrator_aRQA <- crqa(ts2, ts2,
                          delay, embed, rescale, radius, normalize,
                          mindiagline, minvertline, tw, whiteline,
                          recpt, side, method, metric, datatype)
    saveRDS(narrator_aRQA, file = "narrator_aRQA.rds")

DynRQA:

\
`ts2`` ``<-`` ``eyemovement_onlynarrator`\
`narrator_aRQA`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``ts2``, action ``=`` ``"narrator"``,`\
`                     delay ``=`` ``delay``, embed ``=`` ``embed``,`\
`                     min_diag ``=`` ``mindiagline``, min_vert ``=`` ``minvertline``,`\
`                     theiler ``=`` ``tw``, type ``=`` ``datatype``)`

\
[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``narrator_aRQA``, file ``=`` ``"narrator_aRQA.rds"``)`

#### The narrator’s output

Chapter:

    narrator_aRQA

DynRQA: [`summary()`](https://rdrr.io/r/base/summary.html) with six
decimals, to compare digit by digit.

\
[`summary`](https://rdrr.io/r/base/summary.html)`(``narrator_aRQA``, digits ``=`` ``6``)`

     unit    n        RR       DET NRLINE maxL         L     ENTR    rENTR       LAM        TT maxV    RATIO      DIV    VENTR
        1 2000 19.984500 98.575146  54541 2000 14.447663 3.349063 0.632698 99.388776 26.132092  200 4.932580 0.000500 3.350124

The chapter prints RR 19.9845, DET 98.57515, NRLINE 54541, maxL 2000, L
14.44766, ENTR 3.349063, rENTR 0.632698, LAM 99.38878, TT 26.13209 and
catH 4.514792. The first nine agree. `maxV`, `RATIO`, `DIV` and `VENTR`
are measures the chapter does not report.

The tenth, `catH`, is the entropy of the areas of the rectangular blocks
of recurrent points in a categorical plot (Leonardi, 2018). It has its
own verb.

\
`narrator_blocks`` ``<-`` `[`block_entropy`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)`(``narrator_aRQA``, digits ``=`` ``6``)`\
`narrator_blocks`

     unit blocks     catH
        1   2723 4.514792

`catH` agrees with the chapter as well.

For the listener the chapter gives RR = 15.13 and DET = 95.9 in its
text:

\
[`summary`](https://rdrr.io/r/base/summary.html)`(``Listener_aRQA``, digits ``=`` ``6``)`

     unit    n        RR       DET NRLINE maxL         L     ENTR    rENTR       LAM        TT maxV    RATIO      DIV    VENTR
        1 2000 15.127550 95.909780  53581 2000 10.831302 3.176994 0.660198 98.019012 19.656492  124 6.340074 0.000500 3.420060

#### The recurrence plots

Chapter:

    plot1 <- Listener_aRQA$RP
    plot2 <- narrator_aRQA$RP
    plot_rp(plot1)
    plot_rp(plot2)

DynRQA: the result is plotted directly. These are the chapter’s Figure 2
(left: listener, right: narrator).

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``Listener_aRQA``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``narrator_aRQA``)`

![](ch14-rqa-reproduction_files/figure-html/plots-1.png)![](ch14-rqa-reproduction_files/figure-html/plots-2.png)

### cRQA tutorial

#### Call and view the data

Chapter:

    data(crqa)
    View(eyemovement) #View the dataset

DynRQA:

\
[`data`](https://rdrr.io/r/utils/data.html)`(``crqa``, package ``=`` ``"crqa"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``eyemovement``)`` ``#View the dataset`

      listener narrator
    1       10        2
    2        2        2
    3        2       11
    4       10       11
    5       10       11
    6       10       11

#### cRQA parameters

Chapter and DynRQA: unchanged.

\
`#cRQA parameters`\
`delay`` ``=`` ``1``; ``embed`` ``=`` ``1``; ``rescale`` ``=`` ``0``; ``radius`` ``=`` ``0``;`\
`normalize`` ``=`` ``0``; ``mindiagline`` ``=`` ``2``; ``minvertline`` ``=`` ``2``;`\
`tw`` ``=`` ``0``; ``whiteline`` ``=`` ``FALSE``; ``recpt`` ``=`` ``FALSE``; ``side`` ``=`` ``"both"`\
`method`` ``=`` ``'crqa'``; ``metric`` ``=`` ``'euclidean'``;`\
`datatype`` ``=`` ``"categorical"`

#### Run cRQA

Chapter:

    Tutorial_cRQA <- crqa(eyemovement$narrator, eyemovement$listener,
                          delay, embed, rescale, radius, normalize,
                          mindiagline, minvertline, tw, whiteline,
                          recpt, side, method, metric, datatype)

DynRQA: the narrator is the first series and the listener is `y`, as in
the chapter. [`with()`](https://rdrr.io/r/base/with.html) reads the two
columns from the dataset.

\
`Tutorial_cRQA`` ``<-`` `[`with`](https://rdrr.io/r/base/with.html)`(``eyemovement``,`\
`                      `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``narrator``, y ``=`` ``listener``,`\
`                                delay ``=`` ``delay``, embed ``=`` ``embed``,`\
`                                min_diag ``=`` ``mindiagline``, min_vert ``=`` ``minvertline``,`\
`                                theiler ``=`` ``tw``, type ``=`` ``datatype``)``)`

#### Recurrence rate and determinism

Chapter:

    crqaMetrics <- c(Tutorial_cRQA[1], Tutorial_cRQA[2])
    crqaMetrics

DynRQA: the table already holds every measure, so nothing is picked out
by position.

\
`crqaMetrics`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``Tutorial_cRQA``, digits ``=`` ``5``)`\
`crqaMetrics`

      unit x y  n_x  n_y       RR      DET NRLINE maxL        L    ENTR   rENTR      LAM       TT maxV   RATIO     DIV   VENTR
     x ~ y x y 2000 2000 12.52290 98.95931  43852  124 11.30400 3.20273 0.66555 99.72710 21.32091  124 7.90227 0.00806 3.28238

The chapter prints RR 12.5229 and DET 98.95931. Both agree.

#### The cross-recurrence plot

Chapter:

    cplot <- Tutorial_cRQA$RP
    plot_rp(cplot)

DynRQA: the chapter’s Figure 3.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``Tutorial_cRQA``)`

![](ch14-rqa-reproduction_files/figure-html/cross-plot-1.png)

### MdRQA tutorial

#### Load the function

Chapter:

    source("mdrqa.R")
    # Install and Call new needed library
    # install.packages("SDMTools") # Install SDMTools package
    # devtools::install_github("jjvanderwal/SDMTools") # Github version
    library("SDMTools") #call library

DynRQA: not needed.
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) is part of the
package, and SDMTools (which is no longer on CRAN) is not used.

#### Create the dataset

Chapter:

    # Set the number of rows
    num_rows <- 2000

    # Define the strategies
    strategies <- c("planning", "monitoring", "goalsetting", "contentevaluation", "notetaking", "rereading")

    # Create the dataset
    dataset <- data.frame(
      ParticipantA = sample(strategies, num_rows, replace = TRUE),
      ParticipantB = sample(strategies, num_rows, replace = TRUE),
      ParticipantC = sample(strategies, num_rows, replace = TRUE)
    )

DynRQA: unchanged, with one added line. The chapter sets no seed, so its
random draws cannot be repeated; this run uses `2026`.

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

#### View the dataset

Chapter:

    dataset

DynRQA: unchanged; the first rows are printed.

\
[`head`](https://rdrr.io/r/utils/head.html)`(``dataset``)`

      ParticipantA ParticipantB      ParticipantC
    1   notetaking   monitoring        monitoring
    2     planning   notetaking          planning
    3     planning    rereading          planning
    4    rereading   notetaking contentevaluation
    5   notetaking     planning         rereading
    6  goalsetting  goalsetting       goalsetting

#### Run MdRQA

Chapter:

    mdrqa_res <- mdrqa(data = as.matrix(dataset), emb = 1, del = 1, norm = "euc", rad = 0)
    mdrqa_res

DynRQA: `emb` and `del` become `embed` and `delay`. `norm` and `rad` are
not needed for exact matching, and the data frame is read as it is.

\
`mdrqa_res`` ``<-`` `[`md`](https://pak.dynasite.org/DynRQA/reference/md.md)`(``data ``=`` ``dataset``, embed ``=`` ``1``, delay ``=`` ``1``)`\
`mdrqa_res`

     unit                                  members    n   RR   DET NRLINE maxL     L ENTR rENTR  LAM   TT maxV RATIO DIV VENTR
        1 ParticipantA, ParticipantB, ParticipantC 2000 0.51 10.53     83 2000 26.07 0.07  0.09 1.13 2.00    2 20.50   0     0

The chapter prints RR 10.0483, DET 19.47543, NRLINE 36115, maxL 2000, L
2.167465, ENTR 0.3638623, rENTR 0.2030754, LAM 19.58814, TT 2.132071 and
catH 0.6078642. These do not agree with the result above, and the
difference is not due to the seed.

Two time points recur when all three learners use the same strategies at
both. For independent uniform draws from six strategies the probability
is (1/6)^3 = 0.46%. The 2000 points of the line of identity add 0.05%,
so the expected rate is 100 x (1/2000 + (1999/2000)/216) = 0.51%, and
DynRQA reports 0.51. A recurrence rate of 10% is far above what these
sampling assumptions give.

#### The recurrence plot

Chapter:

    image(mdrqa_res) # show recurrence plot

DynRQA: the chapter’s Figure 4.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``mdrqa_res``)`

![](ch14-rqa-reproduction_files/figure-html/md-plot-1.png)

## Part 2. Beyond the chapter

The chapter reads its numbers without a test. This part adds the tests.
It uses the two gaze sequences in one long table, so that one call
covers both participants.

\
`gaze`` ``<-`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``eyemovement``)`\
`auto`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``gaze``, actor ``=`` ``"ind"``, action ``=`` ``"values"``, type ``=`` ``"categorical"``)`\
`pair`` ``<-`` `[`cross`](https://pak.dynasite.org/DynRQA/reference/cross.md)`(``gaze``, actor ``=`` ``"ind"``, action ``=`` ``"values"``, type ``=`` ``"categorical"``)`

### The line of identity

Why is `maxL` 2000? With no Theiler window, the main diagonal counts as
a line. Every point recurs with itself, so that line is as long as the
sequence. Marwan et al. (2007) define the line measures without it; a
Theiler window of 1 leaves it out.

\
[`summary`](https://rdrr.io/r/base/summary.html)`(`[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``gaze``, actor ``=`` ``"ind"``, action ``=`` ``"values"``, type ``=`` ``"categorical"``,`\
`            theiler ``=`` ``1``)``)`

         unit    actor    n    RR   DET NRLINE maxL     L ENTR rENTR   LAM    TT maxV RATIO  DIV VENTR
     listener listener 2000 15.08 95.90  53580  123 10.79 3.18  0.66 97.99 18.63  124  6.36 0.01  3.54
     narrator narrator 2000 19.93 98.57  54540  199 14.41 3.35  0.63 99.37 24.79  200  4.94 0.01  3.55

The longest line falls to 123 (listener) and 199 (narrator). RR and DET
change by less than 0.1, because the 2000 identity points are few among
the recurrent ones.

### Is the cross determinism coordination?

Does DET = 98.96 show that the two participants look at the same things
in the same order? A circular-shift surrogate keeps each gaze sequence
intact and breaks the alignment between them (Theiler et al., 1992). If
the determinism came from coordination, it would drop when the alignment
is broken.

\
`shifted`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``pair``, method ``=`` ``"shift"``, iter ``=`` ``199``, seed ``=`` ``1``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``shifted``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"RR"``, ``"DET"``, ``"LAM"``)``)`

                    unit        x        y measure observed surrogate_mean surrogate_sd    z surrogates     p p_adjusted
     listener ~ narrator listener narrator      RR    12.52          12.52            0   NA        199 1.000      1.000
     listener ~ narrator listener narrator     DET    98.96          98.95         0.02 0.56        199 0.195      0.195
     listener ~ narrator listener narrator     LAM    99.70          99.70         0.02 0.31        199 1.000      1.000

RR is identical in every shifted pair (12.52, SD 0). A categorical
cross-recurrence rate depends only on how often each participant fixates
each object, not on the order. DET is 98.96 against a mean of 98.95 for
shifted pairs (SD 0.02, p = 0.195). The cross determinism does not
depend on how the two sequences are aligned, so it is not evidence of
coordination.

### Who leads?

Does the listener look at what the narrator looked at, and how much
later? The diagonal recurrence profile measures recurrence at each lag
(Wallot & Leonardi, 2018). The chance level is the recurrence rate of
the whole plot.

\
`lead`` ``<-`` `[`diagonal_profile`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)`(``gaze``, actor ``=`` ``"ind"``, action ``=`` ``"values"``,`\
`                         type ``=`` ``"categorical"``, max_lag ``=`` ``100``, iter ``=`` ``199``,`\
`                         seed ``=`` ``1``)`\
`lead`

                    unit        x        y peak_lag peak_excess   leader surrogates     p p_adjusted
     listener ~ narrator listener narrator      -25       21.40 narrator        199 0.005      0.005

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``lead``)`

![](ch14-rqa-reproduction_files/figure-html/profile-1.png)

Recurrence peaks at lag -25 with 21.40 percentage points above chance
(circular-shift test, p = 0.005). At that lag, the listener fixates the
object the narrator fixated 25 samples earlier. The narrator leads.
Richardson and Dale (2005) report that listeners’ eye movements follow
speakers’ with a lag. The coordination is visible at specific lags and
absent from the global cross-RQA.

### Is the repetition beyond first-order dynamics?

Is each participant’s gaze more structured than a first-order Markov
chain with the same transitions? The Markov surrogate shuffles the
sequence while keeping every transition count and both end points
(Altschul & Erickson, 1985; Kandel et al., 1996).

\
`first_order`` ``<-`` `[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``auto``, method ``=`` ``"markov"``, iter ``=`` ``99``, seed ``=`` ``1``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``first_order``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DET"``, ``"L"``, ``"LAM"``, ``"TT"``)``)`

         unit    actor measure observed surrogate_mean surrogate_sd     z surrogates    p p_adjusted
     listener listener     DET    95.91          97.48         0.24 -6.67         99 0.01       0.02
     listener listener       L    10.83           9.35         0.19  7.79         99 0.01       0.02
     listener listener     LAM    98.02          99.25         0.18 -7.00         99 0.01       0.02
     listener listener      TT    19.66          15.98         0.42  8.64         99 0.01       0.02
     narrator narrator     DET    98.58          98.67         0.16 -0.62         99 0.52       0.52
     narrator narrator       L    14.45          14.27         0.30  0.59         99 0.53       0.53
     narrator narrator     LAM    99.39          99.56         0.10 -1.71         99 0.07       0.07
     narrator narrator      TT    26.13          25.08         0.61  1.73         99 0.06       0.06

The listener’s gaze departs from first-order dynamics. Its repeated
sequences are longer (L 10.83 against 9.35, z = 7.79) and its dwells
longer (TT 19.66 against 15.98, z = 8.64). Fewer of its recurrences lie
on lines (DET 95.91 against 97.48, z = -6.67). All four have p = 0.01,
the smallest value 99 surrogates allow.

The narrator’s gaze does not depart from first-order dynamics: DET p =
0.52, L p = 0.53, LAM p = 0.07, TT p = 0.06.

### When to use which

| Question | Function |
|----|----|
| How repetitive is one sequence? | [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) |
| How alike are two sequences overall? | [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md), read with a shift surrogate |
| Who repeats whom, and with what lag? | [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md), [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) for teams |
| Is a measure beyond chance? | [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md): shuffle (order), markov (first-order dynamics), shift (alignment) |
| Do several variables or members recur together? | [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) |
| Do groups differ? | [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) |

The cross-RQA measures and the lag profile answer different questions. A
global cross measure mixes every alignment of the two sequences. A claim
about coordination needs the shift surrogate or the lag profile.

### References

Altschul, S. F., & Erickson, B. W. (1985). Significance of nucleotide
sequence alignments. *Molecular Biology and Evolution, 2*(6), 526-538.

Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
Unidimensional and multidimensional methods for recurrence
quantification analysis with crqa. *The R Journal, 13*(1), 145-163.

Dever, D. Detecting nonlinear patterns in education research: A tutorial
on recurrence quantification analysis. In *Learning analytics methods
and tutorials*, chapter 14.
<https://lamethods.org/book2/chapters/ch14-rqa/ch14-rqa.html>

Leonardi, G. (2018). A method for the computation of entropy in the
recurrence quantification analysis of categorical time series. *Physica
A, 512*, 824-836.

Kandel, D., Matias, Y., Unger, R., & Winkler, P. (1996). Shuffling
biological sequences. *Discrete Applied Mathematics, 71*(1-3), 171-185.

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Richardson, D. C., & Dale, R. (2005). Looking to understand: The
coupling between speakers’ and listeners’ eye movements and its
relationship to discourse comprehension. *Cognitive Science, 29*(6),
1045-1060.

Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
(1992). Testing for nonlinearity in time series: The method of surrogate
data. *Physica D, 58*(1-4), 77-94.

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA). *Frontiers in Psychology,
9*, 2232.
