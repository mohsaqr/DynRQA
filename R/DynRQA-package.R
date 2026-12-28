#' Recurrence Quantification Analysis of Sequences, Dyads and Teams
#'
#' @description
#' DynRQA is an R package for recurrence quantification analysis (RQA) of
#' categorical and continuous sequences. It describes the temporal
#' structure of a sequence through its returns to earlier states, the
#' structure that two sequences share, and the joint dynamics of the
#' members of a team or of several variables.
#'
#' The package combines these analyses with tools for choosing their
#' settings, for describing the recurrence plot in more detail, and for
#' assessing uncertainty, significance and robustness. Data are supplied
#' in the long format of the transition network packages, with columns for
#' actor, action, time, session and order, and every table is returned as
#' a tidy data frame.
#'
#' @details
#' A recurrence plot marks every pair of time points at which a sequence
#' is in the same state. For categorical data, two states recur when they
#' match. For continuous data, two points recur when their distance is
#' within a radius. The recurrence measures summarize the recurrent points
#' and the diagonal and vertical lines that they form (Webber & Zbilut
#' 1994; Marwan et al. 2007). The measures are computed in base R without
#' constructing the full recurrence matrix.
#'
#' The data are analysed as supplied. Repeated states and the line of
#' identity are retained, because the Theiler window defaults to 0, and a
#' missing value within a sequence remains a position at which nothing
#' recurs. [recurrence_network()] excludes the line of identity, because
#' its measures are defined without self-loops.
#'
#' @section Recurrence analyses:
#' Use [rqa()] for single sequences and [cross()] for pairs of
#' sequences. [md()] analyses several variables or team members as
#' one multidimensional sequence, and [joint()] analyses them with a
#' separate radius for each variable. [diagonal_profile()] describes lead
#' and lag within pairs, and [window_profile()] follows the profile in
#' sliding windows. [sync_network()] represents a team as a directed
#' network of lagged recurrence.
#'
#' @section Choosing the settings:
#' [delay()] and [embedding()] guide the time-delay
#' embedding of continuous data, and [false_neighbors()] provides an
#' alternative test for the dimension. [shared_embedding()] reduces the
#' estimates of several series to one delay and one dimension. [radius()]
#' determines the radius for a target recurrence rate. [order_patterns()]
#' converts a continuous series into order patterns, which require no
#' radius.
#'
#' @section Preparing the data:
#' [event_series()] unfolds a log of timed events into a regularly sampled
#' series of states. The argument `non_recurrent` of [rqa()] and the
#' other analyses names states that never recur, such as silence.
#'
#' @section Describing the plot:
#' [line_lengths()] and [white_lines()] describe the lines of a
#' recurrence plot. [recurrence_trend()] describes its drift, and
#' [lacunarity()] describes its gaps. [recurrence_network()]
#' represents the plot as a network, and [anisotropy()] compares the two
#' directions of a cross-recurrence plot. [windowed()] follows the
#' measures along a sequence.
#'
#' For categorical data, [state_measures()] and [recurrence_times()]
#' describe recurrence state by state. [heterogeneous()] and
#' [block_entropy()] provide further measures for such data.
#'
#' @section Uncertainty, tests and comparison:
#' [bootstrapped()] provides confidence intervals for the line measures
#' of one plot, and [surrogate()] tests measures against surrogate
#' sequences. [group_measures()] summarizes groups of units, and
#' [compared()] compares them. [outcome_correlations()] relates the
#' measures to an outcome of the units. [varied()] repeats an analysis
#' over alternative settings.
#'
#' @section Interpretation and assumptions:
#' The measures depend on the radius, the embedding, the minimum line
#' lengths, the Theiler window and the length of the sequence. Consult the
#' page of each function for its definitions and conventions. Measures of
#' sequences of unequal length, or measures obtained with different
#' settings, are not directly comparable. A surrogate test refers to the
#' null hypothesis that the surrogates represent. Lead and lag describe
#' the timing of shared states and do not establish influence between
#' sequences.
#'
#' @section Getting started:
#' Printing a result shows its primary table, starting with the column
#' names. `summary()` returns the full primary table as a tidy data frame.
#' [get_results()] returns any table by name, including those available
#' through [line_lengths()] and [lags()]. `plot()` draws one
#' view per call. The examples use four bundled datasets,
#' [group_regulation_long], [step_data], [regulation_diary] and
#' [meeting_turns].
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA): A tutorial in R. *Frontiers in Psychology, 9*, Article 2232.
#' \doi{10.3389/fpsyg.2018.02232}
#'
#' Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
#' physiological systems and states using recurrence plot strategies.
#' *Journal of Applied Physiology, 76*(2), 965-973.
#' \doi{10.1152/jappl.1994.76.2.965}
#'
#' @keywords internal
"_PACKAGE"

# ---- Okabe-Ito palette (values of Nestimate's R/plot-utils.R) --------------
.okabe_ito <- c(
  "#E69F00", "#56B4E9", "#009E73", "#F0E442",
  "#0072B2", "#D55E00", "#CC79A7", "#999999", "#000000"
)

