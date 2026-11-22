#' White Vertical Lines: Times Between Recurrences
#'
#' `white_lines()` summarises the white vertical lines of each recurrence
#' plot: the runs of non-recurrent cells in a column. The length of a white
#' line is the time the system stays away from a state before it returns to
#' it, so these are the recurrence times of the plot (Marwan et al. 2007;
#' Ngamga et al. 2012). For each unit it reports their number, mean,
#' longest and the Shannon entropy (natural log) of their lengths.
#'
#' Implementations differ on one point, and `border` chooses between them. A
#' white line that touches the top or bottom edge of the plot is cut off by
#' the end of the series, so its true length is unknown. `border = "drop"`
#' (default) leaves such lines out, as `crqa` does; `border = "keep"` counts
#' them at their visible length, as `PyRQA` and `pyunicorn` do. A Theiler
#' window set in the analysis makes the excluded cells white, as it does for
#' the vertical lines of [rqa()].
#'
#' @param x A result of [rqa()], [cross_rqa()], [md_rqa()] or [joint_rqa()].
#' @param border `"drop"` (default) leaves out white lines that touch the
#'   edge of the plot; `"keep"` counts them.
#' @param min_white Shortest white line that is counted (default 1).
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per unit: the
#'   unit columns, `NWLINE` (number of white lines), `W` (their mean
#'   length), `maxW` (the longest) and `WENTR` (the entropy of their
#'   lengths). `W`, `maxW` and `WENTR` are `NA` for a unit without a white
#'   line.
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329.
#'
#' Ngamga, E. J., Senthilkumar, D. V., Prasad, A., Parmananda, P., Marwan,
#' N., & Kurths, J. (2012). Distinguishing dynamics using recurrence-time
#' statistics. *Physical Review E, 85*(2), 026217.
#'
#' @seealso [rqa()], [recurrence_times()], [line_lengths()],
#'   [recurrence_lacunarity()]
#'
#' @examples
#' sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
#' white_lines(sun)
#' @export
white_lines <- function(x, border = c("drop", "keep"), min_white = 1L,
                        digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa(), md_rqa() or joint_rqa()."
  )
  border <- match.arg(border)
  .check(.is_count(min_white), "`min_white` must be a single integer >= 1.")
  rows <- lapply(seq_along(x$pairs), \(u) {
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    .white_summary(
      .white_runs(x$pairs[[u]]$px, x$pairs[[u]]$py, s, border == "keep"),
      as.integer(min_white)
    )
  })
  .tidy_table(cbind(x$units, do.call(rbind, rows)), digits)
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
