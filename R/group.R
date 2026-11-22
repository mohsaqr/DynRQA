#' RQA Measures by Group
#'
#' `group_measures()` summarises the RQA measures of a result by group: for
#' each group and measure, the number of units, their mean and standard
#' deviation, and a bootstrap percentile confidence interval of the mean.
#' The measures are computed per sequence and then averaged, each unit
#' counting once; the sequences themselves are never joined, which would
#' create recurrences across the seams.
#'
#' Units with an undefined measure (`NA`) do not enter that measure's row;
#' `n` counts the units used. The interval resamples independent blocks:
#' whole actors when an actor contributes several units (`block = "auto"`
#' or `"actor"`), single units otherwise. It follows
#' `boot::boot.ci(type = "perc")` (Davison & Hinkley 1997). With fewer than
#' three blocks a percentile interval has at most three distinct values, so
#' the interval is `NA` and the row is descriptive. The interval is also
#' `NA` for pairs ([cross_rqa()]) under `block = "auto"`, because pairs that
#' share an actor are not independent.
#'
#' Sequences of unequal length are not directly comparable, since RQA
#' measures depend on the size of the plot (Thaikkandi & Sharika 2023). Pass
#' a [window_rqa()] result to compare them on equal-sized windows: each unit
#' is first summarised by the mean of its windows, then the units are
#' averaged as above. This route rests on one preprint and has no reference
#' implementation, so treat its rows as descriptive.
#'
#' @param x A result of [rqa()], [cross_rqa()], [md_rqa()] or [joint_rqa()],
#'   or a [window_rqa()] result.
#' @param group Name of the unit column to summarise by (default `"group"`;
#'   also `"actor"`, `"session"` or `"team"` when the units have them).
#' @param measures Measures to summarise (default `RR`, `DET`, `L`, `ENTR`,
#'   `LAM`, `TT`).
#' @param iter Number of bootstrap resamples (default 1000).
#' @param ci Confidence level of the interval (default 0.95).
#' @param block `"auto"` (block by actor when an actor has several units),
#'   `"actor"` or `"none"` (every unit is its own block).
#' @param seed Optional seed; the caller's random number state is restored.
#' @param digits Decimals of the returned table (default 2).
#' @param interval `"percentile"` (default) or `"bca"`, the bias-corrected
#'   and accelerated interval (Efron 1987), as in [compare_rqa()].
#'
#' @return A data frame (class `dynrqa_table`) with one row per group and
#'   measure: `group`, `measure`, `n` (units used), `n_blocks` (independent
#'   blocks among them), `mean`, `sd`, and `lower` and `upper` (the interval
#'   of the mean). Groups appear in the order of their first unit.
#'
#' @references
#' Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
#' application*. Cambridge University Press.
#'
#' Efron, B. (1987). Better bootstrap confidence intervals. *Journal of the
#' American Statistical Association, 82*(397), 171-185.
#'
#' Thaikkandi, S., & Sharika, K. M. (2023). Analyzing time series of unequal
#' durations using multidimensional recurrence quantification analysis
#' (MdRQA): validation and implementation using Python. *arXiv*,
#' 2307.11675.
#'
#' @seealso [rqa()], [compare_rqa()], [window_rqa()]
#'
#' @examples
#' # teams 1-100 are high achievers, 101-200 low: take ten of each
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
