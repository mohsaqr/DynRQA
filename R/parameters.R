#' Choose the embedding delay by mutual information or autocorrelation
#'
#' @description
#' A time-delay embedding reconstructs the state of a system from one
#' observed series by combining values that lie a fixed delay apart. The
#' delay is chosen so that successive coordinates carry new information.
#' Fraser and Swinney (1986) proposed the first local minimum of the
#' average mutual information (AMI) between the series and itself shifted
#' in time. A simpler rule takes the first lag at which the
#' autocorrelation has decayed to zero or to 1/e (Kantz & Schreiber 2004).
#'
#' `delay()` computes the AMI or the autocorrelation of every
#' sequence at the lags 0 to `lag_max` and returns the delay indicated by
#' the rule. The result provides the delay for each sequence, together
#' with the curve from which it was read.
#'
#' The delay is used as `delay` in [rqa()]. The autocorrelation describes
#' linear dependence and applies to continuous data, whereas the AMI also
#' covers nonlinear dependence and categorical data.
#'
#' `estimate_delay()` is the same function under its full name.
#'
#' @details
#' A delay is a guide for the embedding. A clear minimum of the AMI, or a
#' clear crossing of the autocorrelation, indicates a lag at which values
#' have become largely independent. A curve that keeps falling up to
#' `lag_max` gives no delay, and the result is then `NA` with a warning.
#'
#' @section Average mutual information:
#' Continuous values are cut into `bins` bins of equal width over their
#' range, and categorical states serve as their own bins. At each lag the
#' pairs of a value and the value `lag` steps later are counted. Let
#' \eqn{p_{ij}} be the joint distribution of these pairs, \eqn{p_i} the
#' distribution of their first values and \eqn{q_j} that of their second
#' values. The AMI is the empirical mutual information
#' \deqn{\sum_{i,j} p_{ij} \log \frac{p_{ij}}{p_i q_j}}{sum_ij p_ij
#'   log(p_ij / (p_i q_j))}
#' with the natural logarithm (Fraser & Swinney 1986). It is never
#' negative, and it is 0 when the values at one end of the pairs are all
#' in one bin. The tseriesChaos and nonlinearTseries packages use one
#' marginal for both ends (a stationary approximation); the two agree
#' when the first and last `lag` values of the series have the same
#' distribution, and differ slightly otherwise. The delay is the first lag
#' at which the AMI stops decreasing, as in the `timeLag()` function of
#' nonlinearTseries. A pair with a missing value is not an observation:
#' the joint distribution and both marginals are computed from the same
#' complete pairs.
#'
#' @section Autocorrelation:
#' With `method = "acf"`, the delay is the first lag at which the
#' autocorrelation is at or below `crossing`. The default gives the first
#' zero of the autocorrelation, and `crossing = exp(-1)` gives its decay
#' to 1/e. The autocorrelation is computed by [stats::acf()]. The rule
#' agrees with `timeLag()` in nonlinearTseries and, for the first zero,
#' with the `"ac_zero"` method of DelayEmbeddings.jl.
#'
#' @inheritParams rqa
#' @param group Optional. Names of the columns to analyse by. Each sequence
#'   is divided into one sequence per group value, as in [rqa()].
#' @param type Type of the data: `"auto"` (default), `"categorical"` or
#'   `"continuous"`. With `"auto"`, numeric input is treated as continuous
#'   and other input as categorical.
#' @param method `"ami"` (default) for the first minimum of the average
#'   mutual information, or `"acf"` for the autocorrelation rule.
#' @param crossing For `method = "acf"`: the level to which the
#'   autocorrelation falls; a number below 1. Default 0.
#' @param lag_max Largest lag; a positive integer. Default 20.
#' @param bins Number of bins of equal width for continuous data; an
#'   integer of 2 or more. Default 16.
#' @param x,object A `dynrqa_delay` result.
#' @param unit For `plot()`: the sequence to draw, given as a label from
#'   the `unit` column or as its row number. Default: the first.
#' @param digits Number of decimals shown. Default 2.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_delay`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   sequence, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow where they apply.}
#'     \item{`delay`}{integer: the chosen delay. It is `NA` when the rule
#'       finds no delay up to `lag_max`.}
#'     \item{`ami` or `acf`}{numeric: the AMI in nats or the
#'       autocorrelation at that delay, named after the method.}
#'   }
#'
#'   [mutual_information()] and [autocorrelation()] return the curve at
#'   every lag. `print()` returns `x` invisibly. `plot()` draws the curve
#'   of one sequence against the lag and marks the chosen delay when there
#'   is one. It returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_not_univariate`}{A sequence has several variables.}
#'   \item{`dynrqa_constant_series`}{A continuous sequence is constant.}
#'   \item{`dynrqa_bad_input`}{The autocorrelation rule is asked for data
#'     that are not numeric, or another argument is invalid.}
#'   \item{`dynrqa_no_minimum`}{This warning reports how many sequences
#'     have no delay.}
#' }
#' The conditions for reading the data are those of [rqa()].
#'
#' @references
#' Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
#' strange attractors from mutual information. *Physical Review A, 33*(2),
#' 1134-1140. \doi{10.1103/PhysRevA.33.1134}
#'
#' Kantz, H., & Schreiber, T. (2004). *Nonlinear time series analysis* (2nd
#' ed.). Cambridge University Press. \doi{10.1017/CBO9780511755798}
#'
#' @seealso [mutual_information()] and [autocorrelation()] for the curves.
#'   [embedding()] and [false_neighbors()] for the embedding
#'   dimension. [radius()] for the radius.
#'
#' @examples
#' lag <- delay(sunspot.year, lag_max = 15)
#' lag
#' plot(lag)
#' @export
delay <- function(data, actor = NULL, action = NULL, value = NULL,
                           time = NULL,
                           session = NULL, order = NULL, group = NULL,
                           time_threshold = 900,
                           type = c("auto", "categorical", "continuous"),
                           lag_max = 20L, bins = 16L,
                           method = c("ami", "acf"), crossing = 0) {
  type <- match.arg(type)
  method <- match.arg(method)
  action <- .action_arg(action, value)
  .check(
    method == "ami" || (is.numeric(crossing) && length(crossing) == 1L &&
      is.finite(crossing) && crossing < 1),
    "`crossing` must be a single number below 1."
  )
  .check(.is_count(lag_max), "`lag_max` must be a single integer >= 1.")
  .check(.is_count(bins, min = 2), "`bins` must be a single integer >= 2.")
  input <- .resolve_sequences(data,
    actor = actor, action = action, time = time, session = session,
    order = order, group = group, time_threshold = time_threshold,
    split_group = TRUE
  )
  .check(all(vapply(input$seqs, \(s) NCOL(s) == 1L, logical(1))),
    "delay() works on one variable at a time.",
    class = "dynrqa_not_univariate"
  )
  type <- .resolve_type(input$seqs, type)
  .check(
    method == "ami" || (type == "continuous" &&
      all(vapply(input$seqs, is.numeric, logical(1)))),
    "method = \"acf\" needs numeric data: use method = \"ami\".",
    class = "dynrqa_bad_input"
  )
  lags <- 0:as.integer(lag_max)
  curves <- lapply(input$seqs, \(s) {
    if (method == "acf") {
      return(.acf_curve(as.numeric(s), as.integer(lag_max)))
    }
    codes <- .bin_codes(s, type, as.integer(bins))
    vapply(lags, \(lag) .ami(codes, lag), numeric(1))
  })
  first <- if (method == "acf") {
    vapply(curves, .first_crossing, integer(1), level = crossing)
  } else {
    vapply(curves, .first_minimum, integer(1))
  }
  if (anyNA(first)) {
    .warn(
      sprintf(
        "%d sequence(s) have no %s up to lag_max = %d: delay is NA.",
        sum(is.na(first)),
        if (method == "acf") {
          sprintf("autocorrelation at or below %s", format(crossing))
        } else {
          "AMI minimum"
        },
        lag_max
      ),
      "dynrqa_no_minimum"
    )
  }
  # The curve and the value at the delay are named after the method.
  curve_table <- do.call(rbind, Map(\(cv, u) {
    cbind(input$units[u, , drop = FALSE],
      lag = lags, value = cv,
      row.names = NULL
    )
  }, curves, seq_along(curves)))
  names(curve_table)[names(curve_table) == "value"] <- method
  delays <- cbind(input$units,
    delay = first,
    value = vapply(seq_along(curves), \(u) {
      if (is.na(first[u])) NA_real_ else curves[[u]][first[u] + 1L]
    }, numeric(1)),
    row.names = NULL
  )
  names(delays)[names(delays) == "value"] <- method
  structure(
    list(
      delays = delays, curve = curve_table, type = type, bins = bins,
      lag_max = as.integer(lag_max), method = method, crossing = crossing,
      call = match.call()
    ),
    class = "dynrqa_delay"
  )
}

