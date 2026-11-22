#' Order Patterns of a Continuous Series
#'
#' `order_patterns()` replaces every delay vector of a continuous series by
#' its order pattern: the rank order of its `embed` values (Bandt & Pompe
#' 2002). Two time points of an order-pattern recurrence plot recur when
#' they have the same pattern (Groth 2005; Marwan et al. 2007, sec. 3.2.5),
#' so passing the result to [rqa()] is the order-pattern recurrence
#' analysis:
#' `rqa(order_patterns(x, embed = 3), type = "categorical")`. A pattern
#' depends only on which values are larger, so the plot does not change
#' under any increasing transformation of the data (a change of unit, a
#' logarithm) and is little affected by a slow drift; it needs no radius.
#'
#' The delay vector at time `t` is
#' `(x[t], x[t + delay], ..., x[t + (embed - 1) * delay])`, as in [rqa()].
#' A pattern is written as the ranks of these values in time order, `1` for
#' the smallest: `"123"` is a rise, `"321"` a fall, `"132"` low, high,
#' middle. There are `embed!` patterns without ties, and a series of `n`
#' values gives `n - (embed - 1) * delay` patterns. A delay vector with a
#' missing value has the pattern `NA`.
#'
#' Equal values in a delay vector need a rule, and `ties` chooses it.
#' `"first"` (default) ranks the earlier of two equal values lower, the
#' rule of Bandt and Pompe (2002), so the patterns stay the `embed!`
#' permutations. `"equal"` gives equal values the same rank (`"112"`,
#' `"121"`, ...), which keeps a plateau apart from a rise (Bian et al.
#' 2012) at the price of more patterns. The two rules agree on data
#' without ties. Ties are decided by exact equality of the data values.
#'
#' @param data A numeric vector or `ts`, or several sequences in any form
#'   [rqa()] accepts: a long data frame (with `value`), a wide data frame
#'   or matrix with one sequence per row, or a list of numeric vectors.
#' @param actor,action,value,time,session,order,group,time_threshold
#'   Columns and settings that recover the sequences from long data, as in
#'   [rqa()]. `value` (or `action`) names the numeric column.
#' @param embed Number of values in a pattern, from 2 to 9 (default 3).
#' @param delay Time steps between the values of a pattern (default 1).
#' @param ties `"first"` (default): of two equal values the earlier one
#'   ranks lower. `"equal"`: equal values share a rank.
#'
#' @return For a numeric vector or `ts`: a character vector of patterns,
#'   one per delay vector, ready for [rqa()]. For any other input: a data
#'   frame of class `dynrqa_table` with one row per sequence and delay
#'   vector: the unit columns (`unit`, and `actor`, `session`, `group` when
#'   the input has them), `position` (the time index at which the delay
#'   vector starts) and `pattern`. It goes straight into [rqa()] with
#'   `actor = "unit", action = "pattern"`.
#'
#'   A sequence that is not numeric raises a `dynrqa_bad_input` error and a
#'   sequence with fewer than `(embed - 1) * delay + 1` values a
#'   `dynrqa_too_short` error.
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
#' @seealso [rqa()], [cross_rqa()], [state_recurrence()]
#'
#' @examples
#' head(order_patterns(sunspot.year, embed = 3))
#' sun <- rqa(order_patterns(sunspot.year, embed = 3), type = "categorical")
#' summary(sun)
#'
#' # several sequences: one row per sequence and time point
#' steps <- order_patterns(list(
#'   nile = as.numeric(Nile), lynx = as.numeric(lynx)
#' ), embed = 3)
#' steps
#' summary(rqa(steps, actor = "unit", action = "pattern"))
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
  .tidy_table(table)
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
