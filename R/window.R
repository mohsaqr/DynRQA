#' RQA Measures in Sliding Windows
#'
#' `window_rqa()` recomputes the RQA measures of a [rqa()], [cross_rqa()] or
#' [md_rqa()] result inside windows of `window` consecutive positions, moved
#' forward by `step` positions, with the same settings. The result tracks how
#' recurrence, determinism or laminarity change over the course of each
#' sequence (Webber & Zbilut 2005). For cross and multidimensional results
#' the window covers the same positions of both sequences.
#'
#' Positions are those of the analysed (embedded) series: with `embed = 1`
#' they are the original positions. A unit shorter than `window` has no
#' window; it is reported in a `dynrqa_window_too_long` warning.
#'
#' @param x For `window_rqa()`: a `dynrqa` result. For the methods: a
#'   `dynrqa_window` result.
#' @param window Window length in positions (default 50).
#' @param step Distance between window starts (default `window %/% 5`, at
#'   least 1).
#' @param object A `dynrqa_window` result.
#' @param measure For `plot()`: the measure to draw (default `"DET"`).
#' @param unit For `plot()`: units to draw (labels from the `unit` column of
#'   `summary()`, or row numbers of the original result). Default: all.
#' @param digits Decimals shown (default 2).
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_window`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per unit and window: the unit columns, `window` (its number), `start`,
#'     `end`, and `RR`, `DET`, `NRLINE`, `maxL`, `L`, `ENTR`, `rENTR`, `LAM`,
#'     `TT`, `maxV`, `RATIO`, `DIV`, `VENTR`.
#'   - `print()` returns `x` invisibly. `plot()` draws the measure against
#'     the window centre (one labelled line per unit; with more than eight
#'     units, grey lines and their mean) and returns `NULL` invisibly.
#'
#' @references
#' Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification analysis
#' of nonlinear dynamical systems. In M. A. Riley & G. C. Van Orden (Eds.),
#' *Tutorials in contemporary nonlinear methods for the behavioral sciences*
#' (pp. 26-94). National Science Foundation.
#'
#' @section Windows without a scale:
#' With `rescale = "mean"` or `"max"` a window whose distances are all zero
#' or missing cannot be rescaled. Its measures are `NA`, and a
#' `dynrqa_constant_series` warning says how many windows this concerns.
#'
#' @seealso [rqa()], [window_profile()], [recurrence_trend()],
#'   [sensitivity_rqa()]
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
