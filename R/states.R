#' Recurrence by state
#'
#' @description
#' Recurrence by state describes the contribution of each state to the
#' recurrence of a categorical sequence. Every recurrent point belongs to
#' the state that recurs there, so that the recurrent points, and the
#' diagonal and vertical lines they form, can be attributed to states. The
#' measures attributed in this way are determinism, laminarity and
#' trapping time (Marwan et al. 2007).
#'
#' `state_measures()` reports, for every unit of a categorical result
#' and every state, the number of recurrent points of the state and the
#' share of them that lie on diagonal and on vertical lines. The result
#' indicates which states account for the repeated stretches and which
#' account for the periods of staying in a state.
#'
#' `state_recurrence()` is the same function under its full name.
#'
#' @details
#' For embedded data, a recurrent point belongs to the run of states that
#' starts there. The values of the states add up to those of the plot. The
#' `points` of all states sum to the recurrent points of the plot, and
#' their `DET` weighted by `points` equals the `DET` of the unit. The
#' minimum line lengths and the Theiler window are those of the fit.
#'
#' @param x A categorical result of [rqa()], [cross()] or [md()].
#'   For `plot()`: the table that `state_measures()` returned.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and
#'   state, with the unit columns of the result and
#'   \describe{
#'     \item{`state`}{character: the state.}
#'     \item{`occurrences`}{integer: the number of positions at which the
#'       state occurs. For cross-recurrence results these are positions of
#'       the first sequence.}
#'     \item{`points`}{integer: its recurrent points.}
#'     \item{`share`}{numeric: `points` as a percentage of the recurrent
#'       points of the unit. It is `NA` when the unit has no recurrent
#'       point.}
#'     \item{`DET`, `LAM`}{numeric: the percentage of the recurrent points
#'       of the state on diagonal and on vertical lines. They are `NA` for
#'       a state without a recurrent point.}
#'     \item{`TT`}{numeric: the mean length of its vertical lines. It is
#'       `NA` without such a line.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is a result for continuous data, is a
#'     [joint()] result, which has no single state per position, or is
#'     not an RQA result.}
#' }
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' @seealso [heterogeneous()] for how each state is reached.
#'   [recurrence_times()] for the times between its occurrences.
#'
#' @examples
#' students <- subset(group_regulation_long, Group <= 2)
#' fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
#' state_measures(fit)
#' @export
state_measures <- function(x, digits = 2L) {
  .check_state_fit(x, "state_measures")
  rows <- lapply(seq_along(x$pairs), \(u) {
    pp <- x$pairs[[u]]
    tab <- .state_split(pp$px, pp$py, x$settings)
    # a unit with no observed state has no state row
    cbind(x$units[rep.int(u, nrow(tab)), , drop = FALSE], tab,
      row.names = NULL
    )
  })
  .tag_table(.tidy_table(do.call(rbind, rows), digits), "dynrqa_states",
    states = .state_palette(.fit_states(x))
  )
}

#' @rdname state_measures
#' @export
state_recurrence <- state_measures

# Recurrent, diagonal-line and vertical-line points per state of one plot.
.state_split <- function(px, py, s) {
  k <- length(px$states)
  ks <- seq.int(-(px$n - 1L), py$n - 1L)
  ks <- ks[abs(ks) >= s$theiler]
  diag_counts <- vapply(ks, \(d) {
    j <- .diag_index(d, px$n, py$n)
    r <- .rec_idx(px, py, j, j + d, s)
    runs <- rle(r)
    run_len <- rep(runs$lengths, runs$lengths)
    on_line <- r & run_len >= s$min_diag
    c(tabulate(px$id[j][r], k), tabulate(px$id[j][on_line], k))
  }, numeric(2L * k))
  totals <- rowSums(matrix(diag_counts, nrow = 2L * k))
  points <- totals[seq_len(k)]
  det_points <- totals[k + seq_len(k)]

  rows_y <- seq_len(py$n)
  vert <- vapply(seq_len(px$n), \(j) {
    r <- .rec_idx(px, py, rep.int(j, py$n), rows_y, s)
    if (s$theiler > 0L) r[abs(rows_y - j) < s$theiler] <- FALSE
    runs <- .runs_true(r)
    runs <- runs[runs >= s$min_vert]
    c(sum(runs), length(runs))
  }, numeric(2))
  state_of_col <- px$id
  observed_col <- !is.na(state_of_col)
  lam_points <- tabulate(rep(
    state_of_col[observed_col],
    vert[1L, observed_col]
  ), k)
  n_vlines <- tabulate(rep(
    state_of_col[observed_col],
    vert[2L, observed_col]
  ), k)
  data.frame(
    state = px$states,
    occurrences = tabulate(px$id, k),
    points = as.integer(points),
    share = if (sum(points) > 0) 100 * points / sum(points) else rep(NA_real_, k),
    DET = as.numeric(ifelse(points > 0, 100 * det_points / points, NA_real_)),
    LAM = as.numeric(ifelse(points > 0, 100 * lam_points / points, NA_real_)),
    TT = as.numeric(ifelse(n_vlines > 0, lam_points / n_vlines, NA_real_)),
    stringsAsFactors = FALSE
  )
}

