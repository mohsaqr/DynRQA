#' RQA measures in sliding windows
#'
#' @description
#' Windowed recurrence quantification analysis describes how the dynamics
#' of a sequence change over its course. The measures are computed within
#' windows that move along the sequence, so that shifts in recurrence,
#' determinism or laminarity can be located in time (Webber & Zbilut
#' 2005).
#'
#' `windowed()` recomputes the measures of a result within windows of
#' `window` consecutive positions, moved forward by `step` positions, with
#' the settings of the fit. The result provides the thirteen measures of
#' [rqa()] for every window of every unit.
#'
#' The analysis applies to results of [rqa()], [cross()] and
#' [md()]. For diagonal recurrence profiles within windows, use
#' [window_profile()].
#'
#' `window_rqa()` is the same function under its full name.
#'
#' @details
#' Positions refer to the series after embedding, and without embedding
#' they are the original positions. The windows start at position 1 and
#' then at every `step` positions, as long as a full window fits.
#' Positions after the last full window belong to no window. For
#' cross-recurrence results a window covers the same positions of both
#' sequences, over the positions that both sequences have.
#'
#' Each window uses the radius of its unit, also when the fit determined
#' it with `target_rr`, and the normalization of the whole series.
#' `rescale` is applied within each window. A window holds fewer points
#' than the whole sequence, so that its measures are less stable and
#' depend on the window length.
#'
#' @section Windows without a scale:
#' With rescaling by the mean or the maximum, a window whose distances are
#' all zero or missing cannot be rescaled. Its measures are `NA`, and a
#' warning reports the number of such windows.
#'
#' @param x A result of [rqa()], [cross()] or [md()]. The methods
#'   take the result of this function.
#' @param window Window length in positions; an integer of 2 or more.
#'   Default 50.
#' @param step Distance between window starts; a positive integer.
#'   Default: a fifth of `window`, rounded down, and at least 1.
#' @param object A `dynrqa_window` result.
#' @param measure For `plot()`: the measure to draw. Default `"DET"`.
#' @param unit For `plot()`: the units to draw, as labels from the
#'   `unit` column of `summary()` or as their positions among the units
#'   that have a window. Default: all.
#' @param interval For `plot()`: `TRUE` adds a bootstrap interval of the
#'   measure around the line of one unit, and a dashed line at the value of
#'   the whole series. Default `FALSE`. The lines of each window are
#'   resampled as [bootstrapped()] resamples the lines of a plot, so the
#'   interval is defined for `DET`, `L`, `ENTR`, `LAM`, `TT` and `VENTR`.
#'   It shows how much a window's value can vary from the sampling of its
#'   lines alone; it is not a test between windows, which overlap.
#' @param iter For `plot()` with `interval = TRUE`: the number of resamples
#'   of each window; a positive integer. Default 1000.
#' @param ci For `plot()` with `interval = TRUE`: the level of the
#'   percentile interval, between 0 and 1. Default 0.95.
#' @param seed For `plot()` with `interval = TRUE`: optional seed of the
#'   resamples; a single number. The random number stream of the session
#'   is left as it was.
#' @param digits Number of decimals shown. Default 2.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_window`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   unit and window, with the columns
#'   \describe{
#'     \item{the unit columns}{`unit` and the other columns that describe
#'       the unit, as in the result.}
#'     \item{`window`}{integer: the number of the window within the unit.}
#'     \item{`start`, `end`}{integer: the first and the last position of
#'       the window.}
#'     \item{the measures}{the thirteen measures of [rqa()], from `RR` to
#'       `VENTR`, computed inside the window.}
#'   }
#'
#'   `print()` returns `x` invisibly. `plot()` draws the measure against
#'   the window centre, with one line per unit, named at its end. With more
#'   than eight units it draws grey lines and their mean. With
#'   `interval = TRUE` it draws one unit with its bootstrap interval. It
#'   returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is a joint result, or is not an RQA
#'     result.}
#'   \item{`dynrqa_window_too_long`}{This error is raised when every unit
#'     is shorter than the window. A warning of the same class names the
#'     units that are too short when other units have a window. These
#'     units have no row.}
#'   \item{`dynrqa_constant_series`}{This warning is described under
#'     *Windows without a scale*.}
#' }
#'
#' @references
#' Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification analysis
#' of nonlinear dynamical systems. In M. A. Riley & G. C. Van Orden (Eds.),
#' *Tutorials in contemporary nonlinear methods for the behavioral sciences*
#' (pp. 26-94). National Science Foundation.
#'
#' @seealso [window_profile()] for diagonal profiles in sliding windows.
#'   [recurrence_trend()] for the drift of the whole plot.
#'   [group_measures()], which averages the windows of each unit.
#'
#' @examples
#' sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
#' trend <- windowed(sun, window = 60, step = 10)
#' trend
#' plot(trend, measure = "DET")
#' @export
windowed <- function(x, window = 50L, step = NULL) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross() or md()."
  )
  .check(x$kind != "joint",
    "windowed() does not take joint() results.",
    class = "dynrqa_bad_input"
  )
  .check(.is_count(window, min = 2), "`window` must be a single integer >= 2.")
  window <- as.integer(window)
  step <- step %||% max(1L, window %/% 5L)
  .check(.is_count(step), "`step` must be a single integer >= 1.")
  step <- as.integer(step)

  per_unit <- lapply(seq_along(x$pairs), \(u) {
    pp <- x$pairs[[u]]
    n <- min(pp$px$n, pp$py$n)
    if (n < window) {
      return(NULL)
    }
    starts <- seq.int(1L, n - window + 1L, by = step)
    rows <- lapply(seq_along(starts), \(w) {
      idx <- starts[w] - 1L + seq_len(window)
      sx <- .subset_series(pp$px, idx)
      sy <- .subset_series(pp$py, idx)
      s <- x$settings
      s$radius <- x$settings$radii[u]
      # every distance in the window can be zero (a constant stretch): the
      # rescaling is then undefined, and so are the window's measures
      m <- tryCatch(
        {
          s$scale <- .distance_scale(sx, sy, s$rescale, s$metric)
          .rqa_core(sx, sy, s)$metrics
        },
        dynrqa_constant_series = \(e) {
          stats::setNames(rep(NA_real_, length(.rqa_measures)), .rqa_measures)
        }
      )
      cbind(
        data.frame(
          window = w, start = starts[w], end = starts[w] + window - 1L
        ),
        as.data.frame(as.list(m))
      )
    })
    cbind(x$units[u, , drop = FALSE], do.call(rbind, rows), row.names = NULL)
  })
  skipped <- vapply(per_unit, is.null, logical(1))
  .check(!all(skipped),
    sprintf("Every unit is shorter than window = %d.", window),
    class = "dynrqa_window_too_long"
  )
  if (any(skipped)) {
    .warn(
      sprintf(
        "%d unit(s) shorter than window = %d have no window: %s.",
        sum(skipped), window,
        paste(utils::head(x$metrics$unit[skipped], 5L), collapse = ", ")
      ),
      "dynrqa_window_too_long"
    )
  }
  table <- do.call(rbind, per_unit[!skipped])
  undefined <- sum(is.na(table$RR))
  if (undefined > 0L) {
    .warn(
      sprintf(
        paste0(
          "%d window(s) have only zero or missing distances, where ",
          "rescale = \"%s\" is undefined: their measures are NA."
        ),
        undefined, x$settings$rescale
      ),
      "dynrqa_constant_series"
    )
  }
  int_cols <- c("window", "start", "end", "NRLINE", "maxL", "maxV")
  table[int_cols] <- lapply(table[int_cols], as.integer)
  rownames(table) <- NULL
  structure(
    list(
      windows = table, window = window, step = step, kind = x$kind,
      settings = x$settings, fit = x, call = match.call()
    ),
    class = "dynrqa_window"
  )
}

