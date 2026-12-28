#' White vertical lines: times between recurrences
#'
#' @description
#' The white vertical lines of a recurrence plot describe how long a
#' system stays away from a state before returning to it. A white vertical
#' line is a run of non-recurrent points in one column, and its length is
#' a recurrence time of the plot (Marwan et al. 2007; Ngamga et al. 2012).
#' The distribution of these lengths characterizes the regularity of the
#' returns.
#'
#' `white_lines()` summarizes the white vertical lines of each recurrence
#' plot of a result. The result provides their number, their mean and
#' longest length, together with the Shannon entropy of their lengths,
#' computed with the natural logarithm.
#'
#' For the recurrence times of each state of a categorical sequence, use
#' [recurrence_times()].
#'
#' @details
#' A white line that touches the top or bottom edge of the plot is cut off
#' by the end of the series, so that its true length is unknown.
#' Implementations treat such lines differently, and `border` selects the
#' treatment. The value `"drop"` omits them, as crqa does. The value
#' `"keep"` counts them at their visible length, as PyRQA and pyunicorn
#' do. A Theiler window set in the analysis makes the excluded points
#' white, as it does for the vertical lines of [rqa()].
#'
#' @param x A result of [rqa()], [cross()], [md()] or
#'   [joint()].
#'   For `plot()`: the table that `white_lines()` returned.
#' @param border `"drop"` (default) omits the white lines that touch the
#'   edge of the plot, and `"keep"` counts them.
#' @param min_white Shortest white line that is counted; a positive
#'   integer. Default 1.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit, with
#'   the unit columns of the result and
#'   \describe{
#'     \item{`NWLINE`}{integer: the number of white lines.}
#'     \item{`W`}{numeric: their mean length.}
#'     \item{`maxW`}{integer: the longest.}
#'     \item{`WENTR`}{numeric: the Shannon entropy of their lengths.}
#'   }
#'   `W`, `maxW` and `WENTR` are `NA` for a unit without a white line.
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
#' N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
#' statistics. *Physical Review E, 85*, Article 026217.
#' \doi{10.1103/PhysRevE.85.026217}
#'
#' @seealso [lacunarity()] for the gaps of the plot at several
#'   scales. [recurrence_times()] for the recurrence times of each state.
#'   [line_lengths()] for the recurrent lines.
#'
#' @examples
#' sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
#' white_lines(sun)
#' @export
white_lines <- function(x, border = c("drop", "keep"), min_white = 1L,
                        digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross(), md() or joint()."
  )
  border <- match.arg(border)
  .check(.is_count(min_white), "`min_white` must be a single integer >= 1.")
  runs <- lapply(seq_along(x$pairs), \(u) {
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    .white_runs(x$pairs[[u]]$px, x$pairs[[u]]$py, s, border == "keep")
  })
  rows <- lapply(runs, .white_summary, min_white = as.integer(min_white))
  .tag_table(
    .tidy_table(cbind(x$units, do.call(rbind, rows)), digits), "dynrqa_white",
    runs = stats::setNames(
      lapply(runs, \(w) w[w >= min_white]), x$units$unit
    )
  )
}

# Lengths of the white (non-recurrent) runs in every column of one plot.
# `keep_border`: also the runs that touch the first or last row.
.white_runs <- function(px, py, settings, keep_border) {
  rows_y <- seq_len(py$n)
  theiler <- settings$theiler
  unlist(lapply(seq_len(px$n), \(j) {
    r <- .rec_idx(px, py, rep.int(j, py$n), rows_y, settings)
    if (theiler > 0L) r[abs(rows_y - j) < theiler] <- FALSE
    rl <- rle(r)
    white <- !rl$values
    if (!keep_border) white[c(1L, length(white))] <- FALSE
    rl$lengths[white]
  }), use.names = FALSE)
}

.white_summary <- function(runs, min_white) {
  w <- runs[runs >= min_white]
  p <- tabulate(w)
  p <- p[p > 0L] / length(w)
  has <- length(w) > 0L
  data.frame(
    NWLINE = length(w),
    W = if (has) mean(w) else NA_real_,
    maxW = if (has) max(w) else NA_integer_,
    WENTR = if (has) -sum(p * log(p)) else NA_real_
  )
}
