#' Recurrence trend: paling of the plot away from the main diagonal
#'
#' @description
#' The trend of a recurrence plot describes how recurrence changes with
#' the time distance between two points. It is the slope of the recurrence
#' on a diagonal against the distance of that diagonal from the main
#' diagonal. A value near zero indicates that states recur as often at
#' long time distances as at short ones. A negative value indicates that
#' recurrence fades with the time distance, as it does for a drifting,
#' non-stationary series (Webber & Zbilut 1994; Marwan et al. 2007).
#'
#' `recurrence_trend()` computes the trend of each unit of a result. For
#' cross-recurrence plots the result provides one trend on each side of
#' the main diagonal.
#'
#' @details
#' `TREND` is the least-squares slope of the recurrence of a diagonal on
#' its distance from the main diagonal, multiplied by 1000. Let
#' \eqn{RR_k} be the percentage of recurrent points on diagonal \eqn{k},
#' which pairs position \eqn{j} of `x` with position \eqn{j + k} of `y`.
#' In the plot of one series of length \eqn{n}, this diagonal has
#' \eqn{n - k} points. With \eqn{K} the last diagonal used,
#' \deqn{TREND = 1000 \frac{\sum_{k} (k - \bar{k}) (RR_k - \overline{RR})}
#'   {\sum_{k} (k - \bar{k})^2}, \quad k = 1, \ldots, K.}
#' The unit is percent recurrence per 1000 steps of time distance.
#'
#' The outermost diagonals hold few points, so that their recurrence is
#' noisy, and they are omitted. `border` is the number omitted, so that
#' \eqn{K} is \eqn{n - 1} minus `border`. A Theiler window set in the
#' analysis removes the diagonals within it, and the regression then
#' starts at the diagonal whose number equals the Theiler window. `TREND`
#' is `NA` when fewer than two diagonals remain.
#'
#' A cross-recurrence plot is not symmetric and therefore has one trend on
#' each side of the main diagonal (Marwan et al. 2007). `TREND` refers to
#' the positive lags, at which `y` is later than `x`, as in
#' [diagonal_profile()]. `TREND_negative` refers to the negative lags, at
#' which `x` is later than `y`. For the plot of one series against itself
#' the two are equal, and `TREND` alone is returned.
#'
#' @section Agreement with other software:
#' `TREND` equals the trend returned by the `wincrqa()` function of crqa.
#' It is 100000 times the trend of the `rqa()` function of
#' nonlinearTseries, which regresses fractions and applies no factor of
#' 1000. A second definition is in use. sRQA and RecurrenceAnalysis.jl
#' centre the lags half a step away from their mean, which gives a
#' different value from the same diagonals. This definition is not
#' implemented.
#'
#' @param x A result of [rqa()], [cross()], [md()] or
#'   [joint()].
#'   For `plot()`: the table that `recurrence_trend()` returned.
#' @param border Optional. Number of outermost diagonals omitted; an
#'   integer of 0 or more. By default a tenth of the positions on the side
#'   along which the lag runs, rounded, as in crqa.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit, with
#'   the unit columns of the result and
#'   \describe{
#'     \item{`diagonals`}{integer: the number of diagonals in the
#'       regression.}
#'     \item{`TREND`}{numeric: the trend. It is `NA` when fewer than two
#'       diagonals are left.}
#'     \item{`diagonals_negative`, `TREND_negative`}{the same for the
#'       negative lags. Present only for cross-recurrence results.}
#'   }
#'
#' @references
#' Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence
#' quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
#' \doi{10.32614/RJ-2021-062}
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
#' physiological systems and states using recurrence plot strategies.
#' *Journal of Applied Physiology, 76*(2), 965-973.
#' \doi{10.1152/jappl.1994.76.2.965}
#'
#' @seealso [diagonal_profile()] for the recurrence of each diagonal near
#'   the main one. [windowed()] for change along the sequence.
#'
#' @encoding UTF-8
#'
#' @examples
#' sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
#' recurrence_trend(sun)
#' recurrence_trend(sun, border = 50)
#' @export
recurrence_trend <- function(x, border = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross(), md() or joint()."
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
  # the recurrence rate of every diagonal above the main one, for plot()
  profiles <- lapply(seq_along(x$pairs), \(u) {
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    px <- x$pairs[[u]]$px
    py <- x$pairs[[u]]$py
    first <- max(1L, s$theiler)
    if (py$n - 1L < first) {
      return(NULL)
    }
    ks <- seq.int(first, py$n - 1L)
    data.frame(
      lag = ks, recurrence = .lag_rec(px, py, ks, s),
      used = ks <= py$n - 1L - as.integer(border %||% round(0.1 * py$n))
    )
  })
  .tag_table(.tidy_table(table, digits), "dynrqa_trend",
    profiles = stats::setNames(profiles, x$units$unit)
  )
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
