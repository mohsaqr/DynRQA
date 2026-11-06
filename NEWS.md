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