# ---- classed conditions ----------------------------------------------------
.abort <- function(msg, class = "dynrqa_bad_input") {
  stop(errorCondition(msg, class = c(class, "dynrqa_error"), call = NULL))
}

.warn <- function(msg, class) {
  warning(warningCondition(msg,
    class = c(class, "dynrqa_warning"),
    call = NULL
  ))
}

# Argument guard: one line per contract, always a classed error.
.check <- function(ok, msg, class = "dynrqa_bad_input") {
  if (!isTRUE(ok)) .abort(msg, class)
  invisible(TRUE)
}

# A single whole number of at least `min` that fits an integer. Exactly
# whole: 2.999999999 is not a count, and as.integer() would cut it to 2.
.is_count <- function(x, min = 1) {
  is.numeric(x) && length(x) == 1L && is.finite(x) && x >= min &&
    x <= .Machine$integer.max && x == round(x)
}

.check_digits <- function(digits) {
  .check(.is_count(digits, min = 0), "`digits` must be a single integer >= 0.")
  as.integer(digits)
}

# ---- local seed ------------------------------------------------------------
# Evaluate `code` under `seed` and restore the caller's RNG state afterwards.
.with_seed <- function(seed, code) {
  if (is.null(seed)) {
    return(code)
  }
  .check(
    is.numeric(seed) && length(seed) == 1L && is.finite(seed) &&
      abs(seed) <= .Machine$integer.max,
    "`seed` must be NULL or a single finite number."
  )
  genv <- globalenv()
  had_seed <- exists(".Random.seed", envir = genv, inherits = FALSE)
  old_seed <- if (had_seed) get(".Random.seed", envir = genv) else NULL
  on.exit(
    if (had_seed) {
      assign(".Random.seed", old_seed, envir = genv)
    } else if (exists(".Random.seed", envir = genv, inherits = FALSE)) {
      rm(".Random.seed", envir = genv)
    },
    add = TRUE
  )
  set.seed(seed)
  code
}

# ---- tidy tables (Nestimate's .cn_tidy / .cn_fmt / .cn_zap pattern) --------
.is_p_col <- function(nm) grepl("(^|_)p($|_)", nm)

.zap <- function(v) {
  v[!is.na(v) & abs(v) < 1e-10] <- 0
  v
}

# Round every numeric column except p-values, drop row names, mark the table
# so it prints with exact zeros as "0".
.tidy_table <- function(tab, digits = 2L) {
  digits <- .check_digits(digits)
  num <- vapply(tab, is.double, logical(1)) & !.is_p_col(names(tab))
  tab[num] <- lapply(tab[num], \(v) round(.zap(v), digits))
  rownames(tab) <- NULL
  attr(tab, "digits") <- digits
  class(tab) <- c("dynrqa_table", "data.frame")
  tab
}

.fmt_num <- function(v, digits = 2L) {
  r <- round(v, digits)
  ifelse(is.na(v), "NA",
    ifelse(abs(r) < 1e-10, "0", sprintf(paste0("%.", digits, "f"), r))
  )
}

# Measures that are counts: whole numbers of them print without decimals in
# a table that names its measure in each row.
.count_measures <- c("NRLINE", "maxL", "maxV", "NWLINE", "maxW")

.fmt_table <- function(tab, digits = 2L) {
  shown <- as.data.frame(unclass(tab), stringsAsFactors = FALSE)
  attr(shown, "digits") <- NULL
  num <- vapply(shown, is.double, logical(1))
  is_p <- .is_p_col(names(shown))
  counts <- if ("measure" %in% names(shown)) {
    shown$measure %in% .count_measures
  } else {
    rep(FALSE, nrow(shown))
  }
  shown[num & !is_p] <- lapply(shown[num & !is_p], \(v) {
    out <- .fmt_num(v, digits)
    whole <- counts & !is.na(v) & abs(v - round(v)) < 1e-10
    out[whole] <- sprintf("%.0f", v[whole])
    out
  })
  shown[num & is_p] <- lapply(shown[num & is_p], format)
  shown
}

# A formatted table in one block: its columns are never broken into blocks,
# whatever the width of the console.
.print_block <- function(shown) {
  if (nrow(shown) == 0L) {
    return(cat(paste(names(shown), collapse = " "), "\n", sep = ""))
  }
  old <- options(width = 10000L)
  on.exit(options(old))
  print(shown, row.names = FALSE, right = TRUE)
}

# Rows a print shows by default: all of a table of up to 2 * n rows, else
# the first n.
.preview_rows <- function(total, n = 10L) {
  if (total <= 2L * n) total else as.integer(n)
}

# print() of an object: its table and nothing above it. A table longer than
# 20 rows shows its first 10 and says where the rest is.
.print_table <- function(tab, digits = 2L, verb = "summary()") {
  tab <- .tidy_table(tab, digits)
  rows <- .preview_rows(nrow(tab))
  .print_block(.fmt_table(utils::head(tab, rows), digits))
  if (nrow(tab) > rows) {
    cat(sprintf(
      "# ... %d more rows: %s returns them all.\n", nrow(tab) - rows, verb
    ))
  }
}