#' @rdname delay
#' @export
estimate_delay <- delay

# Autocorrelation at lags 0..lag_max (stats::acf; lags beyond the series
# are NA). Missing values are passed through, as pairs that are not observed.
.acf_curve <- function(v, lag_max) {
  .check(sum(!is.na(v)) >= 2L && stats::var(v, na.rm = TRUE) > 0,
    "A constant sequence has no autocorrelation to estimate.",
    class = "dynrqa_constant_series"
  )
  r <- as.numeric(stats::acf(v,
    lag.max = lag_max, plot = FALSE, na.action = stats::na.pass
  )$acf)
  c(r, rep(NA_real_, lag_max + 1L - length(r)))
}

# First lag (from 0) at which a curve is at or below `level`, as
# nonlinearTseries:::get.position.decays(). Returns the lag, or NA.
.first_crossing <- function(curve, level) {
  hit <- which(curve <= level)
  if (length(hit) == 0L) NA_integer_ else as.integer(hit[1L] - 1L)
}

# Integer bin codes: states for categorical data; equal-width bins over the
# range for continuous data (the maximum falls in the top bin). NA stays NA.
.bin_codes <- function(s, type, bins) {
  if (type == "categorical") {
    v <- as.character(s)
    return(match(v, unique(v[!is.na(v)])))
  }
  v <- as.numeric(s)
  span <- diff(range(v, na.rm = TRUE))
  .check(is.finite(span) && span > 0,
    "A constant sequence has no mutual information to estimate.",
    class = "dynrqa_constant_series"
  )
  u <- (v - min(v, na.rm = TRUE)) / span
  pmin(floor(u * bins), bins - 1L) + 1L
}

# Empirical mutual information (nats) between codes and codes shifted by
# `lag` (Fraser & Swinney 1986). The joint table and the two marginals,
# p(x_t) and p(x_{t+lag}), all come from the same complete pairs, so the
# value is never negative and a pair with a missing value is not an
# observation. Only the pairs that occur are counted (no k x k table).
# Each term is written with counts, n_ab * N / (n_a * n_b), so a constant
# end gives a ratio of exactly 1 and a value of exactly 0.
.ami <- function(codes, lag) {
  n <- length(codes)
  if (lag >= n) {
    return(NA_real_)
  }
  a <- codes[seq_len(n - lag)]
  b <- codes[lag + seq_len(n - lag)]
  keep <- !is.na(a) & !is.na(b)
  a <- a[keep]
  b <- b[keep]
  n_pairs <- length(a)
  if (n_pairs == 0L) {
    return(NA_real_)
  }
  k <- max(codes, na.rm = TRUE)
  # a double key: k * k can exceed the integer range
  key <- (as.numeric(a) - 1) * k + b
  cell <- match(key, unique(key))
  n_ab <- tabulate(cell)
  # the first pair of each cell gives that cell's two codes
  at <- match(seq_along(n_ab), cell)
  n_a <- tabulate(a, k)[a[at]]
  n_b <- tabulate(b, k)[b[at]]
  sum(n_ab / n_pairs * log(n_ab * n_pairs / (n_a * n_b)))
}

# First local minimum of a curve indexed from lag 0, as
# nonlinearTseries:::get.first.minimum(): the first point where the sign
# of the slope rises by at least one. Returns the lag, or NA.
.first_minimum <- function(curve) {
  slope_sign <- sign(diff(curve))
  turns <- which(diff(slope_sign) >= 1)
  if (length(turns) == 0L) NA_integer_ else as.integer(turns[1L])
}

#' @rdname delay
#' @export
print.dynrqa_delay <- function(x, digits = 2L, ...) {
  .print_result(x, digits)
}

#' @rdname delay
#' @export
summary.dynrqa_delay <- function(object, digits = 2L, ...) {
  .tidy_table(object$delays, digits)
}

