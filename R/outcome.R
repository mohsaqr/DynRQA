#' Correlate recurrence measures with an outcome of the units
#'
#' @description
#' `outcome_correlations()` relates the recurrence measures of a result to a
#' variable that was measured once per unit, such as a grade, a rating of
#' trust in a team or a score on a test. One row of the result is the
#' correlation of one measure with one outcome, with its confidence interval
#' and test.
#'
#' A recurrence measure describes one sequence. Whether more repetition or
#' more predictable behaviour goes with a better outcome is a question about
#' many sequences, and the studies that ask it correlate the measures with
#' the outcome over units (Landfair et al. 2026) or compare them between
#' groups ([compared()]).
#'
#' A correlation does not show that the outcome depends on the recurrence
#' structure. Recurrence measures also depend on the length of a sequence
#' (see [group_measures()]), so that a correlation over sequences of unequal
#' length can reflect their length.
#'
#' @details
#' The outcome is matched to the units through `by`. When several units
#' share one value of `by`, for example several sessions of one actor or
#' several pairs of one team, their measures are averaged first, so that
#' each value of `by` enters the correlation once. A [windowed()] result
#' gives each unit the mean of its windows. Units without an outcome, and
#' units in which a measure is undefined, are left out; `n` reports how many
#' entered.
#'
#' The test and the interval are those of [stats::cor.test()]. They assume
#' independent units. The pairs of a cross-recurrence result that share a
#' participant are not independent: the correlation is then given without
#' test and interval.
#'
#' The p-values are not adjusted for the number of measures and outcomes
#' that are tested; [stats::p.adjust()] adjusts them.
#'
#' @param x A `dynrqa` result of any of the four analyses, or a
#'   [windowed()] result.
#' @param outcome A data frame with one row per unit: the column named in
#'   `id` and one or more numeric columns, each of which is an outcome.
#' @param id Name of the column of `outcome` that identifies the units.
#'   Default: the name given in `by`.
#' @param by Name of the unit column of `x` whose values `id` holds
#'   (default `"unit"`). The columns `actor`, `team`, `session` and `group`
#'   can be used when the units have them.
#' @param measures Names of the measures to correlate, from the thirteen of
#'   [rqa()]; at least one, each named once. Default `RR`, `DET`, `L`,
#'   `ENTR`, `LAM` and `TT`.
#' @param method The correlation:
#'   \itemize{
#'     \item `"pearson"` (default): the product-moment correlation, with a
#'       confidence interval from Fisher's z transformation. It measures a
#'       linear relation and is sensitive to single extreme units.
#'     \item `"spearman"`: the correlation of the ranks, for a relation that
#'       rises or falls without being linear. No interval is given.
#'     \item `"kendall"`: Kendall's tau, also based on ranks and less
#'       affected by ties. No interval is given.
#'   }
#' @param ci Confidence level of the interval; between 0 and 1 (default
#'   0.95).
#' @param digits Number of decimals in the returned table (default 2).
#'
#' @return A data frame of class `dynrqa_table`, one row per outcome and
#'   measure, with the columns:
#'   \describe{
#'     \item{`outcome`}{character: the outcome column.}
#'     \item{`measure`}{character: the recurrence measure.}
#'     \item{`n`}{integer: the units (values of `by`) with both a measure
#'       and an outcome.}
#'     \item{`r`}{numeric: the correlation, from -1 to 1. It is `NA` with
#'       fewer than three units, or when the measure or the outcome does not
#'       vary.}
#'     \item{`lower`, `upper`}{numeric: the bounds of the confidence
#'       interval of a Pearson correlation. They are `NA` with fewer than
#'       four units, for the rank correlations and where no test is given.}
#'     \item{`p`}{numeric: the p-value of the test that the correlation is
#'       0, two-sided and never rounded. The rank correlations use the
#'       normal approximation. It is `NA` where `r` is `NA` and where no
#'       test is given.}
#'   }
#'
#' @section Errors:
#' \describe{
#'   \item{`dynrqa_missing_column`}{`id` is not a column of `outcome`, `by`
#'     is not a unit column of `x`, or the result lacks one of the
#'     measures.}
#'   \item{`dynrqa_bad_input`}{`outcome` has no numeric column, a unit
#'     appears in more than one of its rows, none of its units is in `x`,
#'     or another argument is invalid.}
#' }
#'
#' @references
#' Landfair, J. T., Peel, M. A., Johnson, C. J., Amazeen, P. G., & Cooke,
#' N. J. (2026). Applications of categorical recurrence quantification
#' analysis to communications in teams: Lessons learned and best practices.
#' *Journal of Cognitive Engineering and Decision Making*.
#' \doi{10.1177/15553434261494809}
#'
#' @seealso [compared()] and [group_measures()] for differences between
#'   groups; [summary()][rqa] for the table of measures per unit.
#'
#' @examples
#' # Recurrence of the motivation ratings of each learner
#' fit <- rqa(regulation_diary,
#'   actor = "name", value = "Motivation", order = "occasion",
#'   target_rr = 10
#' )
#'
#' # Outcome: the mean self-efficacy rating of each learner
#' efficacy <- aggregate(Efficacy ~ name, data = regulation_diary, FUN = mean)
#'
#' # The radius fixes the recurrence rate, so the line measures are used
#' outcome_correlations(fit, efficacy, id = "name",
#'                      measures = c("DET", "L", "LAM", "TT"))
#' @export
outcome_correlations <- function(x, outcome, id = by, by = "unit",
                                 measures = c(
                                   "RR", "DET", "L", "ENTR", "LAM", "TT"
                                 ),
                                 method = c("pearson", "spearman", "kendall"),
                                 ci = 0.95, digits = 2L) {
  .check(
    inherits(x, c("dynrqa", "dynrqa_window")),
    "`x` must be a result of rqa(), cross(), md(), joint() or windowed()."
  )
  method <- match.arg(method)
  .check(
    is.numeric(ci) && length(ci) == 1L && ci > 0 && ci < 1,
    "`ci` must be a single number between 0 and 1."
  )
  digits <- .check_digits(digits)
  .check(
    is.character(by) && length(by) == 1L && !is.na(by),
    "`by` must name one unit column of `x`."
  )
  .check(
    is.character(id) && length(id) == 1L && !is.na(id),
    "`id` must name one column of `outcome`."
  )
  .check(
    is.data.frame(outcome) && nrow(outcome) >= 1L,
    "`outcome` must be a data frame with one row per unit."
  )
  available <- if (inherits(x, "dynrqa")) names(x$metrics) else names(x$windows)
  .check_measures(measures, available)
  units <- .unit_measures(x, measures)
  .check(
    by %in% setdiff(names(units), .rqa_measures),
    sprintf(
      "`by`: the units have no column %s. Their columns are %s.",
      sQuote(by, FALSE),
      paste(setdiff(names(units), c(.rqa_measures, "n", "n_x", "n_y")),
        collapse = ", "
      )
    ),
    class = "dynrqa_missing_column"
  )
  .check_cols(outcome, id, "id")
  key <- as.character(outcome[[id]])
  .check(
    !anyNA(key) && anyDuplicated(key) == 0L,
    sprintf(
      "`outcome` must have one row per unit: column %s repeats or misses a value.",
      sQuote(id, FALSE)
    )
  )
  numeric_cols <- setdiff(
    names(outcome)[vapply(outcome, is.numeric, logical(1))], id
  )
  .check(
    length(numeric_cols) >= 1L,
    "`outcome` has no numeric column besides `id`."
  )
  unit_key <- as.character(units[[by]])
  .check(
    any(unit_key %in% key),
    sprintf(
      "None of the values of %s in `outcome` is a value of %s in `x`.",
      sQuote(id, FALSE), sQuote(by, FALSE)
    )
  )
  # each value of `by` enters once: the mean of its units
  ids <- unique(unit_key[unit_key %in% key])
  by_f <- factor(unit_key, levels = ids)
  values <- lapply(units[measures], \(v) {
    as.numeric(tapply(v, by_f, \(u) .mean_or_na(u[!is.na(u)])))
  })
  # pairs that share a participant are dependent: no test, no interval
  inference <- !.shared_participants(units, unit_key, unit_key %in% ids)
  grid <- expand.grid(
    measure = measures, outcome = numeric_cols, stringsAsFactors = FALSE
  )
  rows <- lapply(seq_len(nrow(grid)), \(r) {
    cbind(
      data.frame(
        outcome = grid$outcome[r], measure = grid$measure[r],
        stringsAsFactors = FALSE
      ),
      .correlation_row(
        values[[grid$measure[r]]],
        outcome[[grid$outcome[r]]][match(ids, key)],
        method, ci, inference
      )
    )
  })
  .tidy_table(do.call(rbind, rows), digits)
}

# Correlation of two vectors over their complete pairs, with the interval
# and the test of stats::cor.test(). Fewer than three pairs, or a vector
# that does not vary, give no correlation.
.correlation_row <- function(a, b, method, ci, inference) {
  ok <- is.finite(a) & is.finite(b)
  a <- a[ok]
  b <- b[ok]
  n <- length(a)
  none <- data.frame(
    n = n, r = NA_real_, lower = NA_real_, upper = NA_real_, p = NA_real_
  )
  if (n < 3L || length(unique(a)) < 2L || length(unique(b)) < 2L) {
    return(none)
  }
  test <- if (method == "pearson") {
    stats::cor.test(a, b, method = method, conf.level = ci)
  } else {
    stats::cor.test(a, b, method = method, exact = FALSE)
  }
  interval <- test$conf.int %||% c(NA_real_, NA_real_)
  data.frame(
    n = n, r = unname(test$estimate),
    lower = if (inference) interval[1L] else NA_real_,
    upper = if (inference) interval[2L] else NA_real_,
    p = if (inference) test$p.value else NA_real_
  )
}
