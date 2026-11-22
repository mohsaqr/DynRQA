#' RQA measures by group
#'
#' @description
#' A summary by group describes the typical recurrence structure of the
#' sequences in each group. The measures are computed for each sequence
#' and then averaged, so that each unit contributes once. The sequences
#' are kept separate, because joining them would create recurrences across
#' the points where they meet.
#'
#' `group_measures()` summarizes the measures of a result by group. For
#' each group and measure, the result provides the number of units, their
#' mean and standard deviation, together with a bootstrap confidence
#' interval of the mean.
#'
#' To test the difference between two groups, use [compare_rqa()].
#'
#' @details
#' Units in which a measure is undefined do not enter the row of that
#' measure, and `n` reports the units used. The interval resamples
#' independent blocks. With `block = "auto"`, a block is a whole actor
#' when an actor contributes several units, and a single unit otherwise.
#' With `"actor"`, a block is always an actor, which requires units with
#' an `actor` column. With `"none"`, every unit is its own block. The
#' percentile interval follows the `boot.ci()` function of the boot
#' package (Davison & Hinkley 1997).
#'
#' With fewer than three blocks, a percentile interval has at most three
#' distinct values. The interval is then `NA`, and the row is descriptive.
#' The interval is also `NA` for the pairs of a cross-recurrence result
#' under `block = "auto"`, because pairs that share an actor are not
#' independent.
#'
#' @section Sequences of unequal length:
#' Recurrence measures depend on the size of the plot, so that sequences
#' of unequal length are not directly comparable (Thaikkandi & Sharika
#' 2023). A [window_rqa()] result allows a comparison on windows of equal
#' size. Each unit is then first summarized by the mean of its windows,
#' over the windows in which the measure is defined, and the units are
#' averaged as described above. This approach rests on one preprint and
#' has no reference implementation, so that its rows are best read as
#' descriptive.
#'
#' @param x A `dynrqa` result of any of the four analyses, or a
#'   [window_rqa()] result.
#' @param group Name of the unit column to summarize by. Default
#'   `"group"`. The columns `actor`, `session` and `team` can also be used
#'   when the units have them.
#' @param measures Names of the measures to summarize, from the thirteen of
#'   [rqa()]. Default `RR`, `DET`, `L`, `ENTR`, `LAM` and `TT`.
#' @param iter Number of bootstrap resamples; a positive integer. Default
#'   1000.
#' @param ci Confidence level of the interval; between 0 and 1. Default
#'   0.95.
#' @param block Resampling unit: `"auto"` (default), `"actor"` or
#'   `"none"`. See *Details*.
#' @param seed Optional. Seed for the resamples; a single number. The
#'   random number state of the caller is restored afterwards.
#' @param digits Number of decimals in the returned table. Default 2.
#' @param interval `"percentile"` (default) or `"bca"`, the bias-corrected
#'   and accelerated interval of Efron (1987), as in [compare_rqa()].
#'
#' @return A data frame of class `dynrqa_table`, one row per group and
#'   measure, with the columns
#'   \describe{
#'     \item{`group`}{character: the group. Groups appear in the order of
#'       their first unit.}
#'     \item{`measure`}{character: the measure.}
#'     \item{`n`}{integer: the units in which the measure is defined.}
#'     \item{`n_blocks`}{integer: the independent blocks among them.}
#'     \item{`mean`, `sd`}{numeric: the mean and the standard deviation
#'       of the measure over those units. The standard deviation is `NA`
#'       for a single unit.}
#'     \item{`lower`, `upper`}{numeric: the bounds of the interval of the
#'       mean. They are `NA` where no interval is given.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_missing_column`}{The units have no column of the name
#'     given in `group`, or the result lacks one of the measures.}
#'   \item{`dynrqa_bad_input`}{Any other invalid argument.}
#'   \item{`dynrqa_no_interval`}{This warning reports how many of the
#'     bias-corrected intervals could not be computed. This happens when
#'     the values do not vary or every bootstrap mean lies on one side of
#'     the estimate.}
#' }
#'
#' @references
#' Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
#' application*. Cambridge University Press.
#' \doi{10.1017/CBO9780511802843}
#'
#' Efron, B. (1987). Better bootstrap confidence intervals. *Journal of the
#' American Statistical Association, 82*(397), 171-185.
#' \doi{10.1080/01621459.1987.10478410}
#'
#' Thaikkandi, S., & Sharika, K. M. (2023). Analyzing time series of unequal
#' durations using multidimensional recurrence quantification analysis
#' (MdRQA): Validation and implementation using Python. *arXiv*,
#' 2307.11675. \doi{10.48550/arXiv.2307.11675}
#'
#' @seealso [compare_rqa()] to test differences between the groups.
#'   [window_rqa()] for equal-sized windows. [rqa()] for the `group`
#'   argument.
#'
#' @examples
#' # Teams 1 to 100 are high achievers and 101 to 200 low: ten of each.
#' students <- subset(group_regulation_long, Group <= 10 | Group > 190)
#' fit <- rqa(students,
#'   actor = "Actor", action = "Action", time = "Time",
#'   group = "Achiever"
#' )
#' group_measures(fit, iter = 500, seed = 1)
#' @export
group_measures <- function(x, group = "group",
                           measures = c("RR", "DET", "L", "ENTR", "LAM", "TT"),
                           iter = 1000L, ci = 0.95,
                           block = c("auto", "actor", "none"), seed = NULL,
                           digits = 2L, interval = c("percentile", "bca")) {
  .check(
    inherits(x, c("dynrqa", "dynrqa_window")),
    "`x` must be a result of rqa(), cross_rqa(), md_rqa() or window_rqa()."
  )
  block <- match.arg(block)
  interval <- match.arg(interval)
  iter <- .check_iter(iter)
  .check(iter >= 1L, "`iter` must be at least 1.")
  .check(
    is.numeric(ci) && length(ci) == 1L && ci > 0 && ci < 1,
    "`ci` must be a single number between 0 and 1."
  )
  .check(
    is.character(measures) && length(measures) >= 1L,
    "`measures` must name at least one measure."
  )
  lapply(measures, .check_measure)
  available <- if (inherits(x, "dynrqa")) names(x$metrics) else names(x$windows)
  .check(
    all(measures %in% available),
    sprintf(
      "This result has no measure %s; recompute it with this version.",
      paste(sQuote(setdiff(measures, available), FALSE), collapse = ", ")
    ),
    class = "dynrqa_missing_column"
  )
  units <- .unit_measures(x, measures)
  .check(
    is.character(group) && length(group) == 1L && group %in% names(units) &&
      !group %in% c("unit", measures),
    sprintf(paste0(
      "The units have no %s column. Pass `group =` to rqa() (or name a ",
      "unit column)."
    ), sQuote(paste(group, collapse = ", "), FALSE)),
    class = "dynrqa_missing_column"
  )
  .check(
    block != "actor" || "actor" %in% names(units),
    "block = \"actor\" needs units with an `actor` column."
  )
  repeated_actor <- "actor" %in% names(units) && anyDuplicated(units$actor) > 0L
  blocks <- if (block == "actor" || (block == "auto" && repeated_actor)) {
    units$actor
  } else {
    as.character(seq_len(nrow(units)))
  }
  # Pairs sharing an actor are dependent; without a block that says how,
  # their rows stay descriptive.
  inference <- !(x$kind == "cross" && block == "auto")

  labels <- as.character(units[[group]])
  grid <- expand.grid(
    measure = measures, level = seq_along(unique(labels)),
    stringsAsFactors = FALSE
  )
  levels <- unique(labels)
  rows <- .with_seed(seed, lapply(seq_len(nrow(grid)), \(r) {
    g <- levels[grid$level[r]]
    v <- units[[grid$measure[r]]]
    use <- which(labels %in% g & !is.na(v))
    cbind(
      data.frame(
        group = g, measure = grid$measure[r], stringsAsFactors = FALSE
      ),
      .mean_with_ci(v[use], blocks[use], iter, ci, inference, interval)
    )
  }))
  table <- do.call(rbind, rows)
  lost <- sum(is.na(table$lower) & table$n_blocks >= 3L)
  if (interval == "bca" && inference && lost > 0L) {
    .warn(
      sprintf(
        paste0(
          "%d BCa interval(s) could not be computed and are NA: the ",
          "values do not vary, or every bootstrap mean lies on one side ",
          "of the estimate."
        ),
        lost
      ),
      "dynrqa_no_interval"
    )
  }
  .tidy_table(table, digits)
}