#' @rdname delay
#' @export
plot.dynrqa_delay <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  idx <- .match_unit(x$delays$unit, unit)
  label <- x$delays$unit[idx]
  # results saved before 0.1.5 keep their curve in `ami`
  stored <- x$curve %||% x$ami
  curve <- stored[stored$unit == label, , drop = FALSE]
  by_acf <- identical(x$method, "acf")
  what <- if (by_acf) "acf" else "ami"
  chosen <- x$delays$delay[idx]
  .plot_curve_with_mark(curve$lag, curve[[what]], chosen,
    xlab = "lag",
    ylab = if (by_acf) "autocorrelation" else {
      "average mutual information (nats)"
    },
    main = sprintf("%s of %s", if (by_acf) "Autocorrelation" else "AMI", label),
    subtitle = if (is.na(chosen)) {
      "no delay chosen"
    } else {
      sprintf(
        "circled: delay %d, %s %s", chosen,
        if (by_acf) "autocorrelation" else "AMI",
        .fmt_num(curve[[what]][match(chosen, curve$lag)], digits)
      )
    }
  )
  invisible(NULL)
}

#' Average mutual information by lag
#'
#' @description
#' The average mutual information between a series and itself shifted by a
#' lag describes how much a value indicates about the value that many
#' steps later. It reflects linear and nonlinear dependence, and its first
#' minimum is a common choice for the embedding delay (Fraser & Swinney
#' 1986).
#'
#' `mutual_information()` returns the curves behind an [delay()]
#' result computed with the default method, with one row per sequence and
#' lag. The curve shows how sharply the minimum is defined.
#'
#' @param x A `dynrqa_delay` result computed with `method = "ami"`.
#' @param unit Optional. Unit labels or row numbers. Default `NULL`, every
#'   sequence.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per sequence and
#'   lag, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow where they apply.}
#'     \item{`lag`}{integer: the lag, from 0 to `lag_max`.}
#'     \item{`ami`}{numeric: the average mutual information in nats. It is
#'       `NA` at a lag the sequence is too short for.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` was computed with `method = "acf"`.}
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#' }
#'
#' @references
#' Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
#' strange attractors from mutual information. *Physical Review A, 33*(2),
#' 1134-1140. \doi{10.1103/PhysRevA.33.1134}
#'
#' @seealso [delay()] for the delay chosen from the curve.
#'   [autocorrelation()] for the linear counterpart.
#'
#' @examples
#' lag <- delay(sunspot.year, lag_max = 10)
#' mutual_information(lag)
#' @export
mutual_information <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_delay") && !identical(x$method, "acf"),
    "`x` must be a result of delay() with method = \"ami\"."
  )
  # results saved before 0.1.5 keep their curve in `ami`
  ami <- x$curve %||% x$ami
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$delays$unit, u), integer(1))
    ami <- ami[ami$unit %in% x$delays$unit[idx], , drop = FALSE]
  }
  .tidy_table(ami, digits)
}

#' Autocorrelation by lag
#'
#' @description
#' The autocorrelation of a series at a lag is the correlation between its
#' values and the values that many steps later. It describes linear
#' dependence, and its first zero or its decay to 1/e is a simple choice
#' for the embedding delay (Kantz & Schreiber 2004).
#'
#' `autocorrelation()` returns the curves behind an [delay()]
#' result computed with the autocorrelation rule, with one row per
#' sequence and lag.
#'
#' @param x A `dynrqa_delay` result computed with `method = "acf"`.
#' @param unit Optional. Unit labels or row numbers. Default `NULL`, every
#'   sequence.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per sequence and
#'   lag, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow where they apply.}
#'     \item{`lag`}{integer: the lag, from 0 to `lag_max`.}
#'     \item{`acf`}{numeric: the autocorrelation, as [stats::acf()]
#'       estimates it. It is `NA` at a lag beyond the series.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` was computed with `method = "ami"`.}
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#' }
#'
#' @references
#' Kantz, H., & Schreiber, T. (2004). *Nonlinear time series analysis* (2nd
#' ed.). Cambridge University Press. \doi{10.1017/CBO9780511755798}
#'
#' @seealso [delay()] for the delay chosen from the curve.
#'   [mutual_information()] for the nonlinear counterpart.
#'
#' @examples
#' lag <- delay(sunspot.year, method = "acf", lag_max = 10)
#' autocorrelation(lag)
#' @export
autocorrelation <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_delay") && identical(x$method, "acf"),
    "`x` must be a result of delay() with method = \"acf\"."
  )
  acf <- x$curve
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$delays$unit, u), integer(1))
    acf <- acf[acf$unit %in% x$delays$unit[idx], , drop = FALSE]
  }
  .tidy_table(acf, digits)
}

