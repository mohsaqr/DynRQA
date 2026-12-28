# DynRQA

Recurrence quantification analysis (RQA) of categorical and continuous
sequences, dyads and teams, for the Dynalytics packages (Nestimate,
lagdynamics, tna, cograph). Base R only. Every analysis returns a result
object. [`summary()`](https://rdrr.io/r/base/summary.html) and
[`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
give its tables as plain data frames, and the other tables come from
verbs named after what they return.

Help pages and tutorials: <https://pak.dynasite.org/DynRQA/>

## Installation

DynRQA is not on CRAN. Install it from GitHub:

\
`# install.packages("remotes")`\
`remotes``::`[`install_github`](https://remotes.r-lib.org/reference/install_github.html)`(``"mohsaqr/DynRQA"``)`

## Analyses

| Question | Verb |
|----|----|
| How repetitive is each sequence? | [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) |
| How alike are two sequences, position by position? | [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) |
| Do several variables or team members recur together? | [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) (one joint distance), [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) (each variable its own radius) |
| Who repeats whom, and how many steps later? | [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md), [`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) |
| What is the lead-lag network of a team? | [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md), [`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md) |
| How do the measures change along a sequence? | [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) |
| Is a measure beyond chance (shuffle, Markov, shift, Fourier, AAFT, IAAFT)? | [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md), [`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md) |
| What does each group look like? Do groups differ? | [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md), [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) |
| Are the measures related to an outcome of the units? | [`outcome_correlations()`](https://pak.dynasite.org/DynRQA/reference/outcome_correlations.md) |
| Does a result depend on the settings? | [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md) |
| Which states carry the recurrence? | [`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md), [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md) |
| Which lines make up the plot? | [`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md) |
| How long does a series stay away before it returns? | [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md) |
| Which delay, dimension and radius? | [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) (mutual information or autocorrelation), [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md), [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md), [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) or `target_rr =` |
| What are the curves behind those choices? | [`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md), [`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md), [`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md), [`radius_curve()`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md) |
| Which delay and dimension for several series at once? | [`shared_embedding()`](https://pak.dynasite.org/DynRQA/reference/shared_embedding.md) |
| Which radius does each variable of a joint analysis get? | [`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md) |
| What is the geometry of the state space? | [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md), [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md) |
| Does the plot pale away from the main diagonal (drift)? | [`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md) |
| How does lead and lag change over time? | [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md) |
| Do the two sides of a cross plot differ? | [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md) |
| Is the order of values, not their size, what recurs? | [`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md), then [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) |
| How varied are the blocks of a categorical plot? | [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md) |
| How does a sequence return to each state? | [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md) |
| How unevenly do recurrences fill the plot? | [`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md) |
| How uncertain are the measures of one plot? | [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md) |
| How does a log of timed events, such as speech turns, become a series? | [`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md) |
| Which states, such as silence, should never count as recurring? | `non_recurrent =` |
| Which tables does a result hold? | [`summary()`](https://rdrr.io/r/base/summary.html), [`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md) |

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`DynRQA`](https://pak.dynasite.org/DynRQA/)`)`\
`students`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``group_regulation_long``, ``Group`` ``<=`` ``10`` ``|`` ``Group`` ``>`` ``190``)`\
`fit`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``students``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`           group ``=`` ``"Achiever"``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``)`\
[`compared`](https://pak.dynasite.org/DynRQA/reference/compared.md)`(``fit``)`\
[`surrogate`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)`(``fit``, method ``=`` ``"markov"``)`\
\
`teams`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``group_regulation_long``, ``Group`` ``<=`` ``2``)`\
`sync`` ``<-`` `[`sync_network`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)`(``teams``, actor ``=`` ``"Actor"``, action ``=`` ``"Action"``, time ``=`` ``"Time"``,`\
`                     team ``=`` ``"Group"``, max_lag ``=`` ``3``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``sync``, team ``=`` ``"1"``)``   ``# needs the cograph package`\
\
`kickoff`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``meeting_turns``, ``meeting`` ``==`` ``"ES2002a"``)`\
`series`` ``<-`` `[`event_series`](https://pak.dynasite.org/DynRQA/reference/event_series.md)`(``kickoff``, actor ``=`` ``"speaker"``, start ``=`` ``"start"``, end ``=`` ``"end"``)`\
[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(``series``, action ``=`` ``"state"``, order ``=`` ``"time"``, non_recurrent ``=`` ``"silent"``)`

## Data

Four datasets are included.

| Dataset | Content |
|----|----|
| `group_regulation_long` | Coded regulation actions of 2,000 students in 200 teams of ten |
| `step_data` | Daily step counts of one person |
| `regulation_diary` | Repeated self-reports of ten learners |
| `meeting_turns` | 2,109 timed speech turns of a team of four over four meetings, from the AMI Meeting Corpus (Carletta 2007; CC BY 4.0) |

## Tutorials

The tutorials are on the
[site](https://pak.dynasite.org/DynRQA/articles/). Their sources are in
`Tutorial_docs/`.

| Tutorial | Data |
|----|----|
| [A recurrence analysis, step by step](https://pak.dynasite.org/DynRQA/articles/brief-analysis.html) | `regulation_diary` |
| [Choosing a recurrence analysis](https://pak.dynasite.org/DynRQA/articles/article-choosing.html) | `regulation_diary`, `step_data`, `group_regulation_long` |
| [Categorical RQA of regulation sequences in teams](https://pak.dynasite.org/DynRQA/articles/rqa-categorical.html) | `group_regulation_long` |
| [Cross-RQA of regulation sequences within teams](https://pak.dynasite.org/DynRQA/articles/rqa-teams.html) | `group_regulation_long` |
| [RQA of timed speech turns in team meetings](https://pak.dynasite.org/DynRQA/articles/rqa-timed-events.html) | `meeting_turns` |
| [Univariate RQA of a daily step-count series](https://pak.dynasite.org/DynRQA/articles/rqa-univariate.html) | `step_data` |
| [Multivariate RQA of experience sampling data](https://pak.dynasite.org/DynRQA/articles/rqa-multivariate.html) | `regulation_diary` |
| [Result objects and tables](https://pak.dynasite.org/DynRQA/articles/rqa-results.html) | `regulation_diary` |

## Validation

Every estimator and test has two kinds of check: - an oracle:
hand-computed values, exact enumeration or identities on tiny data,
shipped in `tests/testthat`; - value-by-value equivalence with reference
implementations, in a local suite that is not shipped.

The tolerance is 1e-10 unless stated.

| Function | Reference | Configurations | Largest difference |
|----|----|----|----|
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) categorical | crqa 2.1.0 | 80 (632 values) | 1.4e-14 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) continuous | crqa 2.1.0 | 80 (672 values) | 7.1e-15 |
| [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) | crqa 2.1.0 `mdcrqa` | 40 (360 values) | 1.4e-14 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) continuous, maximum norm | nonlinearTseries 0.3.2 | 25 (200 values) | 1.4e-14 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) continuous, Euclidean | casnet 0.6.0 | 25 (200 values) | 1.4e-14 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) continuous | PyRQA (Python, float32; tolerance 1e-5) | 25 (275 values) | 7.4e-9 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) continuous | pyunicorn 1.0.0 (Python; averages and entropy at 1e-8, see note) | 25 (116 values) | 1.6e-9 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) categorical DET, NRLINE | Nestimate `path_counts()` (k-gram identity) | 40 | 0 |
| [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) | crqa `wincrqa()` | 30 (4,113 values) | 1.4e-14 |
| [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md), [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) weights | crqa `drpfromts()` | 30 | 1.4e-14 |
| [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md): Hedges’ g / exact p / bootstrap / CI | effsize / coin / boot | 40 | 2.2e-16 |
| [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) blocked exact p | brute-force cluster enumeration | 20 | 0 |
| [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md) exact p | brute-force enumeration | 20 | 0 |
| `surrogate(method = "markov")` | brute-force transition class | 8 (incl. persistent) | same support; uniform (GOF p \>= 0.36) |
| [`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md), [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md), [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md) | brute force | 25 | 0 |
| [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md) | Nestimate `passage_time()` (Kac) | n = 20,000 | \< 0.003 |
| [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) (AMI values and delay) | tseriesChaos `mutual()`, nonlinearTseries `mutualInformation()`, `timeLag()` | 40 (1,144 values) | 1.6e-14; same delays |
| [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) (Cao E, E\*) | brute force (all d); nonlinearTseries (d = 1, see note) | 16 | 1.1e-13 |
| [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) (Cao E, E\*) | NeuroKit2 0.3.0 (`complexity_dimension(method = "afn")`, no Theiler window) | 20 (208 values) | 6.8e-13 |
| [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md), `target_rr` | `stats::quantile(type = 1)`; brute-force order statistic | 40 | 6.1e-16 |
| [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) | pyunicorn `JointRecurrencePlot` (averages at 1e-7) | 20 (160 values) | 3e-8 |
| [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md), [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md) | pyunicorn `RecurrenceNetwork`; igraph | 20 (220 values) | 8.4e-14 |
| [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md) betweenness, closeness | igraph; pyunicorn (betweenness) | 20 | 9.1e-13 |
| `RATIO`, `DIV`, `VENTR` | nonlinearTseries; PyRQA (float32); RecurrenceAnalysis.jl 2.1.4 | 25 each | 4.4e-16 (PyRQA 4.6e-8) |
| `white_lines(border = "drop")` | crqa `wmean`, `wmax`, `wENTR` | 25 | 1.3e-15 |
| `white_lines(border = "keep")` | PyRQA; pyunicorn (averages at 1e-7) | 25 | 3.1e-15; 3.6e-10 |
| [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md) | nolitsa; DelayEmbeddings.jl | 20 each | 1.4e-14 |
| `delay(method = "acf")` | nonlinearTseries `timeLag()`; DelayEmbeddings.jl `"ac_zero"` | 30 (60 delays) | 0; curve 1.3e-15 |
| [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) with several variables | crqa `mdcrqa`; RecurrenceAnalysis.jl | 30 each | 2.8e-14 |
| `rqa(group = )` on a split series | crqa on each piece | 30 series, 90 pieces | 1.4e-14 |
| [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md) Fourier, AAFT, IAAFT | nolitsa on the same random draws | 16 | 1.2e-14 |
| Fourier and AAFT surrogates, distribution | nonlinearTseries `FFTsurrogate()`; pyunicorn | 400 and 800 surrogates | Kolmogorov-Smirnov p 0.76; 0.18 |
| `interval = "bca"` | boot `boot.ci(type = "bca")`, jackknife influence | 30 + 30 | 0 |
| Distance plot matrix | [`stats::dist()`](https://rdrr.io/r/stats/dist.html); casnet | 40 | 7.1e-15 |
| [`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md) | crqa `wincrqa(trend = TRUE)`; nonlinearTseries | 36; 30 | 3.2e-12 (values up to 2,900); 8.4e-19 |
| [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md) | crqa `windowdrp()`, and `drpfromts()` lag by lag | 36 (242 windows, 2,004 values) | 1.4e-16 |
| [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md) | casnet `rp_measures(anisotropyHV = TRUE)` | 36 | 9.1e-13 |
| [`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md) then [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) | sRQA; `rqa_omp -n OP` (line histograms) | 30; 36 | 4.4e-16; 0 |
| [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md) | crqa `catH` | 158 | 4.4e-16 |
| [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md) | hrqa `rhrqa` (Python) | 55 (10,795 values) | 1.4e-11 (hrqa adds 1e-12 inside its logarithms) |
| [`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md) | RECLAC (Python) | 60 (1,110 values) | 3.2e-13 |
| [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md): lists, observed values, statistics of supplied resamples | Schinkel’s `rqaci` (Octave) | 30 plots, 600 resamples | 4.4e-16 |
| [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md) bounds, independent draws | `rqaci`, 20,000 resamples a side | 6 plots, 48 bounds | within 3.2 standard errors (tolerance 4) |
| All thirteen measures, white lines, windows, target radius | independent full-matrix reference in base R | 360 + 80 + 60 + 80 + 72 + 120 | 5.0e-14 |
| Further references for the core measures | rqa-analysis, multiSyncPy, NeuroKit2, AccRQA, pyts, pynamicalsys (Python); rqapp, Chaos01, tseriesChaos, RHRV, rqaem, jointDynamics, eyeprocess, KarsTS (R); Wallot’s MDRQA and mdcrqa, Richardson’s toolbox (Octave); recurrence_cpp (C++) | 25 to 45 each | at most 9.1e-13, apart from programs that print 6 digits |

pyunicorn returns its mean line lengths and entropy slightly off the
exact value. For example, a mean diagonal line of exactly 335/126 =
2.658730158730159 comes back as 2.658730158677406, although its line
histograms are exact. DynRQA returns the exact value.

nonlinearTseries 0.3.1 finds Cao’s nearest neighbours by Euclidean
distance but measures the next-dimension separation with the maximum
norm. Cao (1997) uses the maximum norm for both, as
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
does by default. The two agree only at dimension 1.

Cao’s method does not say which neighbour to take when two are equally
near (frequent under the maximum norm, because delay vectors share
coordinates). DynRQA takes the earlier point, so the NeuroKit2
comparison covers dimensions where every nearest neighbour is unique.

When a plot has no line of the minimum length, DynRQA reports the line
measures as `NA`. pyunicorn reports 0 for L, ENTR and TT, and for maxL
and maxV the longest line of any length.

Calibration on simulated data with a known truth:

| Function | False-positive rate (nominal .05) | Power |
|----|----|----|
| [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md), cross edges | .049–.055 | .85 (fidelity .3, n = 60) to 1.00 |
| `surrogate(method = "markov")`, DET | .050 | 1.00 (second-order chains) |
| [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) | .03 | — (95% CI coverage .92–.94) |

## Related RQA software

The recurrence-plot directory at
<https://www.recurrence-plot.tk/programmes.php> lists 63 programs. These
are the ones closest to DynRQA. The last column says how DynRQA relates
to each.

| Software | Language | Reference | Role for DynRQA |
|----|----|----|----|
| crqa | R | Coco et al. (2021), *R Journal* 13(1), <doi:10.32614/RJ-2021-062> | equivalence (RQA, cross, md, windows, diagonal profiles) |
| nonlinearTseries | R | Garcia (2024), <doi:10.32614/CRAN.package.nonlinearTseries> | equivalence (RQA); also offers `surrogateTest()` |
| casnet | R | Hasselman, Olthof & Cui (2022), <https://github.com/FredHasselman/casnet> | equivalence (RQA); `rp_diagProfile()` has a shuffled baseline |
| RHRV | R | Rodriguez-Linares et al. | RQA of heart-rate variability (uses nonlinearTseries) |
| mdRQA | R, MATLAB | Wallot, Roepstorff & Mønster (2016), *Frontiers in Psychology* 7, 1835 | cited; [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) checked against crqa’s `mdcrqa` |
| PyRQA | Python | Rawald, Sips & Marwan (2017), *Computers & Geosciences* 104, 101-108 | equivalence (RQA, float32) |
| pyunicorn | Python | Donges et al. (2015), *Chaos* 25, 113101 | equivalence (RQA; cross plots on RR, as it has no cross line distributions) |
| rqaCI | Python | Schinkel, Marwan, Dimigen & Kurths (2009), *Physics Letters A* 373, 2245-2250 | cited; confidence bounds for RQA measures |
| RecurrenceAnalysis.jl / DynamicalSystems.jl | Julia | Datseris (2018), *JOSS* 3(23), 598 | equivalence (DIV, vertical-line entropy, multidimensional cross-recurrence) with v2.1.4 on Julia 1.13.4; it fails on 1.12.6 |
| CRP Toolbox | MATLAB | Marwan et al. (2007), *Physics Reports* 438, 237-329 | cited; MATLAB not available here |
| RQA / CRQA toolboxes | MATLAB | Richardson; Hui Yang; Ouyang | cited |
| AccRQA | Python, R, C/C++ | Adamek et al. (2025) | cited |

None of crqa, nonlinearTseries, casnet or PyRQA compares groups on RQA
measures.
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
therefore uses general resampling methods and is checked against `boot`,
`coin` and `effsize`.

## Reproducing the RQA chapter

[Reproducing the
chapter](https://pak.dynasite.org/DynRQA/articles/reproducing-the-chapter.html)
and the [line by line
version](https://pak.dynasite.org/DynRQA/articles/ch14-rqa-reproduction.html)
rerun chapter 14 of *Learning Analytics Methods and Tutorials* (Dever)
with DynRQA. The auto-RQA and cross-RQA values match the chapter. It
then adds: - a shift surrogate for the cross determinism; - the
narrator-leads-by-25-samples lag profile; - a Markov surrogate for each
gaze sequence; - the expected recurrence rate of the chapter’s random
MdRQA example.

## Rules

The package follows the Nestimate conventions: - no
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
methods; - one help page per function; - p-values are never rounded; -
data are never filtered: the default `theiler = 0` keeps the line of
identity.
