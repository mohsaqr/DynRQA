# DynRQA 0.1.5

* `value =` now comes right after `action =` in every verb that reads data, so the two names for the same column sit together. Calls that pass `time` or a later argument by position need the name.

# DynRQA 0.1.4

* Grammar:
  - `group =` now analyses by group: each actor and session is split into one sequence per group value, in one call. A group that is constant within a sequence only labels it, as before.
  - `value =` is accepted in place of `action =` on every verb that reads data.
  - `group_measures()`: one row per group and measure (mean, SD, bootstrap interval).
  - `cross_rqa(X, y = Y)` with two tables gives multidimensional cross-recurrence (Wallot 2019).
* Measures: `RATIO`, `DIV` and `VENTR` in every measure table; `white_lines()` for white vertical lines, with the border convention of crqa or of PyRQA and pyunicorn.
* Settings: `false_neighbors()` (Kennel et al. 1992); `estimate_delay(method = "acf")` and `autocorrelation()`.
* Inference: Fourier, AAFT and IAAFT surrogates in `surrogate_rqa()`; `interval = "bca"` in `compare_rqa()` and `group_measures()`.
* Networks: betweenness and closeness per node in `recurrence_nodes()`.
* Plots: `style = "distance"` (the unthresholded recurrence plot) and `style = "difference"`, drawn in colour steps set by `scale`, `breaks` and `colors`; `point_size` for long series.
* Data: `saqrsteps`, 861 days of step counts.
* Tables print their first 10 rows (`print(x, n = )`).
* Categorical rows are keyed by codes, so no character inside a value can make two different rows recur.
* New checks against crqa 2.1.0, nonlinearTseries, PyRQA, pyunicorn, nolitsa, RecurrenceAnalysis.jl, DelayEmbeddings.jl, igraph and boot.

# DynRQA 0.1.3

* `recurrence_network()` and `recurrence_nodes()`: recurrence networks of continuous results (Marwan et al. 2009; Donner et al. 2010): density, transitivity, clustering, path length, assortativity, components, and degree and local clustering per time point.
* Recurrence plots redrawn: a clean default, plus `style = "sequence"` (the sequence along both axes) and `style = "states"` (cells coloured by the recurring state).
* `estimate_embedding()` documents its tie rule (earlier point) and is checked against NeuroKit2.

# DynRQA 0.1.2

* Choosing settings:
  - `estimate_delay()` and `mutual_information()`: average mutual information, delay at the first minimum (Fraser & Swinney 1986).
  - `estimate_embedding()` and `cao_statistics()`: Cao's (1997) method, maximum norm.
  - `choose_radius()` and the `target_rr =` argument of every verb that takes a radius: a fixed recurrence rate (Kraemer et al. 2018).
* `joint_rqa()`: joint recurrence plots with a radius per variable (Romano et al. 2004).

# DynRQA 0.1.1

* First version.
  - Recurrence quantification: `rqa()`, `cross_rqa()`, `md_rqa()`.
  - Lead and lag: `diagonal_profile()`, `sync_network()`, `team_network()`.
  - Dynamics and inference: `window_rqa()`, `surrogate_rqa()`, `compare_rqa()`, `sensitivity_rqa()`.
  - States: `state_recurrence()`, `recurrence_times()`.
* Checked against crqa, nonlinearTseries, casnet, PyRQA, pyunicorn, boot, coin and effsize; see README.