#' Choose the embedding dimension by Cao's method
#'
#' @description
#' The embedding dimension is the number of delayed values that represent
#' one state of a system. Cao (1997) determines it from the change in the
#' distance between nearest neighbours when a dimension is added. The
#' statistic \eqn{E1(d)} stops changing once the dimension \eqn{d} is
#' large enough to unfold the dynamics. A second statistic, \eqn{E2(d)},
#' distinguishes deterministic from random data, for which it stays near
#' 1 at every dimension.
#'
#' `embedding()` computes these statistics for every continuous
#' sequence at the dimensions 1 to `dim_max` and returns the dimension at
#' which \eqn{E1} saturates. The result provides the dimension for each
#' sequence, together with the statistics at every dimension.
#'
#' The dimension is used as `embed` in [rqa()]. For the false nearest
#' neighbours test, whose tolerance settings Cao's method was proposed to
#' avoid, use [false_neighbors()].
#'
#' `estimate_embedding()` is the same function under its full name.
#'
#' @details
#' \eqn{E(d)} is the mean ratio of the distance between a point and its
#' nearest neighbour in \eqn{d + 1} dimensions to their distance in
#' \eqn{d} dimensions. \eqn{E^*(d)}{E*(d)} is the mean distance between
#' the values that follow a point and its nearest neighbour. The two
#' statistics are the ratios
#' \deqn{E1(d) = \frac{E(d + 1)}{E(d)}, \qquad
#'   E2(d) = \frac{E^*(d + 1)}{E^*(d)}.}{E1(d) = E(d + 1) / E(d),
#'   E2(d) = E*(d + 1) / E*(d).}
#'
#' The chosen dimension is the first \eqn{d} at which \eqn{E1(d)} reaches
#' `threshold` and changes by less than `max_change`, in relative terms,
#' at \eqn{d + 1}. This is the rule of the `estimateEmbeddingDim()`
#' function of nonlinearTseries. Each sequence is z-scored first, as
#' there. When \eqn{E1} does not saturate below `dim_max`, the dimension
#' is `NA` with a warning.
#'
#' @section Agreement with other software:
#' Distances use the maximum norm, as in Cao (1997), for the neighbour
#' search and for the separation in \eqn{d + 1} dimensions. With
#' `metric = "euclidean"`, the Euclidean distance is used for both.
#' nonlinearTseries 0.3.1 searches neighbours by Euclidean distance and
#' measures the separation with the maximum norm, so that its \eqn{E}
#' agrees with this function at \eqn{d = 1}. \eqn{E} and \eqn{E^*}{E*}
#' equal the statistics of NeuroKit2's `complexity_dimension()` with the
#' method `"afn"` and no Theiler window. Under the maximum norm two
#' neighbours are often equally near, because delay vectors share
#' coordinates. The earlier point is then used, and other implementations
#' may choose the other one.
#'
#' @inheritParams delay
#' @param delay Embedding delay, for example from [delay()]; a
#'   positive integer. Default 1.
#' @param dim_max Largest dimension evaluated; an integer of 3 or more.
#'   Default 10.
#' @param threshold Level of \eqn{E1} that is treated as saturated. Default
#'   0.95.
#' @param max_change Largest relative change of \eqn{E1} that is treated
#'   as stable; a positive number. Default 0.1.
#' @param metric `"maximum"` (default), as in Cao (1997), or `"euclidean"`.
#' @param x,object A `dynrqa_embedding` result.
#'
#' @return An object of class `dynrqa_embedding`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   sequence, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow where they apply.}
#'     \item{`dimension`}{integer: the chosen dimension. It is `NA` when
#'       \eqn{E1} does not saturate below `dim_max`.}
#'     \item{`E1`}{numeric: \eqn{E1} at that dimension.}
#'   }
#'
#'   [cao_statistics()] returns the four statistics at every dimension.
#'   `print()` returns `x` invisibly. `plot()` draws \eqn{E1} and \eqn{E2}
#'   of one sequence against \eqn{d} and names the chosen dimension in the
#'   title. It returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{The data are not continuous or hold a
#'     missing value.}
#'   \item{`dynrqa_not_univariate`}{A sequence has several variables.}
#'   \item{`dynrqa_too_short`}{A sequence is too short for `dim_max` at
#'     this delay.}
#'   \item{`dynrqa_no_dimension`}{This warning reports how many sequences
#'     have no dimension.}
#' }
#' The conditions for reading the data are those of [rqa()].
#'
#' @references
#' Cao, L. (1997). Practical method for determining the minimum embedding
#' dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.
#' \doi{10.1016/S0167-2789(97)00118-8}
#'
#' Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
#' embedding dimension for phase-space reconstruction using a geometrical
#' construction. *Physical Review A, 45*(6), 3403-3411.
#' \doi{10.1103/PhysRevA.45.3403}
#'
#' @seealso [cao_statistics()] for the statistics at every dimension.
#'   [false_neighbors()] for the test of Kennel et al. (1992).
#'   [delay()] for the delay.
#'
#' @examples
#' dims <- embedding(sunspot.year, delay = 3)
#' dims
#' plot(dims)
#' @export
embedding <- function(data, actor = NULL, action = NULL, value = NULL,
                               time = NULL,
                               session = NULL, order = NULL, group = NULL,
                               time_threshold = 900, delay = 1L,
                               dim_max = 10L, threshold = 0.95,
                               max_change = 0.1,
                               metric = c("maximum", "euclidean")) {
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  .check(.is_count(delay), "`delay` must be a single integer >= 1.")
  .check(
    .is_count(dim_max, min = 3),
    "`dim_max` must be a single integer >= 3."
  )
  .check(
    is.numeric(threshold) && length(threshold) == 1L,
    "`threshold` must be a single number."
  )
  .check(
    is.numeric(max_change) && length(max_change) == 1L && max_change > 0,
    "`max_change` must be a single positive number."
  )
  input <- .resolve_sequences(data,
    actor = actor, action = action, time = time, session = session,
    order = order, group = group, time_threshold = time_threshold,
    split_group = TRUE
  )
  .check(.resolve_type(input$seqs, "auto") == "continuous",
    "embedding() needs continuous data: it measures distances.",
    class = "dynrqa_bad_input"
  )
  .check(all(vapply(input$seqs, \(s) NCOL(s) == 1L, logical(1))),
    "embedding() works on one variable at a time.",
    class = "dynrqa_not_univariate"
  )
  dims <- seq_len(as.integer(dim_max))
  stats <- lapply(input$seqs, \(s) {
    v <- as.numeric(s)
    .check(!anyNA(v), "embedding() needs sequences without NA.",
      class = "dynrqa_bad_input"
    )
    z <- (v - mean(v)) / stats::sd(v)
    e <- vapply(
      dims, \(m) .cao_parameters(z, m, as.integer(delay), metric),
      numeric(2)
    )
    e1 <- c(e[1L, -1L] / e[1L, -ncol(e)], NA_real_)
    e2 <- c(e[2L, -1L] / e[2L, -ncol(e)], NA_real_)
    data.frame(
      dimension = dims, E = e[1L, ], E_star = e[2L, ], E1 = e1,
      E2 = e2
    )
  })
  chosen <- vapply(
    stats, \(st) .cao_dimension(st$E1, threshold, max_change),
    integer(1)
  )
  if (anyNA(chosen)) {
    .warn(
      sprintf(
        "E1 does not saturate below dim_max = %d for %d sequence(s).",
        dim_max, sum(is.na(chosen))
      ),
      "dynrqa_no_dimension"
    )
  }
  table <- do.call(rbind, Map(\(st, u) {
    cbind(input$units[u, , drop = FALSE], st, row.names = NULL)
  }, stats, seq_along(stats)))
  dimensions <- cbind(input$units,
    dimension = chosen,
    E1 = vapply(seq_along(stats), \(u) {
      if (is.na(chosen[u])) NA_real_ else stats[[u]]$E1[chosen[u]]
    }, numeric(1)),
    row.names = NULL
  )
  structure(
    list(
      dimensions = dimensions, statistics = table, delay = as.integer(delay),
      metric = metric, call = match.call()
    ),
    class = "dynrqa_embedding"
  )
}

#' @rdname embedding
#' @export
estimate_embedding <- embedding

# E(m) and E*(m) of Cao (1997) as in nonlinearTseries:::getCaoParameters():
# nearest neighbour (self excluded) among the first n - m * delay points in
# m dimensions; pairs closer than 1e-15 are dropped from E. When two
# neighbours are equally near (common under the maximum norm, as delay
# vectors share coordinates), the earliest point is taken.
.cao_parameters <- function(z, m, delay, metric) {
  zm <- matrix(z, ncol = 1L)
  low <- .embed_rows(zm, m, delay, "x")
  high <- .embed_rows(zm, m + 1L, delay, "x")
  n_iter <- nrow(high)
  base <- low[seq_len(n_iter), , drop = FALSE]
  nn <- vapply(seq_len(n_iter), \(i) {
    d <- .row_dist(base, base[rep.int(i, n_iter), , drop = FALSE], metric)
    d[i] <- Inf
    j <- which.min(d)
    c(j, d[j])
  }, numeric(2))
  j <- nn[1L, ]
  dmin <- nn[2L, ]
  up <- .row_dist(high, high[j, , drop = FALSE], metric)
  ratio <- ifelse(dmin < 1e-15, NA_real_, up / dmin)
  next_gap <- abs(z[seq_len(n_iter) + m * delay] - z[j + m * delay])
  c(mean(ratio, na.rm = TRUE), mean(next_gap))
}