#' @rdname windowed
#' @export
window_rqa <- windowed

# Positions `idx` of a prepared series.
.subset_series <- function(p, idx) {
  if (p$kind == "categorical") {
    list(
      kind = "categorical", id = p$id[idx], n = length(idx),
      states = p$states
    )
  } else {
    list(kind = "continuous", v = p$v[idx, , drop = FALSE], n = length(idx))
  }
}

#' @rdname windowed
#' @export
print.dynrqa_window <- function(x, digits = 2L, ...) {
  .print_result(x, digits)
}

#' @rdname windowed
#' @export
summary.dynrqa_window <- function(object, digits = 2L, ...) {
  .tidy_table(object$windows, digits)
}

#' @rdname windowed
#' @export
plot.dynrqa_window <- function(x, measure = "DET", unit = NULL,
                               interval = FALSE, iter = 1000L, ci = 0.95,
                               seed = NULL, digits = 2L, ...) {
  .check_measure(measure)
  digits <- .check_digits(digits)
  w <- x$windows
  all_units <- unique(w$unit)
  units <- all_units
  if (!is.null(unit)) {
    units <- vapply(
      unit, \(u) all_units[.match_unit(all_units, u)], character(1)
    )
    w <- w[w$unit %in% units, , drop = FALSE]
  }
  w$centre <- (w$start + w$end) / 2
  .check(isTRUE(interval) || isFALSE(interval),
    "`interval` must be TRUE or FALSE."
  )
  band <- NULL
  whole <- NULL
  subtitle <- NULL
  if (interval) {
    .check(length(units) == 1L,
      "interval = TRUE draws one unit: name it in `unit`.",
      class = "dynrqa_bad_input"
    )
    .check(!is.null(x$fit),
      paste(
        "This result was made before windows kept their fit:",
        "run windowed() again to draw the interval."
      ),
      class = "dynrqa_bad_input"
    )
    .check(.is_count(iter), "`iter` must be a single integer >= 1.")
    .check(
      is.numeric(ci) && length(ci) == 1L && is.finite(ci) && ci > 0 && ci < 1,
      "`ci` must be a single number between 0 and 1."
    )
    u <- match(units, x$fit$metrics$unit)
    band <- .window_band(x, u, measure, as.integer(iter), ci, seed)
    whole <- x$fit$metrics[[measure]][u]
    subtitle <- sprintf(
      "band: %s%% bootstrap interval of each window   dashed: the whole series, %s",
      format(100 * ci), .fmt_num(whole, digits)
    )
  }
  .plot_trajectories(
    split(w[c("centre", measure)], factor(w$unit, levels = units)),
    measure = measure, xlab = "window centre (position)",
    main = sprintf("%s in windows of %d positions", measure, x$window),
    subtitle = subtitle, ids = match(units, all_units), band = band,
    reference = whole
  )
  invisible(NULL)
}

