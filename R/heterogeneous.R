#' Heterogeneous Recurrence of Each State
#'
#' `heterogeneous_recurrence()` describes *how* a categorical sequence
#' returns to each of its states, or to each run of `order` consecutive
#' states. An ordinary recurrence plot marks every return to a state with
#' the same black dot; heterogeneous recurrence analysis (Yang & Chen 2014;
#' Chen & Yang 2016) tells the returns apart by what came before them.
#'
#' The sequence is mapped to a path of addresses in the plane by an iterated
#' function system: with `K` states coded `1, ..., K`, the address of
#' position `i` is `c[i] = a * c[i - 1] + (cos(2 * pi * s[i] / K),
#' sin(2 * pi * s[i] / K))`, starting from `c[0] = (0, 0)`, with the
#' contraction `a = 0.9999 * sin(pi / K) / (1 + sin(pi / K))`. Two
#' positions have close addresses when the same states preceded them, the
#' most recent ones counting most. For every state (or state sequence) the
#' function takes the Euclidean distances between the addresses of all
#' pairs of its occurrences (the address of the last position of each
#' occurrence), multiplies them by `a^(-order)` and summarises them. Small
#' distances mean that the state is reached again and again through the
#' same history; a wide or uneven spread means that it is reached in
#' different ways.
#'
#' The definitions are those of the Python package `hrqa` 0.1.0 (function
#' `rhrqa()`), which this function reproduces.
#'
#' **The measures depend on the order of the states.** The coding
#' `1, ..., K` places the states around a circle, so states with
#' neighbouring codes get neighbouring addresses. By default the states are
#' coded in their order of first appearance in `x`, across its units in
#' turn, so that every unit shares one coding and one `K`. `states` sets
#' another order. Rotating or reversing the order leaves every measure
#' unchanged; other reorderings change the distances.
#'
#' @param x A categorical result of [rqa()] or [md_rqa()]. With `embed`
#'   above 1 a state is the embedded run of states.
#' @param order Length of the state sequences that are described (default
#'   1, single states).
#' @param bins Number of equal-width bins of the distances used for
#'   `entropy`, `gini` and `divergence` (default 20).
#' @param states The states of `x` in the order in which they are coded,
#'   as a character vector that names every state once. `NULL` (default)
#'   uses the order of first appearance.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per unit and
#'   state (for `order` above 1, per observed state sequence, written
#'   `"a > b"`), in the order of the coding: the unit columns, then
#'   * `state`: the state or state sequence;
#'   * `occurrences`: how many times it occurs;
#'   * `HRR`: heterogeneous recurrence rate, `100 * (occurrences / n)^2`
#'     with `n` the length of the sequence: the percent of the recurrence
#'     plot filled by this state;
#'   * `mean`, `variance` (population variance), `skewness` (third central
#'     moment over `variance^1.5`) and `kurtosis` (fourth central moment
#'     over `variance^2`) of the distances;
#'   * `entropy` (Shannon entropy in bits) and `gini` (one minus the sum of
#'     squared shares) of the distances in `bins` equal bins between their
#'     smallest and largest value;
#'   * `divergence`: Jensen-Shannon divergence (bits) between the distances
#'     of this state and those of all states pooled, in `bins` equal bins
#'     over the pooled range;
#'   * `median` and `iqr` (interquartile range) of the distances.
#'
#'   The distance measures are `NA` for a state that occurs once (it has no
#'   pair of occurrences), for a unit with a missing value (its addresses
#'   are undefined; a warning of class `dynrqa_missing_address` names the
#'   units) and when `x` has a single state. `skewness`, `kurtosis`,
#'   `entropy` and `gini` are also `NA` when all distances of the state are
#'   equal, as with two occurrences. A unit shorter than `order` has no
#'   row.
#'
#' @references
#' Yang, H., & Chen, Y. (2014). Heterogeneous recurrence monitoring and
#' control of nonlinear stochastic processes. *Chaos, 24*(1), 013138.
#' \doi{10.1063/1.4869306}
#'
#' Chen, Y., & Yang, H. (2016). Heterogeneous recurrence representation and
#' quantification of dynamic transitions in continuous nonlinear processes.
#' *The European Physical Journal B, 89*(6), 155.
#' \doi{10.1140/epjb/e2016-60850-y}
#'
#' @seealso [state_recurrence()], [recurrence_times()], [rqa()]
#'
#' @examples
#' fit <- rqa(subset(group_regulation_long, Group <= 2),
#'   actor = "Actor",
#'   action = "Action", time = "Time"
#' )
#' heterogeneous_recurrence(fit)
#' heterogeneous_recurrence(fit, order = 2)
#' @export
heterogeneous_recurrence <- function(x, order = 1L, bins = 20L,
                                     states = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a categorical result of rqa() or md_rqa()."
  )
  .check(
    x$settings$type == "categorical",
    "heterogeneous_recurrence() needs categorical data: states are coded."
  )
  .check(
    x$kind %in% c("auto", "md"),
    paste(
      "heterogeneous_recurrence() needs an rqa() or md_rqa() result:",
      "a state recurs within one sequence."
    )
  )
  .check(.is_count(order), "`order` must be a single integer >= 1.")
  .check(.is_count(bins), "`bins` must be a single integer >= 1.")
  alphabet <- .hetero_alphabet(x, states)
  units <- lapply(seq_along(x$pairs), \(u) {
    px <- x$pairs[[u]]$px
    .hetero_unit(
      match(px$states, alphabet)[px$id], alphabet,
      as.integer(order), as.integer(bins)
    )
  })
  no_address <- vapply(units, \(tab) isTRUE(attr(tab, "missing")), logical(1))
  if (any(no_address)) {
    .warn(
      sprintf(
        paste(
          "%d unit(s) have missing values, so their addresses are",
          "undefined and their distance measures are NA: %s."
        ),
        sum(no_address), paste(x$units$unit[no_address], collapse = ", ")
      ),
      class = "dynrqa_missing_address"
    )
  }
  rows <- lapply(seq_along(units), \(u) {
    cbind(x$units[rep.int(u, nrow(units[[u]])), , drop = FALSE], units[[u]],
      row.names = NULL
    )
  })
  .tidy_table(do.call(rbind, rows), digits)
}