# First d with E1(d) >= threshold whose E1 changes by less than max_change
# at d + 1 (nonlinearTseries::estimateEmbeddingDim()).
.cao_dimension <- function(e1, threshold, max_change) {
  d <- seq_len(length(e1) - 2L)
  change <- abs(e1[d + 1L] - e1[d]) / e1[d]
  ok <- !is.na(e1[d]) & e1[d] >= threshold & !is.na(change) &
    change < max_change
  if (any(ok)) as.integer(d[which(ok)[1L]]) else NA_integer_
}

#' @rdname embedding
#' @export
print.dynrqa_embedding <- function(x, digits = 2L, ...) {
  .print_result(x, digits)
}

#' @rdname embedding
#' @export
summary.dynrqa_embedding <- function(object, digits = 2L, ...) {
  .tidy_table(object$dimensions, digits)
}

#' @rdname embedding
#' @export
plot.dynrqa_embedding <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  idx <- .match_unit(x$dimensions$unit, unit)
  label <- x$dimensions$unit[idx]
  st <- x$statistics[x$statistics$unit == label, , drop = FALSE]
  st <- st[!is.na(st$E1), , drop = FALSE]
  chosen <- x$dimensions$dimension[idx]
  e1 <- st$E1[match(chosen, st$dimension)]
  .plot_trajectories(
    list(E1 = st[c("dimension", "E1")], E2 = st[c("dimension", "E2")]),
    measure = "E1(d), E2(d)", xlab = "dimension d",
    main = sprintf("Cao's method for %s", label),
    subtitle = if (is.na(chosen)) {
      "no dimension chosen   dashed: 1"
    } else {
      sprintf(
        "circled: dimension %d, E1 %s   dashed: 1", chosen,
        .fmt_num(e1, digits)
      )
    },
    points = TRUE, reference = 1,
    mark = if (!is.na(chosen)) list(x = chosen, y = e1)
  )
  invisible(NULL)
}

#' Cao's statistics by dimension
#'
#' @description
#' Cao's (1997) method determines the embedding dimension from four
#' statistics computed at every dimension: \eqn{E}, \eqn{E^*}{E*},
#' \eqn{E1} and \eqn{E2}. Their course over the dimensions indicates how
#' clearly \eqn{E1} saturates and whether \eqn{E2} departs from 1. The
#' statistics are defined on the page of [embedding()].
#'
#' `cao_statistics()` returns them for the sequences of an
#' [embedding()] result, with one row per sequence and dimension.
#'
#' @param x A `dynrqa_embedding` result.
#' @param unit Optional. Unit labels or row numbers. Default `NULL`, every
#'   sequence.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per sequence and
#'   dimension, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow where they apply.}
#'     \item{`dimension`}{integer: the dimension, from 1 to `dim_max`.}
#'     \item{`E`, `E_star`}{numeric: \eqn{E(d)} and \eqn{E^*(d)}{E*(d)}.}
#'     \item{`E1`, `E2`}{numeric: the ratios to the next dimension. They
#'       are `NA` at the largest dimension.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#' }
#'
#' @references
#' Cao, L. (1997). Practical method for determining the minimum embedding
#' dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.
#' \doi{10.1016/S0167-2789(97)00118-8}
#'
#' @seealso [embedding()] for the definitions and the chosen
#'   dimension.
#'
#' @examples
#' dims <- embedding(sunspot.year, delay = 3)
#' cao_statistics(dims)
#' @export
cao_statistics <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_embedding"),
    "`x` must be a result of embedding()."
  )
  st <- x$statistics
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$dimensions$unit, u), integer(1))
    st <- st[st$unit %in% x$dimensions$unit[idx], , drop = FALSE]
  }
  .tidy_table(st, digits)
}

