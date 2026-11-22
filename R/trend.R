#' Recurrence Trend: Paling of the Plot Away From the Main Diagonal
#'
#' `recurrence_trend()` returns TREND for each unit: how fast the recurrence
#' plot pales away from the main diagonal. A value near zero means that
#' states recur as often at long time distances as at short ones; a negative
#' value means that recurrence fades with the time distance, which is what a
#' drifting (non-stationary) series gives (Webber & Zbilut 1994; Marwan et
#' al. 2007).
#'
#' TREND is the least-squares slope of the recurrence of a diagonal on its
#' distance from the main diagonal, times 1000. With \eqn{RR_k} the
#' percentage of recurrent cells on diagonal \eqn{k} (the cells that pair
#' position \eqn{j} of `x` with position \eqn{j + k} of `y`; \eqn{n - k}
#' cells in the plot of one series of length \eqn{n}) and \eqn{K} the last
#' diagonal used,
#' \deqn{TREND = 1000 \frac{\sum_{k} (k - \bar{k}) (RR_k - \overline{RR})}
#'   {\sum_{k} (k - \bar{k})^2}, \quad k = 1, \ldots, K.}
#' The unit is percent recurrence per 1000 steps of time distance. This is
#' the value of `crqa::wincrqa(trend = TRUE)`, and 100000 times the value of
#' `nonlinearTseries::rqa()`, which regresses fractions and has no factor
#' 1000.
#'
#' The outermost diagonals hold few cells, so their recurrence is noisy and
#' they are left out: `border` is the number left out, and
#' \eqn{K = n - 1 - border}. A Theiler window set in the analysis removes the
#' diagonals inside it, so the regression then starts at `k = theiler`.
#' TREND is `NA` when fewer than two diagonals are left.
#'
#' A cross-recurrence plot is not symmetric, so it has one trend on each
#' side of the main diagonal (Marwan et al. 2007). `TREND` is that of the
#' positive lags (`y` later than `x`, as in [diagonal_profile()]) and
#' `TREND_negative` that of the negative lags (`x` later than `y`). For a
#' plot of one series against itself the two are equal and only `TREND` is
#' returned.
#'
#' A second definition is in use: `sRQA` and `RecurrenceAnalysis.jl` centre
#' the lags half a step away from their mean, which gives another value from
#' the same diagonals. It is not implemented here.
#'
#' @param x A result of [rqa()], [cross_rqa()], [md_rqa()] or [joint_rqa()].
#' @param border Number of outermost diagonals left out. Default `NULL`:
#'   `round(0.1 * n)` for a plot with `n` positions on the side the lag runs
#'   along, as in `crqa`.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per unit: the
#'   unit columns, `diagonals` (the number of diagonals in the regression)
#'   and `TREND`. Results of [cross_rqa()] also have `diagonals_negative`
#'   and `TREND_negative`, for the negative lags. `TREND` is `NA` where
#'   fewer than two diagonals are left.
#'
#' @references
#' Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
#' physiological systems and states using recurrence plot strategies.
#' *Journal of Applied Physiology, 76*(2), 965-973.
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329.
#'
#' Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence quantification
#' analysis with crqa. *The R Journal, 13*(1), 145-163.
#'
#' @seealso [rqa()], [diagonal_profile()], [window_rqa()]
#'
#' @examples
#' sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
#' recurrence_trend(sun)
#' recurrence_trend(sun, border = 50)
#' @export
recurrence_trend <- function(x, border = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa(), md_rqa() or joint_rqa()."
  )
  .check(
    is.null(border) || .is_count(border, min = 0),
    "`border` must be NULL or a single integer >= 0."
  )
  cross <- identical(x$kind, "cross")
  rows <- lapply(seq_along(x$pairs), \(u) {
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    px <- x$pairs[[u]]$px
    py <- x$pairs[[u]]$py
    up <- .trend_side(px, py, s, 1L, border)
    out <- data.frame(diagonals = up[["diagonals"]], TREND = up[["trend"]])
    if (cross) {
      down <- .trend_side(px, py, s, -1L, border)
      out$diagonals_negative <- down[["diagonals"]]
      out$TREND_negative <- down[["trend"]]
    }
    out
  })
  table <- cbind(x$units, do.call(rbind, rows))
  counts <- intersect(c("diagonals", "diagonals_negative"), names(table))
  table[counts] <- lapply(table[counts], as.integer)
  .tidy_table(table, digits)
}

# TREND on one side of the main diagonal. `side` is 1 for the positive lags
# (y index = x index + k, which run along y) and -1 for the negative lags
# (which run along x). Returns c(diagonals, trend).
.trend_side <- function(px, py, settings, side, border) {
  n <- if (side > 0L) py$n else px$n
  border <- as.integer(border %||% round(0.1 * n))
  first <- max(1L, settings$theiler)
  last <- n - 1L - border
  if (last < first) {
    return(c(diagonals = 0, trend = NA_real_))
  }
  ks <- seq.int(first, last)
  c(
    diagonals = length(ks),
    trend = 1000 * .ls_slope(ks, .lag_rec(px, py, side * ks, settings))
  )
}

# Least-squares slope of v on k (NA with fewer than two points).
.ls_slope <- function(k, v) {
  if (length(k) < 2L) {
    return(NA_real_)
  }
  centred <- k - mean(k)
  sum(centred * (v - mean(v))) / sum(centred^2)
}