# The states of the whole fit in coding order: first appearance across the
# units in turn, or the order given by the caller.
.hetero_alphabet <- function(x, states) {
  seen <- unique(unlist(lapply(x$pairs, \(pp) {
    pp$px$states[sort(unique(pp$px$id))]
  }), use.names = FALSE))
  if (is.null(states)) {
    return(seen)
  }
  .check(
    is.character(states) && !anyNA(states) && !anyDuplicated(states),
    "`states` must be a character vector that names every state once."
  )
  .check(
    all(seen %in% states),
    sprintf(
      "`states` lacks %s.",
      paste(sQuote(setdiff(seen, states), FALSE), collapse = ", ")
    )
  )
  # a state that never occurs would still change the number of states, and
  # with it every address and distance
  .check(
    all(states %in% seen),
    sprintf(
      "`states` names %s, which the fit does not contain.",
      paste(sQuote(setdiff(states, seen), FALSE), collapse = ", ")
    )
  )
  states
}

# Addresses of the iterated function system: one row per position.
# c[i] = a * c[i - 1] + (cos, sin)(2 * pi * code[i] / n_states), c[0] = 0.
.hetero_address <- function(code, n_states, contraction) {
  theta <- 2 * pi * code / n_states
  cbind(
    as.numeric(stats::filter(cos(theta), contraction, method = "recursive")),
    as.numeric(stats::filter(sin(theta), contraction, method = "recursive"))
  )
}

# The measures of one set of distances, in the order of `.hetero_names`
# without the divergence, which needs every state of the unit.
.hetero_moments <- function(d, bins) {
  if (length(d) == 0L) {
    return(rep(NA_real_, 8L))
  }
  centre <- mean(d)
  variance <- mean((d - centre)^2)
  quartile <- stats::quantile(d, c(0.25, 0.5, 0.75), names = FALSE)
  lo <- min(d)
  hi <- max(d)
  shape <- rep(NA_real_, 4L)
  # equal distances (always so for a single pair) have no spread to bin or
  # to divide by; `hi > lo` compares two elements of `d`, so it is exact
  if (hi > lo) {
    share <- .hetero_bin_counts(d, lo, hi, bins) / length(d)
    share <- share[share > 0]
    shape <- c(
      mean((d - centre)^3) / variance^1.5, mean((d - centre)^4) / variance^2,
      -sum(share * log2(share)), 1 - sum(share^2)
    )
  }
  c(centre, variance, shape, quartile[2L], quartile[3L] - quartile[1L])
}