#' Choose the recurrence threshold for a target recurrence rate
#'
#' @description
#' The radius of a continuous recurrence plot is the distance within which
#' two points are treated as recurrent, and the recurrence measures depend
#' on it. Fixing the recurrence rate, and deriving the radius from it,
#' keeps the measures comparable across sequences and across embedding
#' dimensions (Marwan 2011; Kraemer et al. 2018).
#'
#' `radius()` finds, for every continuous sequence, the smallest
#' radius at which the recurrence rate reaches `target` percent. The
#' result provides the radius for each sequence, together with the
#' recurrence rate that it achieves.
#'
#' The verbs that take `radius` also take `target_rr`, which applies the
#' same rule to each unit within the call.
#'
#' `choose_radius()` is the same function under its full name.
#'
#' @details
#' The radius is an order statistic of the pairwise distances. The
#' distances are those of the points of the plot that enter the analysis,
#' which include the line of identity unless a Theiler window excludes it.
#' The radius is the smallest distance at which the share of all points of
#' the plot reaches the target, which corresponds to a quantile of type 1
#' in [stats::quantile()]. Tied distances can raise the achieved
#' recurrence rate above the target, and the `RR` column reports the rate
#' achieved.
#'
#' @inheritParams rqa
#' @param group Optional. Names of the columns to analyse by. Each sequence
#'   is divided into one sequence per group value. Each resulting sequence
#'   is normalized separately and receives its own radius.
#' @param target Target recurrence rate in percent; above 0 and at most
#'   100. Default 5.
#' @param x,object A `dynrqa_radius` result.
#' @param unit For `plot()`: the sequence to draw, given as a label from
#'   the `unit` column or as its row number. Default: the first.
#' @param digits Number of decimals shown. Default 2.
#' @param log For `plot()`: draw the logarithm to base 10 of the radius and
#'   of the recurrence rate (default `FALSE`). See the section on the
#'   scaling region. Distances of 0 have no logarithm and are left out.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_radius`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   sequence, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow where they apply.}
#'     \item{`target`}{numeric: the recurrence rate asked for, in percent.}
#'     \item{`radius`}{numeric: the smallest radius that reaches it, in the
#'       units of the distances after normalizing and rescaling.}
#'     \item{`RR`}{numeric: the recurrence rate achieved at that radius, in
#'       percent.}
#'   }
#'
#'   `print()` returns `x` invisibly. `plot()` draws the recurrence rate of
#'   one sequence as a function of the radius and marks the chosen radius.
#'   It returns `NULL` invisibly.
#'
#' @section Scaling region:
#' Webber and Zbilut (2005) advise a radius within the range in which the
#' logarithm of the recurrence rate grows linearly with the logarithm of the
#' radius, at a low recurrence rate, and possibly at the first minimum of
#' the determinism over the radius. `plot(x, log = TRUE)` draws the first
#' curve on these axes, and `plot(varied(fit, radius = ...), log = TRUE)`
#' the second. The range is read from the plot: the functions do not select
#' it, because the literature gives no rule for where the linear part
#' begins and ends.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{The data are not continuous. Categorical
#'     recurrence is exact matching and has no radius.}
#'   \item{`dynrqa_target_unreachable`}{A Theiler window or missing values
#'     leave too few points of the plot to reach the target.}
#' }
#' The other conditions are those of [rqa()].
#'
#' @references
#' Kraemer, K. H., Donner, R. V., Heitzig, J., & Marwan, N. (2018).
#' Recurrence threshold selection for obtaining robust recurrence
#' characteristics in different embedding dimensions. *Chaos, 28*(8),
#' 085720. \doi{10.1063/1.5024914}
#'
#' Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
#' based data analysis. *International Journal of Bifurcation and Chaos,
#' 21*(4), 1003-1017. \doi{10.1142/S0218127411029008}
#'
#' Webber, C. L., & Zbilut, J. P. (2005). Recurrence quantification analysis
#' of nonlinear dynamical systems. In M. A. Riley & G. C. Van Orden (Eds.),
#' *Tutorials in contemporary nonlinear methods for the behavioral sciences*
#' (pp. 26-94). National Science Foundation.
#'
#' @seealso [radius_curve()] for the recurrence rate at every radius.
#'   [rqa()], whose `target_rr` applies the same rule.
#'   [delay()] and [embedding()] for the embedding.
#'
#' @examples
#' r <- radius(sunspot.year,
#'   target = 5, embed = 2, delay = 3,
#'   normalize = "zscore"
#' )
#' r
#' plot(r)
#'
#' # On logarithmic axes, to look for the linear scaling region
#' plot(r, log = TRUE)
#'
#' # The same rule inside one call.
#' rqa(sunspot.year, target_rr = 5, embed = 2, delay = 3, normalize = "zscore")
#' @export
radius <- function(data, actor = NULL, action = NULL, value = NULL,
                          time = NULL,
                          session = NULL, order = NULL, group = NULL,
                          time_threshold = 900, target = 5, embed = 1L,
                          delay = 1L, normalize = c("none", "unit", "zscore"),
                          rescale = c("none", "mean", "max"),
                          metric = c("euclidean", "maximum", "manhattan"),
                          theiler = 0L) {
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  .check_target(target)
  input <- .resolve_sequences(data,
    actor = actor, action = action, time = time, session = session,
    order = order, group = group, time_threshold = time_threshold,
    split_group = TRUE
  )
  .check(.resolve_type(input$seqs, "auto") == "continuous",
    "radius() needs continuous data: categorical recurrence is exact.",
    class = "dynrqa_bad_input"
  )
  settings <- .rqa_settings(
    "continuous", 1, embed, delay, normalize,
    rescale, metric, 2L, 2L, theiler
  )
  raw <- Map(
    \(s, lab) list(x = s, y = NULL, labels = lab),
    input$seqs, input$units$unit
  )
  pairs <- .prepare_pairs(raw, settings)
  rows <- lapply(pairs, \(pp) {
    s <- settings
    s$scale <- .distance_scale(pp$px, pp$py, s$rescale, s$metric)
    d <- .all_distances(pp$px, pp$py, s)
    # a double: the number of cells can exceed the integer range
    cells <- as.numeric(pp$px$n) * pp$py$n
    r <- .radius_for_rr(d, cells, target)
    list(
      radius = r,
      RR = 100 * sum(.within_radius(d, r), na.rm = TRUE) / cells,
      distances = d, cells = cells
    )
  })
  table <- cbind(input$units,
    target = target,
    radius = vapply(rows, `[[`, numeric(1), "radius"),
    RR = vapply(rows, `[[`, numeric(1), "RR"),
    row.names = NULL
  )
  structure(
    list(
      radii = table, curves = lapply(rows, \(r) r[c("distances", "cells")]),
      settings = settings, call = match.call()
    ),
    class = "dynrqa_radius"
  )
}

#' @rdname radius
#' @export
choose_radius <- radius

.check_target <- function(target) {
  .check(
    is.numeric(target) && length(target) == 1L && is.finite(target) &&
      target > 0 && target <= 100,
    "`target` / `target_rr` must be a single percentage in (0, 100]."
  )
}

# Distances (divided by the rescale factor) of every cell the RQA counts:
# all diagonals with |k| >= theiler.
.all_distances <- function(px, py, s) {
  ks <- seq.int(-(px$n - 1L), py$n - 1L)
  ks <- ks[abs(ks) >= s$theiler]
  unlist(lapply(ks, \(k) {
    j <- .diag_index(k, px$n, py$n)
    .row_dist(px$v[j, , drop = FALSE], py$v[j + k, , drop = FALSE], s$metric) /
      s$scale
  }), use.names = FALSE)
}

# Smallest distance whose share of all cells reaches target percent: the
# k-th order statistic, k = ceiling(target / 100 * cells). Only finite
# distances are eligible: an infinite one (values too far apart to
# subtract) never recurs, so it cannot be a radius.
.radius_for_rr <- function(d, cells, target) {
  cells <- as.numeric(cells)
  d <- d[is.finite(d)]
  # at least one cell: a target below one cell's share asks for the closest
  # pair
  k <- max(1, ceiling(round(target / 100 * cells, 9)))
  .check(k <= length(d),
    sprintf(
      paste0(
        "A recurrence rate of %s%% is out of reach: only %s of %s ",
        "cells can recur (Theiler window, missing values or infinite ",
        "distances)."
      ),
      format(target), format(length(d), scientific = FALSE),
      format(cells, scientific = FALSE)
    ),
    class = "dynrqa_target_unreachable"
  )
  sort(d, partial = k)[k]
}

#' @rdname radius
#' @export
print.dynrqa_radius <- function(x, digits = 2L, ...) {
  .print_result(x, digits)
}

#' @rdname radius
#' @export
summary.dynrqa_radius <- function(object, digits = 2L, ...) {
  .tidy_table(object$radii, digits)
}

