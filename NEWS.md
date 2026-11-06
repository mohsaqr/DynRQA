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