# One row per unit with its unit columns and `measures`. A windowed result
# gives each unit the mean of its windows, over the windows where the measure
# is defined.
.unit_measures <- function(x, measures) {
  if (inherits(x, "dynrqa")) {
    return(x$metrics)
  }
  w <- x$windows
  unit_f <- factor(w$unit, levels = unique(w$unit))
  first <- !duplicated(w$unit)
  # every column before `window` describes the unit
  unit_cols <- names(w)[seq_len(match("window", names(w)) - 1L)]
  means <- lapply(w[measures], \(v) {
    as.numeric(tapply(v, unit_f, \(u) .mean_or_na(u[!is.na(u)])))
  })
  cbind(w[first, unit_cols, drop = FALSE], as.data.frame(means),
    row.names = NULL
  )
}

# Mean, SD and block-bootstrap percentile interval of one measure in one
# group. `blocks` are the independent resampling units. Fewer than three
# blocks give no interval.
.mean_with_ci <- function(v, blocks, iter, ci, inference,
                          method = "percentile") {
  rows_of <- split(seq_along(v), factor(blocks, levels = unique(blocks)))
  n_blocks <- length(rows_of)
  interval <- if (inference && n_blocks >= 3L) {
    boot <- vapply(seq_len(iter), \(b) {
      pick <- sample.int(n_blocks, n_blocks, replace = TRUE)
      mean(v[unlist(rows_of[pick], use.names = FALSE)])
    }, numeric(1))
    if (method == "bca") {
      .bca_ci(
        boot, mean(v),
        .jack_influence(\(rows) mean(v[rows]), rows_of, rep(1L, n_blocks)), ci
      )
    } else {
      .percentile_ci(boot, ci)
    }
  } else {
    c(NA_real_, NA_real_)
  }
  data.frame(
    n = length(v), n_blocks = n_blocks, mean = .mean_or_na(v),
    sd = if (length(v) >= 2L) stats::sd(v) else NA_real_,
    lower = interval[1L], upper = interval[2L]
  )
}
