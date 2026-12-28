#' Heterogeneous recurrence of each state
#'
#' @description
#' Heterogeneous recurrence analysis describes how a sequence returns to
#' each of its states. An ordinary recurrence plot represents every return
#' to a state in the same way. Heterogeneous recurrence distinguishes the
#' returns by the states that preceded them, and so indicates whether a
#' state is reached through the same history each time or through
#' different histories (Yang & Chen 2014; Chen & Yang 2016).
#'
#' `heterogeneous()` computes the heterogeneous recurrence
#' measures of every state of a categorical sequence, or of every run of
#' `order` consecutive states. The result provides the heterogeneous
#' recurrence rate of each state, together with summaries of the distances
#' between its occurrences in a representation of their histories.
#'
#' The analysis applies to categorical results of [rqa()] and [md()].
#' For the recurrent points and lines of each state, use
#' [state_measures()].
#'
#' `heterogeneous_recurrence()` is the same function under its full name.
#'
#' @details
#' The sequence is mapped to a path of addresses in the plane by an
#' iterated function system. Let the \eqn{K} states be coded 1 to
#' \eqn{K}, and let \eqn{s_i} be the code at position \eqn{i}. The
#' address of position \eqn{i} is
#' \deqn{c_i = a \, c_{i - 1} + \left( \cos \frac{2 \pi s_i}{K}, \;
#'   \sin \frac{2 \pi s_i}{K} \right), \qquad c_0 = (0, 0),}{c[i] =
#'   a c[i - 1] + (cos(2 pi s[i] / K), sin(2 pi s[i] / K)), c[0] = (0, 0),}
#' with the contraction
#' \deqn{a = 0.9999 \, \frac{\sin(\pi / K)}{1 + \sin(\pi / K)}.}{a =
#'   0.9999 sin(pi / K) / (1 + sin(pi / K)).}
#' Two positions have close addresses when the same states preceded them,
#' and the most recent states carry the most weight.
#'
#' For every state, the function takes the address of each of its
#' occurrences. For a state sequence, this is the address of the last
#' position of the occurrence. The Euclidean distances between the
#' addresses of all pairs of occurrences are divided by \eqn{a^m}, where
#' \eqn{m} is `order`, and the measures summarize these distances. Small
#' distances indicate that a state is reached repeatedly through the same
#' history. A wide or uneven spread indicates that it is reached in
#' different ways.
#'
#' The definitions are those of the `rhrqa()` function of the Python
#' package hrqa 0.1.0, which this function reproduces.
#'
#' @section The order of the states:
#' The measures depend on the order in which the states are coded. The
#' coding places the states around a circle, so that states with
#' neighbouring codes receive neighbouring addresses. By default the
#' states are coded in their order of first appearance in `x`, across its
#' units in turn. Every unit therefore shares one coding and one
#' \eqn{K}. The argument `states` sets a different order. Rotating or
#' reversing the order leaves every measure unchanged, and other
#' reorderings change the distances.
#'
#' @param x A categorical result of [rqa()] or [md()]. With `embed`
#'   above 1, a state is the embedded run of states.
#'   For `plot()`: the table that `heterogeneous()` returned.
#' @param order Length of the state sequences that are described; a
#'   positive integer. Default 1, single states.
#' @param bins Number of bins of equal width for the distances; a positive
#'   integer. Default 20. The bins are used for the entropy, the Gini
#'   index and the divergence.
#' @param states Optional. The states of `x` in the order in which they
#'   are coded: a character vector naming every state of `x` once and no
#'   other state. Default `NULL`, the order of first appearance.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and
#'   state, in the order of the coding. With `order` above 1 there is one
#'   row per observed state sequence. The table has the unit columns of the
#'   result and
#'   \describe{
#'     \item{`state`}{character: the state, or the state sequence written
#'       `"a > b"`.}
#'     \item{`occurrences`}{integer: how many times it occurs.}
#'     \item{`HRR`}{numeric: heterogeneous recurrence rate, the percentage
#'       of the recurrence plot filled by this state. It is
#'       \eqn{100 (k / n)^2} for \eqn{k} occurrences in a sequence of
#'       length \eqn{n}.}
#'     \item{`mean`, `variance`}{numeric: the mean and the population
#'       variance of the distances.}
#'     \item{`skewness`, `kurtosis`}{numeric: the third central moment
#'       divided by the variance to the power 1.5, and the fourth central
#'       moment divided by the squared variance.}
#'     \item{`entropy`, `gini`}{numeric: the Shannon entropy in bits and
#'       one minus the sum of squared shares. Both use the distances in
#'       equal bins between their smallest and largest value.}
#'     \item{`divergence`}{numeric: the Jensen-Shannon divergence in bits
#'       between the distances of this state and those of all states
#'       pooled, in equal bins over the pooled range.}
#'     \item{`median`, `iqr`}{numeric: the median and the interquartile
#'       range of the distances.}
#'   }
#'
#'   The distance measures are `NA` in three cases. A state that occurs
#'   once has no pair of occurrences. A unit with a missing value has
#'   undefined addresses. A result with a single state has no distances.
#'   The skewness, the kurtosis, the entropy and the Gini index are also
#'   `NA` when all distances of the state are equal, as with two
#'   occurrences. A unit shorter than `order` has no row.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is not a categorical result of one of
#'     the two analyses named above, `states` does not name every state
#'     once, or another argument is invalid.}
#'   \item{`dynrqa_missing_address`}{This warning names the units that
#'     have a missing value.}
#' }
#'
#' @references
#' Chen, Y., & Yang, H. (2016). Heterogeneous recurrence representation and
#' quantification of dynamic transitions in continuous nonlinear processes.
#' *The European Physical Journal B, 89*(6), 155.
#' \doi{10.1140/epjb/e2016-60850-y}
#'
#' Yang, H., & Chen, Y. (2014). Heterogeneous recurrence monitoring and
#' control of nonlinear stochastic processes. *Chaos, 24*(1), 013138.
#' \doi{10.1063/1.4869306}
#'
#' @seealso [state_measures()] for the recurrent points and lines of
#'   each state. [recurrence_times()] for the times between its
#'   occurrences.
#'
#' @examples
#' students <- subset(group_regulation_long, Group <= 2)
#' fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
#' heterogeneous(fit)
#' heterogeneous(fit, order = 2)
#' @export
heterogeneous <- function(x, order = 1L, bins = 20L,
                                     states = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a categorical result of rqa() or md()."
  )
  .check(
    x$settings$type == "categorical",
    "heterogeneous() needs categorical data: states are coded."
  )
  .check(
    x$kind %in% c("auto", "md"),
    paste(
      "heterogeneous() needs an rqa() or md() result:",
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
  n_states <- length(alphabet)
  contraction <- 0.9999 * sin(pi / n_states) / (1 + sin(pi / n_states))
  addresses <- lapply(x$pairs, \(pp) {
    code <- match(pp$px$states, alphabet)[pp$px$id]
    if (anyNA(code) || n_states < 2L) {
      return(NULL)
    }
    where <- .hetero_address(code, n_states, contraction)
    data.frame(x = where[, 1L], y = where[, 2L], state = alphabet[code])
  })
  .tag_table(.tidy_table(do.call(rbind, rows), digits), "dynrqa_hetero",
    addresses = stats::setNames(addresses, x$units$unit),
    alphabet = alphabet, contraction = contraction,
    states = .state_palette(.fit_states(x))
  )
}

#' @rdname heterogeneous
#' @export
heterogeneous_recurrence <- heterogeneous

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
