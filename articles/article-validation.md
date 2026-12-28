# How DynRQA is validated

Validation in DynRQA means numerical agreement. Each estimator and test
is run on the same input as an independent implementation of the same
method, and the two results are compared value by value. Hand-computed
cases on small data and a full-matrix reference written in base R, which
shares no code with the package, are two further checks.

This article reports what was checked, against which software, on how
many configurations and how closely. It also lists the conventions on
which implementations differ, the defects found in reference
implementations, the methods that were left out, and the parts of the
package that have no check.

## The rule

Every numerical result in the package needs a running reference
implementation and a published source. A method with no implementation
that runs on the development machine, or with references that disagree
with each other, is left out.

Three things are the package’s own and are labelled so in the help
pages:

- **The difference plot:** `plot(style = "difference")`.
- **The rank colour steps:** the colour scale of the distance plot, in
  steps labelled with the share of pairs at or below each boundary.
- **Group summaries of windowed results:**
  [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
  applied to a
  [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
  result.

Some features exist in no other software: the actor, action and time
grammar with sessions, synchrony and team networks with a permutation
test per edge, exact tests when the surrogate set is small, group
comparison in one call, and the sensitivity table. These are checked by
brute force and by hand-computed values.

The rule also limits what the grammar does. The `group` argument splits
a single sequence into one piece per group value. It does not split
pairs or teams, because no reference defines how the pieces of two
sequences should be paired. Pooling line counts across series was
considered for
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
and left out, because no source in the literature was found for it.

Every check has two parts. The shipped tests use hand-computed values,
exact enumeration or identities on small data. The equivalence suite
compares the package with the reference implementations and is kept
outside the package.

## Reference implementations

The suite has 35 files and uses about 30 reference implementations in
five languages. The table names each one and what it checks.

| Language | Implementation | What it checks |
|----|----|----|
| R | crqa 2.1.0 | Auto, cross and multidimensional measures, windows, diagonal profiles, white lines, TREND, block entropy, series split by group |
|  | nonlinearTseries 0.3.2 | Measures under the maximum norm, `RATIO`, `DIV`, `VENTR`, TREND, mutual information, the autocorrelation delay, Fourier surrogates |
|  | casnet 0.6.0 | Measures under the Euclidean norm, the distance matrix, anisotropy |
|  | tseriesChaos 0.1-13.1 | Mutual information, the core measures |
|  | sRQA 0.4.0 | Order patterns |
|  | Chaos01 1.2.1, rqapp 1.0, rqaem 0.1.0, jointDynamics, eyeprocess 0.12.1, KarsTS 2.4.1, RHRV 5.0.0 | The core measures. RHRV wraps nonlinearTseries and is not independent |
|  | effsize, coin, boot | Effect size, exact p-value and bootstrap intervals of [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) |
|  | igraph | Recurrence networks, betweenness, closeness |
|  | Nestimate | Determinism from k-gram counts; mean recurrence times |
| Python | PyRQA 8.1.0 | Continuous measures in single precision, `RATIO`, `DIV`, `VENTR`, white lines |
|  | pyunicorn 1.0.0 | Continuous measures, joint plots, recurrence networks, white lines, AAFT surrogates |
|  | NeuroKit2 0.3.0 | Cao’s method, the core measures |
|  | nolitsa | False nearest neighbours; Fourier, AAFT and IAAFT surrogates |
|  | hrqa 0.1.0 | Heterogeneous recurrence |
|  | RECLAC 1.0.0 | Recurrence lacunarity |
|  | rqa-analysis 1.0.1, multiSyncPy 0.1.2, AccRQA 1.0.3, pyts 0.14.1, pynamicalsys 1.8.0 | The core measures |
| Julia | RecurrenceAnalysis.jl 2.1.4 | `RATIO`, `DIV`, `VENTR`, multidimensional cross-recurrence |
|  | DelayEmbeddings.jl 2.9.0 | False nearest neighbours, the autocorrelation delay |
| Octave | rqaci (Schinkel et al., 2009) | Bootstrap confidence bounds |
|  | Wallot’s MDRQA and mdcrqa, Richardson’s toolbox | The core measures |
| C++ | RQA_OpenMP (`rqa_omp`) | Line histograms of order-pattern plots, the core measures |
|  | recurrence_cpp | The core measures |

Most test files open with the conventions of their reference, as read
from its source, and with the mapping onto the settings of DynRQA. The
Python packages run in a virtual environment, the Julia packages in a
local project, and the MATLAB programs in GNU Octave, where their source
files are called unmodified. The C++ programs are compiled from source.

The CRP Toolbox for MATLAB was not obtained, because it needs MATLAB. A
closed command-line program by the same author was downloaded and never
executed.

## What is checked

The tolerance is 1e-10. It is wider where a reference computes in single
precision, returns its averages slightly off the exact value, or prints
six digits, and the table states those cases. A configuration is one
random input with one random combination of settings. Radii are placed
midway between two neighbouring distances, so that no pair sits on the
threshold.

### Measures

| Function | Reference | Configurations | Largest difference |
|----|----|----|----|
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md), categorical | crqa | 80 | 1.4e-14 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md), continuous | crqa | 80 | 7.1e-15 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), continuous | nonlinearTseries (maximum norm); casnet (Euclidean) | 25 each | 1.4e-14 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), continuous | PyRQA (single precision, tolerance 1e-5) | 25 | 7.4e-9 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md), continuous | pyunicorn (averages and entropy at 1e-8) | 25 | 1.6e-9 |
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), categorical: `DET`, `NRLINE` | Nestimate `path_counts()` | 40 | 0 |
| `RATIO`, `DIV`, `VENTR` | nonlinearTseries; PyRQA; RecurrenceAnalysis.jl | 25 each | 4.4e-16 (PyRQA 4.6e-8) |
| [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) | crqa `mdcrqa` | 40 | 1.4e-14 |
| [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) with several variables | crqa `mdcrqa`; RecurrenceAnalysis.jl | 30 each | 2.8e-14 |
| [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) | pyunicorn (averages at 1e-7) | 20 | 3e-8 |
| `rqa(group = )` on a split series | crqa on each piece | 30 series, 90 pieces | 1.4e-14 |
| `white_lines(border = "drop")` | crqa | 25 | 1.3e-15 |
| `white_lines(border = "keep")` | PyRQA; pyunicorn (averages at 1e-7) | 25 | 3.1e-15; 3.6e-10 |
| Matrix of the distance plot | [`stats::dist()`](https://rdrr.io/r/stats/dist.html); casnet | 40 | 7.1e-15 |
| [`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md), [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md), [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md) | brute force | 25 | 0 |
| [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md) | Nestimate `passage_time()` | n = 20,000 | below 0.003 |
| All thirteen measures, white lines, windows, target radius | independent full-matrix reference | 360 + 80 + 60 + 80 + 72 + 120 | 5.0e-14 |
| Core measures, further references | rqa-analysis, multiSyncPy, NeuroKit2, AccRQA, pyts, pynamicalsys; rqapp, Chaos01, tseriesChaos, RHRV, rqaem, jointDynamics, eyeprocess, KarsTS; Wallot’s MDRQA and mdcrqa, Richardson’s toolbox; recurrence_cpp | 25 to 45 each | at most 9.1e-13, apart from programs that print 6 digits |

### Windows, lags and direction

| Function | Reference | Configurations | Largest difference |
|----|----|----|----|
| [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) | crqa `wincrqa()` | 30 | 1.4e-14 |
| [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md), [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) weights | crqa `drpfromts()` | 30 | 1.4e-14 |
| [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md) | crqa `windowdrp()`, and `drpfromts()` lag by lag | 36 | 1.4e-16 |
| [`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md) | crqa `wincrqa(trend = TRUE)`; nonlinearTseries | 36; 30 | 3.2e-12 (values up to 2,900); 8.4e-19 |
| [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md) | casnet | 36 | 9.1e-13 |

### Settings

| Function | Reference | Configurations | Largest difference |
|----|----|----|----|
| [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md), mutual information | tseriesChaos `mutual()`; nonlinearTseries `mutualInformation()`, `timeLag()` | 40 | 1.6e-14; same delays |
| `delay(method = "acf")` | nonlinearTseries `timeLag()`; DelayEmbeddings.jl | 30 | 0; curve 1.3e-15 |
| [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) | brute force (all dimensions); nonlinearTseries (dimension 1) | 16 | 1.1e-13 |
| [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) | NeuroKit2 | 20 | 6.8e-13 |
| [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md) | nolitsa; DelayEmbeddings.jl | 20 each | 1.4e-14 |
| [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md), `target_rr` | `stats::quantile(type = 1)`; brute-force order statistic | 40 | 6.1e-16 |

### Tests and intervals

| Function | Reference | Configurations | Largest difference |
|----|----|----|----|
| [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md): Hedges’ g, exact p, bootstrap, interval | effsize, coin, boot | 40 | 2.2e-16 |
| [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md), blocked exact p | brute-force enumeration | 20 | 0 |
| [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md), exact p | brute-force enumeration | 20 | 0 |
| `surrogate(method = "markov")` | brute-force transition class | 8 | same support; uniform (goodness-of-fit p at least 0.36) |
| Fourier, AAFT and IAAFT surrogates | nolitsa on the same random draws | 16 | 1.2e-14 |
| Fourier and AAFT surrogates, as distributions | nonlinearTseries `FFTsurrogate()`; pyunicorn | 400 and 800 surrogates | Kolmogorov-Smirnov p 0.76; 0.18 |
| `interval = "bca"` | boot `boot.ci(type = "bca")` with jackknife influence | 30 + 30 | 0 |
| [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md): line lists, observed values, statistics of supplied resamples | rqaci | 30 plots, 600 resamples | 4.4e-16 |
| [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md), bounds from independent draws | rqaci, 20,000 resamples a side | 6 plots, 48 bounds | within 3.2 standard errors (tolerance 4) |

### Networks and other measures

| Function | Reference | Configurations | Largest difference |
|----|----|----|----|
| [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md), [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md) | pyunicorn; igraph | 20 | 8.4e-14 |
| Betweenness, closeness | igraph; pyunicorn (betweenness) | 20 | 9.1e-13 |
| [`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md), then [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) | sRQA; `rqa_omp` | 30; 36 | 4.4e-16; 0 |
| [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md) | crqa `catH` | 158 | 4.4e-16 |
| [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md) | hrqa | 55 | 1.4e-11 |
| [`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md) | RECLAC | 60 | 3.2e-13 |

The difference of 1.4e-11 for
[`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
arises because hrqa adds 1e-12 inside its logarithms. The comparison
with sRQA uses windows of three values, the only setting at which its
order patterns are usable.

The bounds of
[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
come from random resamples, and two independent sets of resamples do not
agree exactly. The package and rqaci were therefore compared in two
ways. Given the same resamples, the statistics agree to 4.4e-16. With
20,000 independent resamples a side, the largest of the 48 differences
between bounds is 3.17 standard errors of the difference, or 2.2% of the
width of the interval.

## The full-matrix reference and invariants

The independent reference is written in base R and is never shipped. It
normalizes and embeds the series with explicit indexing, builds the
whole distance and recurrence matrix, reads the line lengths along every
diagonal and column, and computes each measure from its definition in
Marwan et al. (2007). It starts from a plot of five points computed by
hand.

This reference found one defect in the package. A Theiler window at
least as wide as the plot stopped with an R error, and one short
sequence stopped the whole call. Since version 0.1.9 such a plot is
empty, with a recurrence rate of 0 and the other measures `NA`.

A third file checks properties that need no reference: what must stay
the same, or change in a known way, when the input is transformed.

| Property | Inputs |
|----|----|
| Invariance to a shift and rescaling of the series under `normalize` | 120 |
| Scale and shift under `rescale` and `target_rr` | 120 |
| Relabelling of the states | 90 |
| Symmetry, and exchange of the two series of a pair | 120 |
| Time reversal | 120 |
| Monotonicity in the radius, and bounds | 100 |
| Monotonicity in the Theiler window and the minimum line length | 80 |
| A Theiler window of 1 and the main diagonal | 100 |
| Identities between functions, such as a window as long as the series | 60 |
| A fit split by group equals separate fits | 30 |
| Row order and time formats | 30 |

Random configurations do not reach every case. A code review of the
eight functions added in version 0.1.10 found 12 defects in edge cases
that the random comparisons could not see: empty input, a single bin,
counts that overflow and undefined windows.

## Calibration on simulated data

Three tests were also run on simulated data with a known truth, at a
nominal level of 0.05.

| Function | False-positive rate | Power |
|----|----|----|
| [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md), cross edges | 0.049 to 0.055 | 0.85 (fidelity 0.3, n = 60) to 1.00 |
| `surrogate(method = "markov")`, `DET` | 0.050 | 1.00 (second-order chains) |
| [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) | 0.03 | not reported; coverage of the 95% interval 0.92 to 0.94 |

## A check in miniature

Two series that differ only in their unit should give the same measures.
The first series is in decimals with a radius of 0.2, and the second is
the same series times ten with a radius of 2.

\
`decimals`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``0.2``, ``0.9``, ``1.1``)``, radius ``=`` ``0.2``)`\
`decimals`\
`#>  unit n    RR   DET NRLINE maxL    L ENTR rENTR    LAM   TT maxV RATIO  DIV VENTR`\
`#>     1 4 50.00 50.00      1    4 4.00    0    NA 100.00 2.00    2  1.00 0.25     0`\
`tenfold`` ``<-`` `[`rqa`](https://pak.dynasite.org/DynRQA/reference/rqa.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``2``, ``9``, ``11``)``, radius ``=`` ``2``)`\
`tenfold`\
`#>  unit n    RR   DET NRLINE maxL    L ENTR rENTR    LAM   TT maxV RATIO  DIV VENTR`\
`#>     1 4 50.00 50.00      1    4 4.00    0    NA 100.00 2.00    2  1.00 0.25     0`

Both give a recurrence rate of 50. A plain comparison of each distance
with the radius gives 37.5 for the first series, because 1.1 - 0.9 is
stored as slightly more than 0.2. Since version 0.1.9 a distance that
exceeds the radius only by rounding error counts as within it, with a
relative margin of about 1.5e-8. Results on data without such ties are
unchanged.

## Conventions that differ between implementations

Two correct programs can return different numbers for the same input.
Each comparison maps the convention of the reference onto the settings
of DynRQA before the values are compared. Precision differs as well:
PyRQA computes in single precision by default, and so do the embedding
of pyunicorn and the distances of rqa-analysis.

| Convention | Implementations | DynRQA |
|----|----|----|
| Denominator of the recurrence rate under a Theiler window | crqa divides by all cells. rqa-analysis, multiSyncPy, RecurrenceAnalysis.jl, NeuroKit2, Chaos01, Richardson’s toolbox and `crqa(rr_denom = "valid")` divide by the cells outside the band | All cells |
| Standard deviation in z-scores | rqa-analysis and multiSyncPy use the population value | The sample value |
| Unit of entropy | Nats in crqa, RecurrenceAnalysis.jl, NeuroKit2, AccRQA and pynamicalsys. Bits in rqa-analysis, Wallot’s MDRQA, Richardson’s toolbox, rqaem and hrqa | Nats |
| Vertical lines in cross plots | They run along the other series in RecurrenceAnalysis.jl, rqa-analysis, casnet, Wallot’s mdcrqa, sRQA and eyeprocess. crqa has the orientation of DynRQA | Along `y`, with `x` fixed |
| Threshold | multiSyncPy, pyts and pynamicalsys require a distance below the radius. RecurrenceAnalysis.jl, NeuroKit2, rqa-analysis and AccRQA accept a distance equal to it | A distance equal to the radius recurs |
| White lines at the border | crqa drops the lines that touch the border of the plot. PyRQA and pyunicorn keep them | Both, through `border` |
| TREND | crqa and nonlinearTseries use a least-squares slope and agree exactly. sRQA and RecurrenceAnalysis.jl centre it half a step away and agree with each other. The border left out also differs | The least-squares definition |
| Determinism per state | casnet counts the lines inside the plot of one state | The points of a state on the lines of the whole plot. Points, `LAM` and `TT` agree with casnet |
| Mean and longest line | multiSyncPy counts every line, including those below the minimum length | Lines of at least the minimum length. The comparison sets the minimum to 1 |
| Line of identity | RecurrenceAnalysis.jl has a default Theiler window of 1, NeuroKit2 excludes the main diagonal, and casnet removes it for auto plots by default | Kept (`theiler = 0`) |
| Plot with no line of the minimum length | pyunicorn reports 0 for `L`, `ENTR` and `TT` | `NA` |
| Equally near neighbours in Cao’s method | The method does not say which to take | The earlier point. The NeuroKit2 comparison covers the dimensions where every nearest neighbour is unique |

## Defects found in reference implementations

The comparisons also exposed errors in the references. Each was read
from the source of the reference or established by a run. A reference
with a defect is still used where it is correct.

| Implementation | Defect | Consequence |
|----|----|----|
| casnet 0.6.0 | Drops diagonals on cross plots with more rows than columns. The rate of `rp_diagProfile` is wrong for unequal lengths. The bootstrap interval (`Nboot`) does not run. With a Theiler window of 2 or more it removes one band pair more than it blanks | Not a reference for tall cross plots or for bootstrap intervals |
| `rqa_omp` | Misses lines that reach the border of the plot. A bracket error affects its maximum and minimum norms with several columns | Not a reference at the borders of the plot |
| rqapp 1.0 | Counts padding rows as recurrent when the embedding dimension is above 1. Two pairs of options give the same result because of a `switch` without [`break`](https://rdrr.io/r/base/Control.html) | Used at its simplest settings |
| Chaos01 1.2.1 | Vertical lines are right only with a Theiler window of 0 and dimension 1 | Used at its simplest settings |
| crqa 2.1.0 | Under the maximum norm a missing point recurs with every point (a recurrence rate of 68 against 32). `piecewiseRQA` skips empty blocks | Missing values are compared under the Euclidean and Manhattan norms |
| nonlinearTseries | In Cao’s method the neighbours are found by Euclidean distance and the separation is measured with the maximum norm | Compared at dimension 1, where the two agree |
| pyunicorn 1.0.0 | Mean line lengths and entropy are slightly off: an exact mean of 2.658730158730159 comes back as 2.658730158677406. Its line histograms are exact | Averages compared at 1e-7 or 1e-8 |
| NeuroKit2 0.3.0 | Vertical and white lines are read from one triangle of the plot. The second false-neighbour test uses the maximum norm, where the published criterion is Euclidean | Not a reference for these quantities |
| RecurrenceAnalysis.jl 2.1.4 | [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) with a Theiler window of 0 fails on Julia 1.13.4. `JointRecurrenceMatrix(R1, R2)` fails | Compared with a Theiler window of 1 |
| DelayEmbeddings.jl 2.9.0 | `delay_afnn` fails on duplicate values and divides by N - 1 | Cao’s statistic is compared with the denominator mapped |
| tseries | `surrogate(fft = TRUE)` does not preserve the Fourier amplitudes | Not a reference for surrogates |
| TimeseriesSurrogates.jl 2.8.0 | `AAFT()` omits the Gaussian rank step of the published algorithm | Not a reference for AAFT |
| rqaci | Resamples with no line stay in its percentiles as the largest values. The default level in the code differs from the help | DynRQA leaves such resamples out and reports how many remain |

`false.nearest()` of tseriesChaos and `optimizeParam()` of crqa
implement different algorithms from those in DynRQA and are not
comparable.

## What is not built, and why

Each method below was considered and left out.

| Method | Reason |
|----|----|
| Fixed amount of neighbours (FAN) threshold | It needs a radius per point and gives an asymmetric plot, while the measures, the network and the plots assume a symmetric one. pyunicorn and RECLAC agree exactly on 7 configurations without tied distances. On 4 configurations with ties no two packages agree |
| Twin surrogates | One implementation of the algorithm runs (pyunicorn, maximum norm, threshold in single precision). `PseudoPeriodicTwin` in TimeseriesSurrogates.jl is a different method |
| Corridor threshold | The recurrence-plot website states that it is unsuitable for quantification |
| Recurrence times (MRT, RTE, NMPRT) | The two references, sRQA and RecurrenceAnalysis.jl, disagree in 25 of 25 series |
| Determinism and line length per diagonal | Only the CRP Toolbox has it, and MATLAB is not available |
| Recurrence microstates | The published measures are sampled approximations |
| Velocity and other pre-transforms | The package never alters the data it is given. A first difference is taken before the call |
| Upper against lower asymmetry | casnet is the only reference, and the quantity is the difference of the two sides of [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md) |
| RPDE, line of synchrony, perpendicular plots | No reference runs on the development machine |

Recurrence time entropy as pynamicalsys defines it equals the `WENTR`
column of `white_lines(border = "drop")` exactly. The second definition
of TREND was left out as well.

The FAN threshold and twin surrogates were examined in detail before the
decision. For the FAN threshold, the same nominal rate of 0.10 on a
series of 120 points gives 11 neighbours in pyunicorn, 12 in RECLAC and
13 in RecurrenceAnalysis.jl. For twin surrogates, a short reference
written for the assessment reproduced 240 surrogates of pyunicorn with a
largest difference of 0 when both were given the same random numbers.
That reference is the package author’s own, so pyunicorn remains the
single independent implementation. The text of the original paper was
not read.

## What is not covered

The coverage matrix lists 205 combinations of a function with an
argument, an input type or a missing-value case. It was written for
version 0.1.8, so the eight functions added in version 0.1.10 are
outside it. Of the 205 rows, 54 were covered at the start, 24 were
extended, 108 were added and 18 have no check. One added check failed
and exposed the Theiler window defect described above.

| Not covered | Rows | Reason |
|----|----|----|
| [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) on `netobject_group` and `nestimate_data` input | 2 | No object of these classes was built |
| `group` with several columns; [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md) grouped by another unit column; `windowed(step = NULL)`; the `unit` filters; `line_lengths(type = "vertical")` | 6 | Selection or labelling with no formula behind it |
| `time`, `session` and group labels of pairs in [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) | 1 | The same resolver is checked for [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md). Pairs are checked with `order` only |
| Random p-values of [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) and [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md) | 2 | A Monte Carlo p-value has no exact reference. Reproducibility under a seed is checked |
| `diagonal_profile(target_rr = )`, [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md) on a long log with teams, continuous [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) | 3 | The lag-recurrence code is checked for continuous data with a fixed radius. [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md) was compared for categorical data only. The team path is checked for reproducibility only |
| [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) on a series with missing values | 1 | tseriesChaos and nonlinearTseries do not accept missing values |
| [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) on units shorter than the window | 1 | A warning path |
| Plot and print methods | 2 | Visual output has no numerical reference. Printed output has snapshots in the shipped tests |

Further limits:

- **IAAFT surrogates:** they equal those of nolitsa exactly from the
  same starting shuffle. Against TimeseriesSurrogates.jl the
  distribution of the lag-1 autocorrelation is close, with
  Kolmogorov-Smirnov p-values of 0.005 and 0.07 on two series. The cause
  was not established.
- **One reference only:**
  [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)
  is checked against crqa alone and
  [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
  against casnet alone. The tables above list one reference for
  [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md),
  [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md),
  [`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)
  and
  [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
  as well.
- **Bootstrap bounds:** two independent sets of resamples cannot agree
  exactly, so the bounds of
  [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
  are compared within a statistical tolerance.
- **R versions:** the reference implementations are installed under R
  4.6.2 on the development machine. The shipped tests run under R 4.5.2
  on the checking machine and have never run under R 4.6.2.

## Running the checks

The equivalence suite lives in a folder outside the built package and is
switched on by an environment variable. A full run takes about 30
minutes.

``` bash
DYNRQA_EQUIV_TESTS=true Rscript -e 'pkgload::load_all("."); testthat::test_dir("local_testing_and_equivalence", load_package = "none")'
```

The suite needs every reference implementation listed above, with Python
3.12, Julia 1.13.4 and GNU Octave 11.3.0, and the two C++ programs
compiled from source. None of them is a dependency of DynRQA, which
imports base R only. The tests shipped with the package use small data
and hand-computed values and need none of the references.

## References

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.

Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
bounds of recurrence-based complexity measures. *Physics Letters A,
373*(26), 2245-2250.