# Counts of `d` in `bins` equal bins over [lo, hi]; `hi` falls in the last.
.hetero_bin_counts <- function(d, lo, hi, bins) {
  tabulate(pmin(floor((d - lo) * (bins / (hi - lo))), bins - 1) + 1L, bins)
}

# Jensen-Shannon divergence (bits) of every row of counts from their sum.
.hetero_divergence <- function(counts) {
  pooled <- colSums(counts) / sum(counts)
  # sum of p * log2(p / m) over the bins where p > 0 (0 * log 0 = 0)
  half <- \(p, m) sum(p[p > 0] * log2(p[p > 0] / m[p > 0]))
  vapply(seq_len(nrow(counts)), \(g) {
    p <- counts[g, ] / sum(counts[g, ])
    middle <- (p + pooled) / 2
    (half(p, middle) + half(pooled, middle)) / 2
  }, numeric(1))
}

.hetero_names <- c(
  "mean", "variance", "skewness", "kurtosis", "entropy", "gini", "median",
  "iqr"
)

# One unit: `code` is the sequence in the coding of `alphabet` (NA = missing).
.hetero_unit <- function(code, alphabet, order, bins) {
  n <- length(code)
  n_states <- length(alphabet)
  starts <- seq_len(max(n - order + 1L, 0L))
  grams <- matrix(
    code[rep(starts, order) + rep(seq_len(order) - 1L, each = length(starts))],
    ncol = order
  )
  complete <- !is.na(rowSums(grams))
  key <- do.call(paste, c(
    lapply(seq_len(order), \(k) grams[complete, k]), sep = "-"
  ))
  first <- !duplicated(key)
  found <- grams[complete, , drop = FALSE][first, , drop = FALSE]
  # the reference lists state sequences in the order of their codes
  sorted <- do.call(base::order, lapply(seq_len(order), \(k) found[, k]))
  found <- found[sorted, , drop = FALSE]
  # address of the last position of every occurrence, by state sequence
  where <- split(starts[complete] + order - 1L, factor(key, key[first][sorted]))
  occurrences <- lengths(where, use.names = FALSE)
  measures <- matrix(NA_real_,
    nrow = length(where), ncol = length(.hetero_names) + 1L,
    dimnames = list(NULL, c(.hetero_names, "divergence"))
  )
  has_missing <- anyNA(code)
  if (!has_missing && n_states > 1L) {
    contraction <- 0.9999 * sin(pi / n_states) / (1 + sin(pi / n_states))
    # the distances are divided by contraction^order, which reaches zero
    # for very long state sequences
    .check(contraction^order > 0,
      sprintf("`order` = %d is too large for the address scale.", order),
      class = "dynrqa_bad_input"
    )
    address <- .hetero_address(code, n_states, contraction)
    distances <- lapply(where, \(pos) {
      as.vector(stats::dist(address[pos, , drop = FALSE])) / contraction^order
    })
    measures[, .hetero_names] <- t(vapply(
      distances, .hetero_moments, numeric(length(.hetero_names)),
      bins = bins
    ))
    paired <- occurrences > 1L
    pooled <- unlist(distances, use.names = FALSE)
    measures[paired, "divergence"] <- 0
    if (any(paired) && max(pooled) > min(pooled)) {
      counts <- t(vapply(distances[paired], .hetero_bin_counts, numeric(bins),
        lo = min(pooled), hi = max(pooled), bins = bins
      ))
      measures[paired, "divergence"] <- .hetero_divergence(counts)
    }
  }
  out <- data.frame(
    state = vapply(seq_len(nrow(found)), \(g) {
      paste(alphabet[found[g, ]], collapse = " > ")
    }, character(1)),
    occurrences = occurrences,
    HRR = 100 * (occurrences / n)^2,
    measures[, c(
      "mean", "variance", "skewness", "kurtosis", "entropy", "gini",
      "divergence", "median", "iqr"
    ), drop = FALSE],
    stringsAsFactors = FALSE
  )
  attr(out, "missing") <- has_missing
  out
}