#' @rdname radius
#' @export
plot.dynrqa_radius <- function(x, unit = NULL, digits = 2L, log = FALSE,
                               ...) {
  digits <- .check_digits(digits)
  .check(
    is.logical(log) && length(log) == 1L && !is.na(log),
    "`log` must be TRUE or FALSE."
  )
  idx <- .match_unit(x$radii$unit, unit)
  cv <- x$curves[[idx]]
  d <- sort(cv$distances)
  rr <- 100 * seq_along(d) / cv$cells
  r <- x$radii$radius[idx]
  at <- x$radii$RR[idx]
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  if (log) {
    # a distance of 0 has no logarithm: those points are left out
    keep <- d > 0
    .check(any(keep) && r > 0 && at > 0,
      "Every distance is 0: there is nothing to draw on a logarithmic scale.",
      class = "dynrqa_nothing_to_plot"
    )
    graphics::plot(log10(d[keep]), log10(rr[keep]),
      type = "s", col = "#0072B2", lwd = 1.8,
      xlab = "log10 radius", ylab = "log10 recurrence rate (%)", las = 1,
      main = ""
    )
  } else {
    graphics::plot(d, rr,
      type = "s", col = "#0072B2", lwd = 1.8,
      xlab = "radius", ylab = "recurrence rate (%)", las = 1, main = ""
    )
  }
  .plot_title(
    sprintf("Recurrence rate by radius: %s", x$radii$unit[idx]),
    sprintf(
      "circled: radius %s gives RR %s%% (target %s%%)",
      .fmt_num(r, digits), .fmt_num(at, digits),
      .fmt_num(x$radii$target[idx], digits)
    )
  )
  usr <- graphics::par("usr")
  px <- if (log) log10(r) else r
  py <- if (log) log10(at) else at
  graphics::segments(px, usr[3L], px, py, lty = 2, col = "grey40")
  graphics::segments(usr[1L], py, px, py, lty = 2, col = "grey40")
  graphics::points(px, py, pch = 1, cex = 2.4, lwd = 2, col = "#D55E00")
  invisible(NULL)
}

#' Recurrence rate at every radius
#'
#' @description
#' The recurrence rate of a continuous recurrence plot grows with the
#' radius, in steps at the pairwise distances of the points (Marwan 2011;
#' Kraemer et al. 2018). [radius()] picks the smallest radius at
#' which the rate reaches a target. `radius_curve()` returns the whole
#' curve: the recurrence rate at each step, for every sequence, so
#' that the chosen radius can be seen in the context of its neighbours.
#'
#' The recurrent cells are counted as in the fit: a cell inside a Theiler
#' window or with a missing value never recurs, and a distance is within a
#' radius up to the relative rounding margin of [rqa()]. The denominator is
#' every cell of the plot, as for `RR`. The recurrence rate at the radius of [radius()]
#' is therefore the `RR` of [rqa()] with that radius.
#'
#' @param x A result of [radius()].
#' @param unit Optional. Unit labels from the `unit` column of `summary()`,
#'   or row numbers. Default `NULL`, every unit.
#' @param digits The number of decimals shown when the table is printed.
#'   The values are stored unrounded. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and
#'   distinct recurrence plot, in the order of the units and of increasing
#'   radius. Each row is at the smallest distance that gives the plot:
#'   distances within the rounding margin of each other give the same plot
#'   and share one row. The columns are
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence.}
#'     \item{`radius`}{numeric: the radius, a distance between two points
#'       after normalizing and rescaling.}
#'     \item{`recurrent`}{integer: the number of cells within the radius.}
#'     \item{`cells`}{numeric: the number of cells of the plot, Theiler
#'       window included, the denominator of the recurrence rate. A double,
#'       since it can exceed the integer range.}
#'     \item{`rr`}{numeric: the recurrence rate, `100 * recurrent / cells`,
#'       in percent.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_not_radius`}{`x` is not a result of [radius()].}
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#' }
#'
#' @references
#' Kraemer, K. H., Donner, R. V., Heitzig, J., & Marwan, N. (2018).
#' Recurrence threshold selection for obtaining robust recurrence
#' characteristics in different embedding dimensions. *Chaos, 28*(8),
#' 085720. \doi{10.1063/1.5024914}
#'
#' Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
#' based data analysis. *International Journal of Bifurcation and Chaos,
#' 21*(4), 1003-1017. \doi{10.1142/S0218127411029008}
#'
#' @seealso [radius()] for the chosen radius.
#'
#' @examples
#' r <- radius(c(0, 1, 3), target = 50)
#' radius_curve(r)
#'
#' r <- radius(sunspot.year,
#'   target = 5, embed = 2, delay = 3,
#'   normalize = "zscore"
#' )
#' radius_curve(r, digits = 3)
#' @export
radius_curve <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_radius"),
    "`x` must be a result of radius().",
    class = "dynrqa_not_radius"
  )
  digits <- .check_digits(digits)
  units <- x$radii$unit
  idx <- if (is.null(unit)) {
    seq_along(units)
  } else {
    vapply(unit, \(u) .match_unit(units, u), integer(1))
  }
  rows <- lapply(idx, \(i) {
    cv <- x$curves[[i]]
    d <- sort(cv$distances[is.finite(cv$distances)])
    radius <- unique(d)
    # the cut-off of .within_radius(): the radius plus its relative margin
    cut <- pmin(radius * (1 + .tie_margin), .Machine$double.xmax)
    recurrent <- findInterval(cut, d)
    # distances within the margin of each other give the same plot: one
    # row per distinct plot, at the smallest radius that gives it
    keep <- !duplicated(recurrent)
    radius <- radius[keep]
    recurrent <- recurrent[keep]
    data.frame(
      unit = units[i], radius = radius, recurrent = recurrent,
      cells = cv$cells, rr = 100 * recurrent / cv$cells,
      stringsAsFactors = FALSE
    )
  })
  empty <- data.frame(
    unit = character(0), radius = numeric(0), recurrent = integer(0),
    cells = numeric(0), rr = numeric(0), stringsAsFactors = FALSE
  )
  tab <- if (length(rows) > 0L) do.call(rbind, rows) else empty
  rownames(tab) <- NULL
  attr(tab, "digits") <- digits
  class(tab) <- c("dynrqa_table", "data.frame")
  tab
}

