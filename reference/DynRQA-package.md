# Recurrence Quantification Analysis of Sequences, Dyads and Teams

DynRQA is an R package for recurrence quantification analysis (RQA) of
categorical and continuous sequences. It describes the temporal
structure of a sequence through its returns to earlier states, the
structure that two sequences share, and the joint dynamics of the
members of a team or of several variables.

The package combines these analyses with tools for choosing their
settings, for describing the recurrence plot in more detail, and for
assessing uncertainty, significance and robustness. Data are supplied in
the long format of the transition network packages, with columns for
actor, action, time, session and order, and every table is returned as a
tidy data frame.

## Details

A recurrence plot marks every pair of time points at which a sequence is
in the same state. For categorical data, two states recur when they
match. For continuous data, two points recur when their distance is
within a radius. The recurrence measures summarize the recurrent points
and the diagonal and vertical lines that they form (Webber & Zbilut
1994; Marwan et al. 2007). The measures are computed in base R without
constructing the full recurrence matrix.

The data are analysed as supplied. Repeated states and the line of
identity are retained, because the Theiler window defaults to 0, and a
missing value within a sequence remains a position at which nothing
recurs.
[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
excludes the line of identity, because its measures are defined without
self-loops.

## Recurrence analyses

Use [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for
single sequences and
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) for
pairs of sequences.
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) analyses
several variables or team members as one multidimensional sequence, and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) analyses
them with a separate radius for each variable.
[`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
describes lead and lag within pairs, and
[`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
follows the profile in sliding windows.
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
represents a team as a directed network of lagged recurrence.

## Choosing the settings

[`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) and
[`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
guide the time-delay embedding of continuous data, and
[`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
provides an alternative test for the dimension.
[`shared_embedding()`](https://pak.dynasite.org/DynRQA/reference/shared_embedding.md)
reduces the estimates of several series to one delay and one dimension.
[`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md)
determines the radius for a target recurrence rate.
[`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)
converts a continuous series into order patterns, which require no
radius.

## Preparing the data

[`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md)
unfolds a log of timed events into a regularly sampled series of states.
The argument `non_recurrent` of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) and the
other analyses names states that never recur, such as silence.

## Describing the plot

[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
and
[`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
describe the lines of a recurrence plot.
[`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
describes its drift, and
[`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)
describes its gaps.
[`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
represents the plot as a network, and
[`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
compares the two directions of a cross-recurrence plot.
[`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
follows the measures along a sequence.

For categorical data,
[`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
and
[`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
describe recurrence state by state.
[`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
and
[`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md)
provide further measures for such data.

## Uncertainty, tests and comparison

[`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
provides confidence intervals for the line measures of one plot, and
[`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
tests measures against surrogate sequences.
[`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
summarizes groups of units, and
[`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
compares them.
[`outcome_correlations()`](https://pak.dynasite.org/DynRQA/reference/outcome_correlations.md)
relates the measures to an outcome of the units.
[`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
repeats an analysis over alternative settings.

## Interpretation and assumptions

The measures depend on the radius, the embedding, the minimum line
lengths, the Theiler window and the length of the sequence. Consult the
page of each function for its definitions and conventions. Measures of
sequences of unequal length, or measures obtained with different
settings, are not directly comparable. A surrogate test refers to the
null hypothesis that the surrogates represent. Lead and lag describe the
timing of shared states and do not establish influence between
sequences.

## Getting started

Printing a result shows its primary table, starting with the column
names. [`summary()`](https://rdrr.io/r/base/summary.html) returns the
full primary table as a tidy data frame.
[`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
returns any table by name, including those available through
[`line_lengths()`](https://pak.dynasite.org/DynRQA/reference/line_lengths.md)
and [`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md).
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws one view
per call. The examples use four bundled datasets,
[group_regulation_long](https://pak.dynasite.org/DynRQA/reference/group_regulation_long.md),
[step_data](https://pak.dynasite.org/DynRQA/reference/step_data.md),
[regulation_diary](https://pak.dynasite.org/DynRQA/reference/regulation_diary.md)
and
[meeting_turns](https://pak.dynasite.org/DynRQA/reference/meeting_turns.md).

## References

Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
237-329.
[doi:10.1016/j.physrep.2006.11.001](https://doi.org/10.1016/j.physrep.2006.11.001)

Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
cross-recurrence quantification analysis (CRQA),
diagonal-cross-recurrence profiles (DCRP), and multidimensional
recurrence quantification analysis (MdRQA): A tutorial in R. *Frontiers
in Psychology, 9*, Article 2232.
[doi:10.3389/fpsyg.2018.02232](https://doi.org/10.3389/fpsyg.2018.02232)

Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
physiological systems and states using recurrence plot strategies.
*Journal of Applied Physiology, 76*(2), 965-973.
[doi:10.1152/jappl.1994.76.2.965](https://doi.org/10.1152/jappl.1994.76.2.965)

## Author

**Maintainer**: Mohammed Saqr <saqr@saqr.me> \[copyright holder\]

Authors:

- Mohammed Saqr <saqr@saqr.me> \[copyright holder\]
