#' Recurrence by State
#'
#' `state_recurrence()` splits the recurrence of a categorical [rqa()],
#' [cross_rqa()] or [md_rqa()] result by state: how many recurrent points
#' each state contributes, and how much of that recurrence lies on diagonal
#' lines (`DET`) and on vertical lines (`LAM`, `TT`). It shows which states
#' carry the repeated sequences and which carry the dwelling. A recurrent
#' point belongs to the state that recurs there (for embedded data, the run
#' of states starting there).
#'
#' The per-state values add up to the whole: the `points` of all states sum
#' to the recurrent points of the plot, and their `DET` weighted by `points`
#' is the unit's `DET`.
#'
#' @param x A categorical `dynrqa` result.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per unit and
#'   state: the unit columns, `state`, `occurrences` (positions of the state
#'   in `x`; for cross results, in the first sequence), `points` (its
#'   recurrent points), `share` (percent of the unit's recurrent points),
#'   `DET` and `LAM` (percent of the state's recurrent points on diagonal and
#'   vertical lines) and `TT` (mean length of its vertical lines).
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329.
#'
#' @seealso [recurrence_times()], [heterogeneous_recurrence()],
#'   [block_entropy()], [rqa()]
#'
#' @examples
#' fit <- rqa(subset(group_regulation_long, Group <= 2),
#'   actor = "Actor",
#'   action = "Action", time = "Time"
#' )
#' state_recurrence(fit)
#' @export
state_recurrence <- function(x, digits = 2L) {
  .check_categorical(x)
  rows <- lapply(seq_along(x$pairs), \(u) {
    pp <- x$pairs[[u]]
    tab <- .state_split(pp$px, pp$py, x$settings)
    # a unit with no observed state has no state row
    cbind(x$units[rep.int(u, nrow(tab)), , drop = FALSE], tab,
      row.names = NULL
    )
  })
  .tidy_table(do.call(rbind, rows), digits)
}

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
    share = 100 * points / sum(points),
    DET = ifelse(points > 0, 100 * det_points / points, NA_real_),
    LAM = ifelse(points > 0, 100 * lam_points / points, NA_real_),
    TT = ifelse(n_vlines > 0, lam_points / n_vlines, NA_real_),
    stringsAsFactors = FALSE
  )
}

#' Recurrence Times of Each State
#'
#' `recurrence_times()` reports, for every unit of a categorical [rqa()] or
#' [md_rqa()] result and every state, the times between successive
#' occurrences of the state: the recurrence times (return times) that make
#' up the white vertical gaps of the recurrence plot. For a stationary
#' Markov chain the mean recurrence time of a state is one over its
#' stationary probability (Kac 1947).
#'
#' Times are counted in positions of the analysed (embedded) series; a
#' missing position counts as time but is never an occurrence.
#'
#' @param x A categorical `dynrqa` result from [rqa()] or [md_rqa()].
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per unit and
#'   state: the unit columns, `state`, `occurrences`, `returns` (number of
#'   recurrence times, `occurrences - 1`), `mean`, `median`, `sd`, `min` and
#'   `max` of the recurrence times (`NA` without a return).
#'
#' @references
#' Kac, M. (1947). On the notion of recurrence in discrete stochastic
#' processes. *Bulletin of the American Mathematical Society, 53*(10),
#' 1002-1010.
#'
#' Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
#' N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
#' statistics. *Physical Review E, 85*(2), 026217.
#'
#' @seealso [state_recurrence()], [heterogeneous_recurrence()],
#'   [white_lines()], [rqa()]
#'
#' @examples
#' fit <- rqa(subset(group_regulation_long, Group <= 2),
#'   actor = "Actor",
#'   action = "Action", time = "Time"
#' )
#' recurrence_times(fit)
#' @export
recurrence_times <- function(x, digits = 2L) {
  .check_categorical(x)
  .check(x$kind != "cross",
    paste(
      "recurrence_times() needs an rqa() or md_rqa() result:",
      "a state recurs within one sequence."
    ),
    class = "dynrqa_bad_input"
  )
  rows <- lapply(seq_along(x$pairs), \(u) {
    px <- x$pairs[[u]]$px
    k <- length(px$states)
    stats <- do.call(rbind, lapply(seq_len(k), \(s) {
      gaps <- diff(which(px$id == s))
      has <- length(gaps) > 0L
      data.frame(
        occurrences = sum(px$id == s, na.rm = TRUE), returns = length(gaps),
        mean = if (has) mean(gaps) else NA_real_,
        median = if (has) stats::median(gaps) else NA_real_,
        sd = if (length(gaps) > 1L) stats::sd(gaps) else NA_real_,
        min = if (has) as.integer(min(gaps)) else NA_integer_,
        max = if (has) as.integer(max(gaps)) else NA_integer_
      )
    }))
    cbind(x$units[rep.int(u, length(px$states)), , drop = FALSE],
      state = px$states, stats,
      row.names = NULL
    )
  })
  .tidy_table(do.call(rbind, rows), digits)
}

.check_categorical <- function(x) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa(), md_rqa() or joint_rqa()."
  )
  .check(x$settings$type == "categorical",
    "This needs categorical data: states are what recur.",
    class = "dynrqa_bad_input"
  )
}
