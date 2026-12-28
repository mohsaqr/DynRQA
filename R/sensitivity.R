#' Sensitivity of RQA measures to their settings
#'
#' @description
#' A sensitivity analysis examines how far a recurrence result depends on
#' the settings chosen by the analyst. The radius, the embedding, the
#' minimum line lengths and the Theiler window all influence the measures,
#' and a conclusion is better supported when it holds across a range of
#' plausible values (Marwan et al. 2007; Wallot 2017).
#'
#' `varied()` repeats the analysis of a result over a grid of
#' alternative settings. The grid contains every combination of the values
#' given for the radius or the target recurrence rate, the embedding, the
#' minimum line lengths and the Theiler window. The result provides the
#' measures of every unit under each combination.
#'
#' The data and the remaining settings are those of the fit. For change
#' along a sequence under fixed settings, use [windowed()].
#'
#' `sensitivity_rqa()` is the same function under its full name.
#'
#' @details
#' The type of the data, the normalization, the rescaling and the metric
#' are taken from the fit. Varying `radius` fixes the radius at each value
#' given. Varying `target_rr` determines the radius of each unit for each
#' recurrence rate given. When neither is varied, a result fitted with
#' `target_rr` has the radius of each unit determined again in every
#' setting, and a result fitted with `radius` keeps that radius. For a
#' joint result, a value of `radius` applies to every variable, and with a
#' target the radius of each variable is determined again whenever the
#' Theiler window changes. Each row equals a fresh fit with its settings.
#'
#' @param x A result of [rqa()], [cross()], [md()] or
#'   [joint()]. For the methods: a `dynrqa_sensitivity` result.
#' @param radius,target_rr Optional. Vectors of the values to try, for
#'   continuous data. One of the two can be varied. Default `NULL`, the
#'   value used in `x`.
#' @param embed,delay,min_diag,min_vert,theiler Optional. Vectors of the
#'   values to try. Default `NULL`, the value used in `x`. At least one
#'   setting is varied.
#' @param object A `dynrqa_sensitivity` result.
#' @param measure For `plot()`: the measure to draw. Default `"DET"`.
#' @param log For `plot()`: draw the logarithm to base 10 of the setting
#'   and of the measure (default `FALSE`). On these axes Webber and Zbilut
#'   (2005) look for the first minimum of the determinism over the radius.
#'   Values of 0 have no logarithm and are left out.
#' @param digits Number of decimals shown. Default 2.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_sensitivity`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   setting and unit, with the columns
#'   \describe{
#'     \item{`setting`}{integer: the number of the combination of
#'       settings.}
#'     \item{the varied settings}{one column for each argument that was
#'       given, named after it, with the value used in that setting.}
#'     \item{the unit columns}{`unit` and the other columns that describe
#'       the unit, as in the result.}
#'     \item{the measures}{the thirteen measures of [rqa()], from `RR` to
#'       `VENTR`.}
#'   }
#'
#'   `print()` returns `x` invisibly. `plot()` draws the mean of a measure
#'   over the units against the first varied setting. It draws one
#'   labelled line per value of a second varied setting, or one per group
#'   when a single setting is varied. It returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is not an RQA result, no setting is
#'     given, the radius and the target recurrence rate are both given,
#'     either is given for categorical data, or a grid vector holds a value
#'     that is not valid for its setting (e.g. `embed = 1.9`, a negative
#'     `theiler`, a missing value). Every value is checked before the grid
#'     is built.}
#'   \item{`dynrqa_too_short`}{A sequence is too short for an embedding
#'     in the grid.}
#' }
#' A value that is not valid raises the conditions of [rqa()].
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' Wallot, S. (2017). Recurrence quantification analysis of processes and
#' products of discourse: A tutorial in R. *Discourse Processes, 54*(5-6),
#' 382-405. \doi{10.1080/0163853X.2017.1297921}
#'
#' Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification analysis
#' of nonlinear dynamical systems. In M. A. Riley & G. C. Van Orden (Eds.),
#' *Tutorials in contemporary nonlinear methods for the behavioral sciences*
#' (pp. 26-94). National Science Foundation.
#'
#' @seealso [rqa()] for the settings. [radius()] and
#'   [delay()] to choose them. [windowed()] for change along
#'   the sequence.
#'
#' @examples
#' sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
#' grid <- varied(sun,
#'   radius = c(0.2, 0.3, 0.4, 0.5),
#'   min_diag = c(2, 3)
#' )
#' grid
#' plot(grid, measure = "DET")
#' @export
varied <- function(x, radius = NULL, target_rr = NULL, embed = NULL,
                            delay = NULL, min_diag = NULL, min_vert = NULL,
                            theiler = NULL) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross() or md()."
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
  .check_grid(varied)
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
    # A joint target is calibrated per variable on the cells the Theiler
    # window leaves, so a new window needs new radii too.
    reprepare <- !identical(c(s$embed, s$delay), c(s0$embed, s0$delay)) ||
      (joint && any(c("radius", "target_rr") %in% names(grid))) ||
      (joint && !is.null(s$joint_target) && s$theiler != s0$theiler)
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

