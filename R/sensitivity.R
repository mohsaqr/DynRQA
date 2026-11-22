#' Sensitivity of RQA Measures to Their Settings
#'
#' `sensitivity_rqa()` reruns a [rqa()], [cross_rqa()] or [md_rqa()] result
#' over a grid of alternative settings: every combination of the values
#' given for `radius` or `target_rr`, `embed`, `delay`, `min_diag`,
#' `min_vert` and `theiler`, with the other settings as in `x`. It shows
#' whether a result depends on an arbitrary choice (Marwan et al. 2007;
#' Wallot 2017).
#'
#' @param x For `sensitivity_rqa()`: a `dynrqa` result. For the methods: a
#'   `dynrqa_sensitivity` result.
#' @param radius,target_rr,embed,delay,min_diag,min_vert,theiler Values to
#'   try. `NULL` keeps the value used in `x`. Varying `radius` fixes the
#'   radius; varying `target_rr` (or a result fitted with `target_rr`)
#'   chooses each unit's radius for that recurrence rate.
#' @param object A `dynrqa_sensitivity` result.
#' @param measure For `plot()`: the measure to draw (default `"DET"`).
#' @param digits Decimals shown (default 2).
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_sensitivity`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per setting and unit: `setting` (its number), the varied settings,
#'     the unit columns and the ten measures.
#'   - `print()` returns `x` invisibly. `plot()` draws the mean of a measure
#'     against the first varied setting (one labelled line per value of a
#'     second varied setting, or per group) and returns `NULL` invisibly.
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329.
#'
#' Wallot, S. (2017). Recurrence quantification analysis of processes and
#' products of discourse: A tutorial in R. *Discourse Processes, 54*(5-6),
#' 382-405.
#'
#' @seealso [rqa()], [window_rqa()]
#'
#' @examples
#' sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
#' grid <- sensitivity_rqa(sun,
#'   radius = c(0.2, 0.3, 0.4, 0.5),
#'   min_diag = c(2, 3)
#' )
#' grid
#' plot(grid, measure = "DET")
#' @export
sensitivity_rqa <- function(x, radius = NULL, target_rr = NULL, embed = NULL,
                            delay = NULL, min_diag = NULL, min_vert = NULL,
                            theiler = NULL) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa() or md_rqa()."
  )
  .check(
    is.null(radius) || is.null(target_rr),
    "Vary `radius` or `target_rr`, not both."
  )
  varied <- Filter(Negate(is.null), list(
    radius = radius, target_rr = target_rr, embed = embed, delay = delay,
    min_diag = min_diag,
    min_vert = min_vert, theiler = theiler
  ))
  .check(
    length(varied) >= 1L,
    "Give at least one setting to vary, e.g. `radius = c(0.1, 0.2)`."
  )
  .check(
    (is.null(radius) && is.null(target_rr)) || x$settings$type == "continuous",
    "`radius` and `target_rr` apply to continuous data only."
  )
  grid <- do.call(expand.grid, c(varied, stringsAsFactors = FALSE))
  int_settings <- intersect(
    names(grid),
    c("embed", "delay", "min_diag", "min_vert", "theiler")
  )
  grid[int_settings] <- lapply(grid[int_settings], as.integer)
  s0 <- x$settings

  rows <- lapply(seq_len(nrow(grid)), \(g) {
    value <- \(nm) if (nm %in% names(grid)) grid[[nm]][g] else s0[[nm]]
    continuous <- s0$type == "continuous"
    by_target <- continuous && !("radius" %in% names(grid)) &&
      ("target_rr" %in% names(grid) || !is.null(s0$target_rr))
    s <- .rqa_settings(
      s0$type, if (continuous && !by_target) value("radius") else NULL,
      value("embed"), value("delay"), s0$normalize, s0$rescale, s0$metric,
      value("min_diag"), value("min_vert"), value("theiler"),
      if (by_target) value("target_rr") else NULL
    )
    # A joint plot keeps one radius per variable inside its prepared parts,
    # so a new radius or target has to be prepared again.
    joint <- isTRUE(s0$joint)
    if (joint) {
      new_radius <- "radius" %in% names(grid)
      new_target <- "target_rr" %in% names(grid)
      s$joint <- TRUE
      s$joint_radius <- if (new_radius) {
        value("radius")
      } else if (new_target) {
        NULL
      } else {
        s0$joint_radius
      }
      s$joint_target <- if (new_target) {
        value("target_rr")
      } else if (new_radius) {
        NULL
      } else {
        s0$joint_target
      }
      s$target_rr <- NULL
    }
    reprepare <- !identical(c(s$embed, s$delay), c(s0$embed, s0$delay)) ||
      (joint && any(c("radius", "target_rr") %in% names(grid)))
    pairs <- if (reprepare) .prepare_pairs(x$raw, s) else x$pairs
    res <- .rqa_batch(pairs, x$units, s)
    cbind(data.frame(setting = g), grid[g, , drop = FALSE], x$units,
      res$metrics,
      row.names = NULL
    )
  })
  table <- do.call(rbind, rows)
  int_cols <- c("NRLINE", "maxL", "maxV")
  table[int_cols] <- lapply(table[int_cols], as.integer)
  rownames(table) <- NULL
  structure(
    list(
      settings_table = table, varied = names(varied), kind = x$kind,
      type = s0$type, call = match.call()
    ),
    class = "dynrqa_sensitivity"
  )
}

#' @rdname sensitivity_rqa
#' @export
print.dynrqa_sensitivity <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    "Sensitivity of %s (%s) to %s: %d settings\n", .kind_label(x$kind),
    x$type, paste(x$varied, collapse = ", "),
    length(unique(x$settings_table$setting))
  ))
  .print_preview(.tidy_table(x$settings_table, digits), digits, "summary()")
  invisible(x)
}

#' @rdname sensitivity_rqa
#' @export
summary.dynrqa_sensitivity <- function(object, digits = 2L, ...) {
  .tidy_table(object$settings_table, digits)
}

#' @rdname sensitivity_rqa
#' @export
plot.dynrqa_sensitivity <- function(x, measure = "DET", ...) {
  .check_measure(measure)
  tab <- x$settings_table
  axis_var <- x$varied[1L]
  line_var <- if (length(x$varied) >= 2L) {
    x$varied[2L]
  } else if ("group" %in% names(tab)) {
    "group"
  } else {
    NULL
  }
  key <- if (is.null(line_var)) {
    rep("all units", nrow(tab))
  } else {
    paste(line_var, "=", tab[[line_var]])
  }
  means <- stats::aggregate(tab[[measure]],
    by = list(at = tab[[axis_var]], line = key),
    FUN = \(v) mean(v, na.rm = TRUE)
  )
  series <- split(
    data.frame(at = means$at, value = means$x),
    factor(means$line, levels = unique(key))
  )
  .plot_trajectories(series,
    measure = paste("mean", measure), xlab = axis_var,
    main = sprintf("Sensitivity of %s to %s", measure, axis_var),
    points = TRUE
  )
  invisible(NULL)
}
