#' RQA measures in sliding windows
#'
#' @description
#' Windowed recurrence quantification analysis describes how the dynamics
#' of a sequence change over its course. The measures are computed within
#' windows that move along the sequence, so that shifts in recurrence,
#' determinism or laminarity can be located in time (Webber & Zbilut
#' 2005).
#'
#' `window_rqa()` recomputes the measures of a result within windows of
#' `window` consecutive positions, moved forward by `step` positions, with
#' the settings of the fit. The result provides the thirteen measures of
#' [rqa()] for every window of every unit.
#'
#' The analysis applies to results of [rqa()], [cross_rqa()] and
#' [md_rqa()]. For diagonal recurrence profiles within windows, use
#' [window_profile()].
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
#' @param x A result of [rqa()], [cross_rqa()] or [md_rqa()]. The methods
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
#'   the window centre, with one labelled line per unit. With more than
#'   eight units it draws grey lines and their mean. It returns `NULL`
#'   invisibly.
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
#' trend <- window_rqa(sun, window = 60, step = 10)
#' trend
#' plot(trend, measure = "DET")
#' @export
window_rqa <- function(x, window = 50L, step = NULL) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa() or md_rqa()."
  )
  .check(x$kind != "joint",
    "window_rqa() does not take joint_rqa() results.",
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
      settings = x$settings, call = match.call()
    ),
    class = "dynrqa_window"
  )
}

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

#' @rdname window_rqa
#' @export
print.dynrqa_window <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    "Windowed %s, %s: %d windows of %d positions, step %d\n",
    .kind_label(x$kind), x$settings$type, nrow(x$windows), x$window, x$step
  ))
  .print_preview(.tidy_table(x$windows, digits), digits, "summary()")
  invisible(x)
}

#' @rdname window_rqa
#' @export
summary.dynrqa_window <- function(object, digits = 2L, ...) {
  .tidy_table(object$windows, digits)
}

#' @rdname window_rqa
#' @export
plot.dynrqa_window <- function(x, measure = "DET", unit = NULL, ...) {
  .check_measure(measure)
  w <- x$windows
  units <- unique(w$unit)
  if (!is.null(unit)) {
    keep <- vapply(unit, \(u) units[.match_unit(units, u)], character(1))
    w <- w[w$unit %in% keep, , drop = FALSE]
    units <- keep
  }
  w$centre <- (w$start + w$end) / 2
  .plot_trajectories(
    split(w[c("centre", measure)], factor(w$unit, levels = units)),
    measure = measure, xlab = "window centre (position)",
    main = sprintf("%s in windows of %d positions", measure, x$window)
  )
  invisible(NULL)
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