#' @rdname varied
#' @export
sensitivity_rqa <- varied

# Every value of every supplied grid vector is checked before expand.grid()
# and as.integer() see it: 1.9 is not an embedding dimension.
.check_grid <- function(varied) {
  counts <- c(embed = 1, delay = 1, min_diag = 1, min_vert = 1, theiler = 0)
  lapply(names(varied), \(nm) {
    v <- varied[[nm]]
    ok <- is.numeric(v) && length(v) >= 1L && !anyNA(v) &&
      all(vapply(v, \(e) {
        if (nm %in% names(counts)) {
          .is_count(e, min = counts[[nm]])
        } else if (nm == "radius") {
          is.finite(e) && e >= 0
        } else {
          is.finite(e) && e > 0 && e <= 100
        }
      }, logical(1)))
    what <- if (nm %in% names(counts)) {
      sprintf("whole numbers >= %d", as.integer(counts[[nm]]))
    } else if (nm == "radius") {
      "finite numbers >= 0"
    } else {
      "percentages in (0, 100]"
    }
    .check(ok, sprintf("`%s` must be a non-empty vector of %s.", nm, what))
  })
  invisible(TRUE)
}

#' @rdname varied
#' @export
print.dynrqa_sensitivity <- function(x, digits = 2L, ...) {
  .print_result(x, digits)
}

#' @rdname varied
#' @export
summary.dynrqa_sensitivity <- function(object, digits = 2L, ...) {
  .tidy_table(object$settings_table, digits)
}

#' @rdname varied
#' @export
plot.dynrqa_sensitivity <- function(x, measure = "DET", log = FALSE, ...) {
  .check_measure(measure)
  .check(
    is.logical(log) && length(log) == 1L && !is.na(log),
    "`log` must be TRUE or FALSE."
  )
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
  if (log) {
    # a value of 0 has no logarithm: those points are left out
    means <- means[which(means$at > 0 & means$x > 0), , drop = FALSE]
    means$at <- log10(means$at)
    means$x <- log10(means$x)
  }
  series <- split(
    data.frame(at = means$at, value = means$x),
    factor(means$line, levels = unique(key))
  )
  # a point is a mean only when several rows share its place on the plot:
  # several units, or settings varied beyond the two that are drawn
  averaged <- c(
    if (length(unique(tab$unit)) > 1L && !identical(line_var, "group")) {
      sprintf("%d units", length(unique(tab$unit)))
    } else if (identical(line_var, "group")) {
      "the units of each group"
    },
    if (length(x$varied) > 2L) paste(x$varied[-(1:2)], collapse = ", ")
  )
  .plot_trajectories(series,
    measure = paste0(
      if (log) "log10 ", if (length(averaged)) "mean ", measure
    ),
    xlab = paste0(if (log) "log10 ", axis_var),
    main = sprintf("Sensitivity of %s to %s", measure, axis_var),
    subtitle = if (length(averaged)) {
      paste("mean over", paste(averaged, collapse = " and over "))
    },
    points = TRUE
  )
  invisible(NULL)
}
