# Changelog

## DynRQA 0.1.14

- New argument `non_recurrent` in
  [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
  [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md),
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md),
  [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md),
  [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
  and
  [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md):
  states of categorical data that never recur, such as silence in a
  communication log (Landfair et al. 2026) or the states outside the
  question in a coded conversation (Duong et al. 2024). Their positions
  are kept and treated as missing, so the time axis is unchanged. In
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) a time point
  is set aside when every variable is in such a state; in
  [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) each
  variable is treated separately.

- New
  [`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md)
  unfolds a log of events with a start and a duration into a series with
  one state per time step, for a team (who is active) or for each actor.

- New dataset `meeting_turns`: the 2,109 timed speech turns of a team of
  four in its four meetings, from the AMI Meeting Corpus (Carletta 2007;
  CC BY 4.0). It is the example of
  [`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md).

- New
  [`shared_embedding()`](https://pak.dynasite.org/DynRQA/reference/shared_embedding.md)
  reduces the delays of
  [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) and
  the dimensions of
  [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
  of several series to one delay and one dimension, by the mean, the
  largest value or the median (McCamley et al. 2017; Wallot & Leonardi
  2018; Likens et al. 2026).

- New
  [`outcome_correlations()`](https://pak.dynasite.org/DynRQA/reference/outcome_correlations.md)
  correlates the measures of a result with an outcome measured once per
  unit, with the interval and the test of
  [`cor.test()`](https://rdrr.io/r/stats/cor.test.html). Units that
  share a value of `by` are averaged first, and pairs that share a
  participant are given without a test.

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of
  [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) and
  of [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
  takes `log = TRUE` for logarithmic axes, on which Webber and
  Zbilut (2005) look for the linear scaling region of the recurrence
  rate and the first minimum of the determinism.

- The help page of
  [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) describes
  how to enter a circular variable, as its cosine and sine (Hall et
  al. 2023).

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
  tables of twelve more verbs:
  [`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
  (one bar per state),
  [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
  (the range of the recurrence times of each state, with the median),
  [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md)
  (the address of every position),
  [`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)
  (recurrence by distance from the main diagonal, with the fitted line),
  [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
  (the number of white lines of each length),
  [`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md)
  (lacunarity by box size),
  [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)
  (one bar per pair),
  [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md)
  and
  [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
  (estimates with intervals),
  [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md),
  [`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md)
  (the share of each pattern) and
  [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md)
  (a grid of windows and lags). The tables stay plain data frames;
  `unit` picks the unit to draw.

- Recurrence plots with `style = "sequence"` or `"states"` name the
  states in a key and draw the sequences in line with the cells. A state
  now has the same colour in every unit of a fit, and nine states have
  nine colours; before, each unit numbered its states by first
  appearance and the ninth state repeated the colour of the first.

- Shorter names, each with its full name kept as an alias of the same
  function on the same help page, so existing code runs unchanged:

  | New name | Full name (alias) |
  |----|----|
  | [`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) | [`cross_rqa()`](https://pak.dynasite.org/DynRQA/reference/cross.md) |
  | [`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) | [`md_rqa()`](https://pak.dynasite.org/DynRQA/reference/md.md) |
  | [`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) | [`joint_rqa()`](https://pak.dynasite.org/DynRQA/reference/joint.md) |
  | [`windowed()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) | [`window_rqa()`](https://pak.dynasite.org/DynRQA/reference/windowed.md) |
  | [`surrogate()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md) | [`surrogate_rqa()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md) |
  | [`compared()`](https://pak.dynasite.org/DynRQA/reference/compared.md) | [`compare_rqa()`](https://pak.dynasite.org/DynRQA/reference/compared.md) |
  | [`varied()`](https://pak.dynasite.org/DynRQA/reference/varied.md) | [`sensitivity_rqa()`](https://pak.dynasite.org/DynRQA/reference/varied.md) |
  | [`bootstrapped()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md) | [`bootstrap_rqa()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md) |
  | [`delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) | [`estimate_delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md) |
  | [`embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) | [`estimate_embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md) |
  | [`radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) | [`choose_radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md) |
  | [`lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md) | [`recurrence_lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md) |
  | [`lags()`](https://pak.dynasite.org/DynRQA/reference/lags.md) | [`lag_recurrence()`](https://pak.dynasite.org/DynRQA/reference/lags.md) |
  | [`state_measures()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md) | [`state_recurrence()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md) |
  | [`heterogeneous()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md) | [`heterogeneous_recurrence()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md) |

  No name ends in `_rqa` or begins with a verb, and “recurrence” is only
  ever a prefix
  ([`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md),
  [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md),
  [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md),
  [`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md)).
  The new names avoid functions of other packages:
  [`window()`](https://rdrr.io/r/stats/window.html) of stats,
  `bootstrap()` and `compare()` of tna, `sensitivity()` of latents,
  `trend()` of tsn, `states()` of VaSSTra and `heterogeneity()` of
  idiographic. Entries below use the names of their time.

- The dataset `saqrsteps` is now `step_data`. The earlier name remains,
  as the same dataset on the same help page.

- [`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
  is a generic, so it works beside the
  [`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
  of latents: with both packages attached, either function returns the
  tables of a result of either package, whichever was attached last.

- Results keep their classes and store their tables separately. The new
  `get_results(fit)` returns the same tidy data frame as `summary(fit)`.
  Use `get_results(fit, what = "lines")` for line lengths or
  `what = "all"` for a named list of tables.

- Printing a result starts with the column names of its primary table. A
  team network shows its edges. Data frames from
  [`summary()`](https://rdrr.io/r/base/summary.html),
  [`get_results()`](https://pak.dynasite.org/DynRQA/reference/get_results.md)
  and table verbs print the same way, with all columns together. Empty
  tables show only the column names.

- By default, tables of up to 20 rows print in full. Longer tables show
  the first 10 rows and the number left. Use
  `print(summary(fit), n = Inf)` to show the full primary table.

- In tables with one measure per row, integer counts (`NRLINE`, `maxL`,
  `maxV`, `NWLINE`, `maxW`) print without decimals.

- [`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md),
  [`radius_curve()`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md)
  and
  [`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md)
  return a table without rows for an empty `unit`; they failed with an
  unclassed error.

## DynRQA 0.1.13

- New verbs
  [`surrogate_draws()`](https://pak.dynasite.org/DynRQA/reference/surrogate_draws.md)
  (every surrogate’s value per unit and measure, including undefined
  draws) and
  [`radius_curve()`](https://pak.dynasite.org/DynRQA/reference/radius_curve.md)
  (recurrence rate at every distinct radius, with the fit’s mask and tie
  margin). In 0.1.13, printing a
  [`surrogate_rqa()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md)
  or
  [`choose_radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md)
  result included a pointer to the corresponding verb.
- A surrogate plot whose observed value is undefined draws the null
  distribution without a mark.
- [`state_recurrence()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
  no longer fails when embedding leaves no complete state (0.1.12
  regression); its empty table has typed columns.
- `rescale = "max"` with no defined distance raises
  `dynrqa_constant_series` again (0.1.12 reported it as an infinite
  distance).

## DynRQA 0.1.12

Fixes from a code review. Results change in the cases listed; results on
ordinary data are unchanged unless stated.

- [`estimate_delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md)
  (AMI) now uses the standard empirical mutual information with separate
  marginals for the two ends of each lag (Fraser & Swinney 1986). It
  used one marginal for both, which could give log(2) where the value
  is 0. AMI values change, and so do some chosen delays (one of ten
  units in `regulation_diary`). tseriesChaos and nonlinearTseries keep
  the one-marginal form.
- Euclidean and Manhattan distances are computed with scaling for very
  large or very small differences: `rqa(c(0, 1e-200), radius = 0)` gave
  RR 100 and now gives 50. A target recurrence rate selects only finite
  distances, and cell counts are doubles.
- [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md)
  node recurrence uses the calibrated radius (it used radius 0 under
  `target_rr`). A pair with no overlapping lag has an undefined peak
  (lag `NA`) and no test. Such edges are not drawn. The `surrogates`
  column reports the number used.
- [`compare_rqa()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
  withholds p-values and intervals, with a `dynrqa_dependent_units`
  warning, when cross-recurrence pairs share a participant and no
  independent block is given. `block` now accepts a unit column such as
  `"team"`. Tables gain `n_blocks_a` and `n_blocks_b`; intervals and
  tests need two independent blocks per group.
- Long data: a missing or infinite timestamp, or a missing team, stops
  the call with a classed error; events were dropped silently. Actor and
  session values that pasted to the same text are kept apart.
- [`joint_rqa()`](https://pak.dynasite.org/DynRQA/reference/joint.md): a
  radius vector must have one value or one per variable (it was
  recycled). Two matrices given as `data` and `y` are read like
  [`cross_rqa()`](https://pak.dynasite.org/DynRQA/reference/cross.md)
  reads them.
- New verb
  [`joint_radii()`](https://pak.dynasite.org/DynRQA/reference/joint_radii.md):
  radius, scale and target per unit and variable.
- [`sensitivity_rqa()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
  refuses grid values that are not whole numbers or are out of range
  (`embed = 1.9` ran as 1), and recalibrates joint target radii when the
  Theiler window changes.
- [`state_recurrence()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
  and
  [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
  refuse joint fits with a classed error; shares with no recurrence are
  `NA`; an empty
  [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
  table keeps its columns.
- [`compare_rqa()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
  and
  [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md)
  refuse empty or repeated `measures` and a measure used as `group`.
- Plots with no rows or only non-finite values raise
  `dynrqa_nothing_to_plot`.

## DynRQA 0.1.11

- New dataset `regulation_diary`: six self-report scales answered by ten
  learners on 78 or 79 occasions, with pseudonyms in place of the
  participants.
- The help pages are rewritten in one layout: each page describes the
  method, lists the columns of the returned table and the conditions it
  raises, and gives full references. Statements that did not match the
  functions are corrected (the thirteen measures of
  [`sensitivity_rqa()`](https://pak.dynasite.org/DynRQA/reference/varied.md),
  the inputs of
  [`surrogate_rqa()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md),
  the columns of
  [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md),
  [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md)
  and
  [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md),
  the undefined ratios of
  [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md)).
- Tutorials in `Tutorial_docs/`: an individual series, one long series,
  several series, categorical sequences, the structure of the plot, how
  the package is validated, and choosing an analysis. The chapter
  reproduction now includes
  [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md).

## DynRQA 0.1.10

- New verbs, each checked against a reference implementation:
  - [`recurrence_trend()`](https://pak.dynasite.org/DynRQA/reference/recurrence_trend.md):
    TREND, the paling of the plot away from the main diagonal
    (least-squares definition; crqa, nonlinearTseries).
  - [`window_profile()`](https://pak.dynasite.org/DynRQA/reference/window_profile.md):
    the diagonal recurrence profile in sliding windows (crqa
    `windowdrp`).
  - [`anisotropy()`](https://pak.dynasite.org/DynRQA/reference/anisotropy.md):
    horizontal against vertical line structure of a cross plot (casnet).
  - [`order_patterns()`](https://pak.dynasite.org/DynRQA/reference/order_patterns.md):
    order patterns of a continuous series, so that
    `rqa(order_patterns(x), type = "categorical")` is order-pattern
    recurrence (sRQA, RQA_OpenMP).
  - [`block_entropy()`](https://pak.dynasite.org/DynRQA/reference/block_entropy.md):
    the entropy of the blocks of a categorical plot, crqa’s `catH`
    (Leonardi 2018).
  - [`heterogeneous_recurrence()`](https://pak.dynasite.org/DynRQA/reference/heterogeneous.md):
    how a sequence returns to each state (Yang & Chen 2014; hrqa).
  - [`recurrence_lacunarity()`](https://pak.dynasite.org/DynRQA/reference/lacunarity.md):
    how unevenly recurrences fill the plot (Braun et al. 2021; RECLAC).
  - [`bootstrap_rqa()`](https://pak.dynasite.org/DynRQA/reference/bootstrapped.md):
    confidence intervals for the measures of one plot by resampling its
    lines (Schinkel et al. 2009; rqaci).
- A sequence with no observed value is left out with a warning; it used
  to stop the call (for example two rows of Nestimate’s `trajectories`).
- [`window_rqa()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
  gives `NA` measures, with a warning, for a window in which the
  distance rescaling is undefined; it used to stop.
- Recurrence networks walk the graph once for path lengths, components
  and centralities.
- Two states whose labels would read the same are kept apart.

## DynRQA 0.1.9

- A distance that exceeds the radius only by rounding error now counts
  as within it (a relative margin of about 1.5e-8). Decimal values are
  not stored exactly, so a pair exactly at the radius on paper could
  fall on either side: `rqa(c(0, 0.2, 0.9, 1.1), target_rr = 30)` gave a
  recurrence rate of 37.5, and the same series times 10 gave 50. Both
  now give 50. Results on data without such ties are unchanged.
- A Theiler window at least as wide as the plot gives an empty plot (RR
  0, the other measures `NA`). It used to stop with an R error, and one
  short sequence stopped the whole call.
- The local equivalence suite grew from 15 to 31 files (180 tests) with
  23 more reference implementations in R, Python, Julia, Octave and C++.

## DynRQA 0.1.8

- The repository carries its test configuration (`.mini-ci`).
  `R CMD check --as-cran` gives no errors or warnings.

## DynRQA 0.1.7

- Tests only: the error tests follow the new `group` behaviour, and the
  Cao test expects its warning. The shipped suite passes (280
  expectations).

## DynRQA 0.1.5

- `value =` now comes right after `action =` in every verb that reads
  data, so the two names for the same column sit together. Calls that
  pass `time` or a later argument by position need the name.

## DynRQA 0.1.6

- Fixes found in a review of 0.1.4 and 0.1.5:
  - [`sensitivity_rqa()`](https://pak.dynasite.org/DynRQA/reference/varied.md)
    on a
    [`joint_rqa()`](https://pak.dynasite.org/DynRQA/reference/joint.md)
    result now applies a varied `radius` or `target_rr`; it used to
    repeat the original result.
  - The Markov surrogate and group labels no longer confuse two
    different combinations of values whose text happens to join to the
    same string.
  - The key of the distance plot shows the share of all cells at or
    below each boundary, which is the recurrence rate at that radius.
  - [`state_recurrence()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md)
    and
    [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md)
    accept a unit with no observed state;
    [`window_rqa()`](https://pak.dynasite.org/DynRQA/reference/windowed.md)
    refuses joint results with a clear error; plots of a measure that is
    undefined everywhere stop with a clear error.
  - Sequence and state plots restore the caller’s panel layout. Pair
    labels are unique.
    [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
    no longer mistakes very small values for a constant series.
- Help pages are rendered with markdown, so references to other
  functions are links.

## DynRQA 0.1.4

- Grammar:
  - `group =` now analyses by group in
    [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), the
    estimation verbs and
    [`md_rqa()`](https://pak.dynasite.org/DynRQA/reference/md.md)/[`joint_rqa()`](https://pak.dynasite.org/DynRQA/reference/joint.md)
    without `team`: each actor and session of a long log is split into
    one sequence per group value, in one call. A group that is constant
    within a sequence only labels it, as before. Pairs and teams are not
    split, and a group value that returns after another within a
    sequence is an error.
  - `value =` is accepted in place of `action =` on every verb that
    reads data.
  - [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md):
    one row per group and measure (mean, SD, bootstrap interval).
  - `cross_rqa(X, y = Y)` with two tables gives multidimensional
    cross-recurrence (Wallot 2019).
- Measures: `RATIO`, `DIV` and `VENTR` in the RQA measure tables;
  [`white_lines()`](https://pak.dynasite.org/DynRQA/reference/white_lines.md)
  for white vertical lines, with the border convention of crqa or of
  PyRQA and pyunicorn.
- Settings:
  [`false_neighbors()`](https://pak.dynasite.org/DynRQA/reference/false_neighbors.md)
  (Kennel et al. 1992); `estimate_delay(method = "acf")`, whose summary
  has an `acf` column, with
  [`autocorrelation()`](https://pak.dynasite.org/DynRQA/reference/autocorrelation.md)
  for the curve.
- Inference: Fourier, AAFT and IAAFT surrogates in
  [`surrogate_rqa()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md);
  `interval = "bca"` in
  [`compare_rqa()`](https://pak.dynasite.org/DynRQA/reference/compared.md)
  and
  [`group_measures()`](https://pak.dynasite.org/DynRQA/reference/group_measures.md).
- Networks: betweenness and closeness per node in
  [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md).
- Plots: `style = "distance"` (the unthresholded recurrence plot) and
  `style = "difference"`, drawn in colour steps set by `scale`, `breaks`
  and `colors`; `point_size` for long series.
- Data: `saqrsteps`, 861 days of step counts.
- This release introduced a default preview of 10 rows and
  `print(summary(fit), n = Inf)` to show all rows.
- `joint_rqa(y = )` refuses `action`, `value` and `team`, as
  `cross_rqa(y = )` does.
- Categorical rows are keyed by codes, so no character inside a value
  can make two different rows recur.
- New checks against crqa 2.1.0, nonlinearTseries, PyRQA, pyunicorn,
  nolitsa, RecurrenceAnalysis.jl, DelayEmbeddings.jl, igraph and boot.

## DynRQA 0.1.3

- [`recurrence_network()`](https://pak.dynasite.org/DynRQA/reference/recurrence_network.md)
  and
  [`recurrence_nodes()`](https://pak.dynasite.org/DynRQA/reference/recurrence_nodes.md):
  recurrence networks of continuous results (Marwan et al. 2009; Donner
  et al. 2010): density, transitivity, clustering, path length,
  assortativity, components, and degree and local clustering per time
  point.
- Recurrence plots redrawn: a clean default, plus `style = "sequence"`
  (the sequence along both axes) and `style = "states"` (cells coloured
  by the recurring state).
- [`estimate_embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
  documents its tie rule (earlier point) and is checked against
  NeuroKit2.

## DynRQA 0.1.2

- Choosing settings:
  - [`estimate_delay()`](https://pak.dynasite.org/DynRQA/reference/delay.md)
    and
    [`mutual_information()`](https://pak.dynasite.org/DynRQA/reference/mutual_information.md):
    average mutual information, delay at the first minimum (Fraser &
    Swinney 1986).
  - [`estimate_embedding()`](https://pak.dynasite.org/DynRQA/reference/embedding.md)
    and
    [`cao_statistics()`](https://pak.dynasite.org/DynRQA/reference/cao_statistics.md):
    Cao’s (1997) method, maximum norm.
  - [`choose_radius()`](https://pak.dynasite.org/DynRQA/reference/radius.md)
    and the `target_rr =` argument of every verb that takes a radius: a
    fixed recurrence rate (Kraemer et al. 2018).
- [`joint_rqa()`](https://pak.dynasite.org/DynRQA/reference/joint.md):
  joint recurrence plots with a radius per variable (Romano et
  al. 2004).

## DynRQA 0.1.1

- First version.
  - Recurrence quantification:
    [`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
    [`cross_rqa()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
    [`md_rqa()`](https://pak.dynasite.org/DynRQA/reference/md.md).
  - Lead and lag:
    [`diagonal_profile()`](https://pak.dynasite.org/DynRQA/reference/diagonal_profile.md),
    [`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md),
    [`team_network()`](https://pak.dynasite.org/DynRQA/reference/team_network.md).
  - Dynamics and inference:
    [`window_rqa()`](https://pak.dynasite.org/DynRQA/reference/windowed.md),
    [`surrogate_rqa()`](https://pak.dynasite.org/DynRQA/reference/surrogate.md),
    [`compare_rqa()`](https://pak.dynasite.org/DynRQA/reference/compared.md),
    [`sensitivity_rqa()`](https://pak.dynasite.org/DynRQA/reference/varied.md).
  - States:
    [`state_recurrence()`](https://pak.dynasite.org/DynRQA/reference/state_measures.md),
    [`recurrence_times()`](https://pak.dynasite.org/DynRQA/reference/recurrence_times.md).
- Checked against crqa, nonlinearTseries, casnet, PyRQA, pyunicorn,
  boot, coin and effsize; see README.