#' Recurrence times of each state
#'
#' @description
#' The recurrence time of a state, also called its return time, is the
#' time between two successive occurrences of the state. In the recurrence
#' plot these times correspond to the white vertical gaps between
#' recurrent points (Ngamga et al. 2012). For a stationary Markov chain,
#' the mean recurrence time of a state equals one over its stationary
#' probability (Kac 1947), and the spread of the recurrence times
#' indicates how regularly a state returns.
#'
#' `recurrence_times()` summarizes the recurrence times of every state
#' for every unit of a categorical result of [rqa()] or [md()]. The
#' result provides the number of returns of each state, together with the
#' mean, median, standard deviation and range of its recurrence times.
#'
#' @details
#' Times are counted in positions of the series after embedding. A missing
#' position counts as time and is not an occurrence.
#'
#' @param x A categorical result of [rqa()] or [md()].
#'   For `plot()`: the table that `recurrence_times()` returned.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and
#'   state, with the unit columns of the result and
#'   \describe{
#'     \item{`state`}{character: the state.}
#'     \item{`occurrences`}{integer: the number of positions at which the
#'       state occurs.}
#'     \item{`returns`}{integer: the number of recurrence times, one fewer
#'       than the occurrences.}
#'     \item{`mean`, `median`, `sd`}{numeric: the mean, the median and the
#'       standard deviation of the recurrence times. They are `NA` without
#'       a return, and the standard deviation also with a single return.}
#'     \item{`min`, `max`}{integer: the shortest and the longest
#'       recurrence time. They are `NA` without a return.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is a result for continuous data, a
#'     cross-recurrence result (a state recurs within one sequence), or a
#'     [joint()] result, which has no single state per position.}
#' }
#'
#' @references
#' Kac, M. (1947). On the notion of recurrence in discrete stochastic
#' processes. *Bulletin of the American Mathematical Society, 53*(10),
#' 1002-1010. \doi{10.1090/S0002-9904-1947-08927-8}
#'
#' Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
#' N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
#' statistics. *Physical Review E, 85*, Article 026217.
#' \doi{10.1103/PhysRevE.85.026217}
#'
#' @seealso [white_lines()] for the white vertical lines of the whole
#'   plot. [state_measures()] for the recurrent points of each state.
#'
#' @examples
#' students <- subset(group_regulation_long, Group <= 2)
#' fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
#' recurrence_times(fit)
#' @export
recurrence_times <- function(x, digits = 2L) {
  .check_state_fit(x, "recurrence_times")
  .check(x$kind != "cross",
    paste(
      "recurrence_times() needs an rqa() or md() result:",
      "a state recurs within one sequence."
    ),
    class = "dynrqa_bad_input"
  )
  rows <- lapply(seq_along(x$pairs), \(u) {
    px <- x$pairs[[u]]$px
    stats <- .return_stats(px$id, length(px$states))
    cbind(x$units[rep.int(u, nrow(stats)), , drop = FALSE],
      state = as.character(px$states), stats,
      row.names = NULL, stringsAsFactors = FALSE
    )
  })
  # zero units, or units without a state: the same typed columns, no row
  empty <- cbind(x$units[0L, , drop = FALSE],
    state = character(0), .return_stats(integer(0), 0L),
    row.names = NULL, stringsAsFactors = FALSE
  )
  .tag_table(
    .tidy_table(do.call(rbind, c(list(empty), rows)), digits), "dynrqa_times",
    states = .state_palette(.fit_states(x))
  )
}

# Return-time statistics of states 1..k in the integer state codes `id`
# (NA = missing position). One typed row per state, also when k is 0.
.return_stats <- function(id, k) {
  gaps <- lapply(seq_len(k), \(s) diff(which(id == s)))
  n_gaps <- vapply(gaps, length, integer(1))
  num <- \(f, need = 1L) vapply(seq_len(k), \(s) {
    if (n_gaps[s] >= need) as.numeric(f(gaps[[s]])) else NA_real_
  }, numeric(1))
  int <- \(f) vapply(seq_len(k), \(s) {
    if (n_gaps[s] > 0L) as.integer(f(gaps[[s]])) else NA_integer_
  }, integer(1))
  data.frame(
    occurrences = tabulate(id[!is.na(id)], k),
    returns = n_gaps,
    mean = num(mean),
    median = num(stats::median),
    sd = num(stats::sd, need = 2L),
    min = int(min),
    max = int(max)
  )
}

# State-only verbs need one state per position: a joint fit has one
# state per variable and no pooled state identity.
.check_state_fit <- function(x, verb) {
  .check_categorical(x)
  .check(!identical(x$kind, "joint"),
    sprintf(
      paste(
        "%s() needs a result with one state per position: a joint()",
        "fit has one state per variable."
      ),
      verb
    ),
    class = "dynrqa_bad_input"
  )
}

.check_categorical <- function(x) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross(), md() or joint()."
  )
  .check(x$settings$type == "categorical",
    "This needs categorical data: states are what recur.",
    class = "dynrqa_bad_input"
  )
}