#' Choose one delay and one embedding dimension for several series
#'
#' @description
#' `shared_embedding()` reduces the delays and embedding dimensions that
#' were estimated for several series to one delay and one dimension. One row
#' of the result is the pair of parameters for the whole set of series.
#'
#' A cross-recurrence or multidimensional analysis places its series in one
#' phase space, so it takes a single delay and a single dimension, while
#' [delay()] and [embedding()] estimate them for each series separately. The
#' same holds for a study that analyses many series one by one and compares
#' their measures, which depend on the embedding. The literature offers
#' rules to combine the estimates and no agreement on one of them; the
#' result therefore does not show that the chosen parameters are right for
#' every series. Running the analysis under more than one rule shows how
#' far the measures depend on the choice ([varied()]).
#'
#' @param delays A result of [delay()] for the series (default `NULL`: no
#'   delay is chosen).
#' @param dimensions A result of [embedding()] for the same series (default
#'   `NULL`: no dimension is chosen).
#' @param delay_rule How the delays are combined:
#'   \itemize{
#'     \item `"mean"` (default): their mean, rounded to the nearest integer.
#'       McCamley et al. (2017) and the first rule of Wallot and Leonardi
#'       (2018) use it; Wallot and Mønster (2018) use it for the variables
#'       of a multidimensional series.
#'     \item `"max"`: the largest delay, the second rule of Wallot and
#'       Leonardi (2018).
#'     \item `"median"`: their median, rounded to the nearest integer.
#'       Likens et al. (2026) use it for a study of many series that are
#'       analysed one by one. It is less affected by a few series with
#'       extreme estimates than the mean.
#'   }
#' @param dimension_rule How the dimensions are combined:
#'   \itemize{
#'     \item `"max"` (default): the largest dimension, so that no series is
#'       embedded in fewer dimensions than its estimate (Marwan et al.
#'       2007; McCamley et al. 2017).
#'     \item `"mean"`: their mean, rounded to the nearest integer (Wallot &
#'       Leonardi 2018).
#'     \item `"median"`: their median, rounded to the nearest integer
#'       (Likens et al. 2026).
#'   }
#'
#' @return A data frame with one row and the columns:
#'   \describe{
#'     \item{`series`}{integer: the number of series.}
#'     \item{`delay`}{integer: the shared delay. Absent without `delays`.}
#'     \item{`dimension`}{integer: the shared embedding dimension. Absent
#'       without `dimensions`.}
#'     \item{`delay_rule`, `dimension_rule`}{character: the rules used.}
#'   }
#'   A series without an estimate is left out of the rule, with a warning. A
#'   mean or median that ends in .5 is rounded up.
#'
#' @section Errors:
#' \describe{
#'   \item{`dynrqa_bad_input`}{Neither `delays` nor `dimensions` is given,
#'     one of them is not a result of [delay()] or [embedding()], or the two
#'     results describe different series.}
#' }
#'
#' @references
#' Likens, A. D., Brink, K. J., Grunkemeyer, A. A., & Kim, S. K. (2026). An
#' introduction to recurrence quantification analysis for movement
#' scientists. In N. Stergiou & A. D. Likens (Eds.), *Nonlinear analysis for
#' human movement variability* (2nd ed.). CRC Press.
#' \doi{10.1201/9781003396482-5}
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' McCamley, J., Denton, W., Lyden, E., & Yentes, J. M. (2017). Measuring
#' coupling of rhythmical time series using cross sample entropy and cross
#' recurrence quantification analysis. *Computational and Mathematical
#' Methods in Medicine, 2017*, 7960467. \doi{10.1155/2017/7960467}
#'
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA): A tutorial in R. *Frontiers in Psychology, 9*, 2232.
#' \doi{10.3389/fpsyg.2018.02232}
#'
#' Wallot, S., & Mønster, D. (2018). Calculation of average mutual
#' information (AMI) and false-nearest neighbors (FNN) for the estimation of
#' embedding parameters of multidimensional time series in Matlab.
#' *Frontiers in Psychology, 9*, 1679. \doi{10.3389/fpsyg.2018.01679}
#'
#' @seealso [delay()] and [embedding()] for the estimates of each series;
#'   [cross()], [md()] and [joint()] for the analyses that take them.
#'
#' @encoding UTF-8
#'
#' @examples
#' # Monthly deaths from lung disease of men and of women
#' deaths <- list(men = mdeaths, women = fdeaths)
#' lag <- delay(deaths, lag_max = 12)
#' lag
#' dimension <- embedding(deaths, delay = 3, dim_max = 10)
#' dimension
#'
#' # One delay and one dimension for the pair
#' shared_embedding(lag, dimension)
#' shared_embedding(lag, dimension, delay_rule = "max", dimension_rule = "mean")
#' @export
shared_embedding <- function(delays = NULL, dimensions = NULL,
                             delay_rule = c("mean", "max", "median"),
                             dimension_rule = c("max", "mean", "median")) {
  delay_rule <- match.arg(delay_rule)
  dimension_rule <- match.arg(dimension_rule)
  .check(
    !is.null(delays) || !is.null(dimensions),
    "Give `delays`, `dimensions` or both."
  )
  .check(
    is.null(delays) || inherits(delays, "dynrqa_delay"),
    "`delays` must be a result of delay()."
  )
  .check(
    is.null(dimensions) || inherits(dimensions, "dynrqa_embedding"),
    "`dimensions` must be a result of embedding()."
  )
  units <- (delays$delays %||% dimensions$dimensions)$unit
  .check(
    is.null(delays) || is.null(dimensions) ||
      setequal(delays$delays$unit, dimensions$dimensions$unit),
    "`delays` and `dimensions` describe different series."
  )
  out <- data.frame(series = length(units))
  if (!is.null(delays)) {
    out$delay <- .shared_value(delays$delays$delay, delay_rule, "delay")
  }
  if (!is.null(dimensions)) {
    out$dimension <- .shared_value(
      dimensions$dimensions$dimension, dimension_rule, "dimension"
    )
  }
  if (!is.null(delays)) out$delay_rule <- delay_rule
  if (!is.null(dimensions)) out$dimension_rule <- dimension_rule
  .tidy_table(out)
}

# One value for several estimates. A missing estimate is left out, with a
# warning; a mean or median that ends in .5 is rounded up (round() would
# round to even).
.shared_value <- function(v, rule, what) {
  missing_n <- sum(is.na(v))
  if (missing_n > 0L) {
    .warn(
      sprintf(
        "%d series have no %s and are left out of the shared %s.",
        missing_n, what, what
      ),
      "dynrqa_no_estimate"
    )
  }
  v <- v[!is.na(v)]
  if (length(v) == 0L) {
    return(NA_integer_)
  }
  centre <- switch(rule,
    max = max(v),
    mean = mean(v),
    median = stats::median(v)
  )
  as.integer(floor(centre + 0.5))
}
