#' Order patterns of a continuous series
#'
#' @description
#' Order patterns describe a continuous series through the rank order of
#' neighbouring values. The order pattern of a delay vector records which
#' of its values are larger, and in an order-pattern recurrence plot two
#' time points recur when their patterns are equal (Bandt & Pompe 2002;
#' Groth 2005; Marwan et al. 2007). A pattern is unchanged by any
#' increasing transformation of the data, such as a change of unit or a
#' logarithm. The plot is therefore unchanged by such transformations and
#' little affected by slow drift, and it requires no radius.
#'
#' `order_patterns()` replaces every delay vector of a continuous series
#' by its order pattern. The result provides the sequence of patterns,
#' which [rqa()] analyses as categorical data to give the order-pattern
#' recurrence analysis.
#'
#' @details
#' Let \eqn{m} be `embed` and \eqn{\tau}{tau} be `delay`. The delay
#' vector at time \eqn{t} is
#' \deqn{(x_t, \; x_{t + \tau}, \; \ldots, \; x_{t + (m - 1) \tau}),}{(x[t],
#'   x[t + tau], ..., x[t + (m - 1) tau]),}
#' as in [rqa()]. A pattern is written as the ranks of these values in time
#' order, with 1 for the smallest. The pattern `"123"` is a rise, `"321"`
#' is a fall, and `"132"` is low, high, middle. There are \eqn{m!}
#' patterns without ties, and a series of \eqn{n} values gives
#' \eqn{n - (m - 1) \tau}{n - (m - 1) tau} patterns. A delay vector with a
#' missing value has the pattern `NA`.
#'
#' @section Ties:
#' Equal values in a delay vector require a rule, which `ties` selects.
#' The rule `"first"` ranks the earlier of two equal values lower, as
#' Bandt and Pompe (2002) do, so that the patterns remain the \eqn{m!}
#' permutations. The rule `"equal"` gives equal values the same rank, as
#' in `"112"` or `"121"`. It distinguishes a plateau from a rise (Bian et
#' al. 2012) and produces more patterns. The two rules agree for data
#' without ties. Ties are identified by equality of the stored data
#' values.
#'
#' @inheritParams rqa
#' @param data A numeric vector or time series, or several numeric
#'   sequences in any form that [rqa()] accepts.
#' @param group Optional. Names of the columns to analyse by. Each sequence
#'   is divided into one sequence per group value, as in [rqa()].
#' @param embed Number of values in a pattern; an integer from 2 to 9.
#'   Default 3.
#' @param delay Time steps between the values of a pattern; a positive
#'   integer. Default 1.
#' @param ties Rule for equal values: `"first"` (default) or `"equal"`.
#'   See *Ties*.
#'
#' @return For a numeric vector or a univariate `ts`: a character vector of
#'   patterns, one per delay vector, ready for [rqa()] as categorical
#'   data.
#'
#'   For any other input: a data frame of class `dynrqa_table`, one row per
#'   sequence and delay vector, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow when the input has them.}
#'     \item{`position`}{integer: the time index at which the delay vector
#'       starts.}
#'     \item{`pattern`}{character: the order pattern.}
#'   }
#'   It goes into [rqa()] with `actor = "unit"` and `action = "pattern"`.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{A sequence is not numeric.}
#'   \item{`dynrqa_not_univariate`}{A sequence has several variables.}
#'   \item{`dynrqa_too_short`}{A sequence has fewer values than one delay
#'     vector, which holds \eqn{(m - 1) \tau + 1}{(m - 1) tau + 1}.}
#' }
#' The conditions for reading the data are those of [rqa()].
#'
#' @references
#' Bandt, C., & Pompe, B. (2002). Permutation entropy: A natural complexity
#' measure for time series. *Physical Review Letters, 88*(17), 174102.
#' \doi{10.1103/PhysRevLett.88.174102}
#'
#' Bian, C., Qin, C., Ma, Q. D. Y., & Shen, Q. (2012). Modified
#' permutation-entropy analysis of heartbeat dynamics. *Physical Review E,
#' 85*(2), 021906. \doi{10.1103/PhysRevE.85.021906}
#'
#' Groth, A. (2005). Visualization of coupling in time series by order
#' recurrence plots. *Physical Review E, 72*(4), 046220.
#' \doi{10.1103/PhysRevE.72.046220}
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' @seealso [rqa()] and [cross()] to analyse the patterns.
#'   [state_measures()] for the recurrence of each pattern.
#'
#' @examples
#' # One series: a vector of patterns, analysed as categorical data.
#' patterns <- order_patterns(sunspot.year, embed = 3)
#' head(patterns)
#' sun <- rqa(patterns, type = "categorical")
#' summary(sun)
#'
#' # Several sequences: one row per sequence and delay vector.
#' steps <- order_patterns(regulation_diary,
#'   actor = "name", value = "Motivation", order = "occasion", embed = 3
#' )
#' steps
#' diary <- rqa(steps, actor = "unit", action = "pattern")
#' summary(diary)
#' @export
order_patterns <- function(data, actor = NULL, action = NULL, value = NULL,
                           time = NULL, session = NULL, order = NULL,
                           group = NULL, time_threshold = 900,
                           embed = 3L, delay = 1L,
                           ties = c("first", "equal")) {
  ties <- match.arg(ties)
  action <- .action_arg(action, value)
  # nine values at most: a rank is then one digit of the label
  .check(
    .is_count(embed, min = 2) && embed <= 9,
    "`embed` must be a single integer from 2 to 9."
  )
  .check(.is_count(delay), "`delay` must be a single integer >= 1.")
  input <- .resolve_sequences(data,
    actor = actor, action = action, time = time, session = session,
    order = order, group = group, time_threshold = time_threshold,
    split_group = TRUE
  )
  .check(all(vapply(input$seqs, \(s) NCOL(s) == 1L, logical(1))),
    "order_patterns() works on one variable at a time.",
    class = "dynrqa_not_univariate"
  )
  .check(
    all(vapply(input$seqs, is.numeric, logical(1))),
    "order_patterns() needs numeric data: an order pattern ranks values."
  )
  patterns <- Map(
    \(s, lab) {
      .pattern_labels(s, as.integer(embed), as.integer(delay), ties, lab)
    },
    input$seqs, input$units$unit
  )
  single <- (is.atomic(data) && is.null(dim(data))) ||
    (stats::is.ts(data) && !is.matrix(data))
  if (single) {
    return(patterns[[1L]])
  }
  n_patterns <- lengths(patterns)
  table <- cbind(
    input$units[rep.int(seq_along(patterns), n_patterns), , drop = FALSE],
    position = sequence(n_patterns),
    pattern = unlist(patterns, use.names = FALSE),
    stringsAsFactors = FALSE
  )
  .tag_table(.tidy_table(table), "dynrqa_patterns")
}

# Order-pattern labels of one numeric series: the ranks of every delay
# vector, written in time order as one digit each.
.pattern_labels <- function(v, embed, delay, ties, label) {
  m <- .embed_rows(matrix(as.double(v), ncol = 1L), embed, delay, label)
  cols <- seq_len(embed)
  # `==` on doubles below is deliberate and exact: a tie is two stored data
  # values that are identical, and no arithmetic is done on them.
  # A value counts towards the ranks once per distinct value under "equal":
  # only its first occurrence in the delay vector is counted.
  counted <- lapply(cols, \(j) {
    if (ties == "first") {
      return(rep.int(TRUE, nrow(m)))
    }
    !Reduce(`|`, lapply(seq_len(j - 1L), \(i) m[, i] == m[, j]), FALSE)
  })
  ranks <- lapply(cols, \(k) {
    Reduce(`+`, lapply(cols, \(j) {
      below <- m[, j] < m[, k]
      # "first": an equal value that comes earlier ranks lower
      if (ties == "first" && j < k) below <- below | m[, j] == m[, k]
      below & counted[[j]]
    }), 1L)
  })
  pattern <- do.call(paste0, ranks)
  pattern[rowSums(is.na(m)) > 0L] <- NA_character_
  pattern
}