# Bootstrap interval of one measure in every window of unit `u`: the lines
# of each window are resampled as bootstrapped() resamples the lines of a
# plot. A window without a distance scale has no interval.
.window_band <- function(x, u, measure, iter, ci, seed) {
  .check(measure %in% names(.boot_measures),
    sprintf(
      "interval = TRUE is defined for %s, the measures of the line lengths.",
      paste(names(.boot_measures), collapse = ", ")
    ),
    class = "dynrqa_bad_input"
  )
  fit <- x$fit
  pp <- fit$pairs[[u]]
  rows <- x$windows[x$windows$unit == fit$metrics$unit[u], , drop = FALSE]
  s <- fit$settings
  s$radius <- s$radii[u]
  bounds <- .with_seed(seed, lapply(seq_len(nrow(rows)), \(k) {
    idx <- seq.int(rows$start[k], rows$end[k])
    sx <- .subset_series(pp$px, idx)
    sy <- .subset_series(pp$py, idx)
    tryCatch(
      {
        s$scale <- .distance_scale(sx, sy, s$rescale, s$metric)
        lines <- .rqa_core(sx, sy, s)$lines
        stats <- .boot_unit_stats(lines, s$min_diag, s$min_vert, iter)
        .percentile_ci(stats[, .boot_measures[[measure]]], ci)
      },
      dynrqa_constant_series = \(e) c(NA_real_, NA_real_)
    )
  }))
  bounds <- do.call(rbind, bounds)
  list(
    x = (rows$start + rows$end) / 2, lower = bounds[, 1L],
    upper = bounds[, 2L]
  )
}

.rqa_measures <- c(
  "RR", "DET", "NRLINE", "maxL", "L", "ENTR", "rENTR",
  "LAM", "TT", "maxV", "RATIO", "DIV", "VENTR"
)

.check_measure <- function(measure, allowed = .rqa_measures) {
  .check(
    is.character(measure) && length(measure) == 1L && measure %in% allowed,
    sprintf("`measure` must be one of %s.", paste(allowed, collapse = ", "))
  )
}
