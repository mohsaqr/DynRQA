#' Choose the Embedding Delay by Mutual Information or Autocorrelation
#'
#' `estimate_delay()` computes, for every sequence, the average mutual
#' information (AMI) between the sequence and itself shifted by
#' `0..lag_max` steps, and picks the delay at the first local minimum
#' (Fraser & Swinney 1986). The delay is then used as `delay` in [rqa()].
#'
#' With `method = "acf"` the delay is instead the first lag at which the
#' autocorrelation function has fallen to `crossing` or below: its first
#' zero by default, or its decay to 1/e with `crossing = exp(-1)` (Kantz &
#' Schreiber 2004). The autocorrelation is [stats::acf()]; the rule is that
#' of `nonlinearTseries::timeLag(technique = "acf")` and, for the zero, of
#' `DelayEmbeddings.jl` (`"ac_zero"`). It measures linear dependence only
#' and needs continuous data.
#'
#' Continuous values are cut into `bins` equal-width bins over their range;
#' categorical states are their own bins. With p the joint distribution of
#' (x(t), x(t + lag)) and p_i its marginal for x(t), AMI = sum p log p -
#' 2 sum p_i log p_i (natural log), the stationary form also used by
#' `tseriesChaos::mutual()` and `nonlinearTseries::mutualInformation()`.
#' The first minimum follows `nonlinearTseries::timeLag()`: the first lag at
#' which the AMI stops decreasing.
#'
#' @inheritParams rqa
#' @param group Column name(s) to analyse by: each actor and session is
#'   split into one sequence per group value, and the value is carried into
#'   the results. See [rqa()].
#' @param method `"ami"` (default; first minimum of the average mutual
#'   information) or `"acf"` (first lag at which the autocorrelation is at
#'   or below `crossing`).
#' @param crossing For `method = "acf"`: the level the autocorrelation must
#'   fall to (default 0; `exp(-1)` for the 1/e rule).
#' @param lag_max Largest lag (default 20).
#' @param bins Number of equal-width bins for continuous data (default 16).
#' @param x,object A `dynrqa_delay` result.
#' @param unit For `plot()`: the sequence to draw (label or row number).
#'   Default: the first.
#' @param digits Decimals shown (default 2).
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_delay`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per sequence: the unit columns, `delay` (first minimum; `NA` with a
#'     `dynrqa_no_minimum` warning when the AMI keeps falling up to
#'     `lag_max`, or the autocorrelation stays above `crossing`) and `ami`
#'     (the AMI there) or `acf` (the autocorrelation there).
#'   - [mutual_information()] returns the AMI at every lag;
#'     [autocorrelation()] the autocorrelation.
#'   - `print()` returns `x` invisibly; `plot()` draws the AMI (or the
#'     autocorrelation) of one sequence against the lag, with the chosen
#'     delay marked when there is one, and returns `NULL` invisibly.
#'
#' @references
#' Fraser, A. M., & Swinney, H. L. (1986). Independent coordinates for
#' strange attractors from mutual information. *Physical Review A, 33*(2),
#' 1134-1140.
#'
#' Kantz, H., & Schreiber, T. (2004). *Nonlinear time series analysis* (2nd
#' ed.). Cambridge University Press.
#'
#' @seealso [mutual_information()], [autocorrelation()],
#'   [estimate_embedding()], [false_neighbors()], [rqa()]
#'
#' @examples
#' lag <- estimate_delay(sunspot.year, lag_max = 15)
#' lag
#' plot(lag)
#' @export
estimate_delay <- function(data, actor = NULL, action = NULL, value = NULL,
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
    "estimate_delay() works on one variable at a time.",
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

# Stationary AMI between codes and codes shifted by `lag`; pairs with a
# missing value are not observations.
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
  if (length(a) == 0L) {
    return(NA_real_)
  }
  k <- max(codes, na.rm = TRUE)
  joint <- tabulate((a - 1L) * k + b, k * k) / length(a)
  marginal <- tabulate(a, k) / length(a)
  joint <- joint[joint > 0]
  marginal <- marginal[marginal > 0]
  sum(joint * log(joint)) - 2 * sum(marginal * log(marginal))
}

# First local minimum of a curve indexed from lag 0, as
# nonlinearTseries:::get.first.minimum(): the first point where the sign
# of the slope rises by at least one. Returns the lag, or NA.
.first_minimum <- function(curve) {
  slope_sign <- sign(diff(curve))
  turns <- which(diff(slope_sign) >= 1)
  if (length(turns) == 0L) NA_integer_ else as.integer(turns[1L])
}

#' @rdname estimate_delay
#' @export
print.dynrqa_delay <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  if (identical(x$method, "acf")) {
    cat(sprintf(
      "Delay by first autocorrelation at or below %s, lags 0 to %d\n",
      format(x$crossing), x$lag_max
    ))
  } else {
    cat(sprintf(
      "Delay by first AMI minimum (%s%s), lags 0 to %d\n", x$type,
      if (x$type == "continuous") sprintf(", %d bins", x$bins) else "",
      x$lag_max
    ))
  }
  .print_preview(.tidy_table(x$delays, digits), digits, "summary()")
  invisible(x)
}

#' @rdname estimate_delay
#' @export
summary.dynrqa_delay <- function(object, digits = 2L, ...) {
  .tidy_table(object$delays, digits)
}

#' @rdname estimate_delay
#' @export
plot.dynrqa_delay <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  idx <- .match_unit(x$delays$unit, unit)
  label <- x$delays$unit[idx]
  # results saved before 0.1.5 keep their curve in `ami`
  stored <- x$curve %||% x$ami
  curve <- stored[stored$unit == label, , drop = FALSE]
  by_acf <- identical(x$method, "acf")
  .plot_curve_with_mark(curve$lag, curve[[if (by_acf) "acf" else "ami"]],
    x$delays$delay[idx],
    xlab = "lag",
    ylab = if (by_acf) "autocorrelation" else {
      "average mutual information (nats)"
    },
    main = sprintf("%s of %s", if (by_acf) "Autocorrelation" else "AMI", label),
    mark_label = "delay", digits = digits
  )
  invisible(NULL)
}

#' Average Mutual Information by Lag
#'
#' Returns the AMI curves behind an [estimate_delay()] result: one row per
#' sequence and lag.
#'
#' @param x A `dynrqa_delay` result.
#' @param unit `NULL` (all sequences), or unit labels or row numbers.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table`: the unit columns, `lag`
#'   and `ami` (nats).
#'
#' @examples
#' mutual_information(estimate_delay(sunspot.year, lag_max = 10))
#' @export
mutual_information <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_delay") && !identical(x$method, "acf"),
    "`x` must be a result of estimate_delay() with method = \"ami\"."
  )
  # results saved before 0.1.5 keep their curve in `ami`
  ami <- x$curve %||% x$ami
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$delays$unit, u), integer(1))
    ami <- ami[ami$unit %in% x$delays$unit[idx], , drop = FALSE]
  }
  .tidy_table(ami, digits)
}

#' Autocorrelation by Lag
#'
#' Returns the autocorrelation curves behind an
#' `estimate_delay(method = "acf")` result: one row per sequence and lag.
#'
#' @param x A `dynrqa_delay` result computed with `method = "acf"`.
#' @param unit `NULL` (all sequences), or unit labels or row numbers.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table`: the unit columns, `lag`
#'   and `acf`.
#'
#' @examples
#' autocorrelation(estimate_delay(sunspot.year, method = "acf", lag_max = 10))
#' @export
autocorrelation <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_delay") && identical(x$method, "acf"),
    "`x` must be a result of estimate_delay() with method = \"acf\"."
  )
  acf <- x$curve
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$delays$unit, u), integer(1))
    acf <- acf[acf$unit %in% x$delays$unit[idx], , drop = FALSE]
  }
  .tidy_table(acf, digits)
}

#' Choose the Embedding Dimension by Cao's Method
#'
#' `estimate_embedding()` applies Cao's (1997) method to every continuous
#' sequence. For each dimension d, E(d) is the mean ratio of the distance
#' between a point and its nearest neighbour in d + 1 dimensions to their
#' distance in d dimensions; E1(d) = E(d + 1) / E(d). E1 stops changing once
#' d is large enough to unfold the dynamics. E*(d) is the mean distance of
#' the next values of nearest neighbours; E2(d) = E*(d + 1) / E*(d) stays
#' near 1 at every d for random data.
#'
#' The chosen dimension is the first d with E1(d) >= `threshold` whose E1
#' changes by less than `max_change` (relative) at d + 1, the rule of
#' `nonlinearTseries::estimateEmbeddingDim()`. Each sequence is z-scored
#' first, as there. Distances use the maximum norm, as in Cao (1997), for
#' both the neighbour search and the separation in d + 1 dimensions
#' (`metric = "euclidean"` uses Euclidean distance for both).
#' nonlinearTseries (0.3.1) searches neighbours by Euclidean distance but
#' measures the separation with the maximum norm, so its E agrees with
#' this function only at d = 1. E and E* equal NeuroKit2's
#' `complexity_dimension(method = "afn")` statistics with no Theiler
#' window. When two neighbours are equally near (frequent under the maximum
#' norm, because delay vectors share coordinates), the earlier point is
#' used; other implementations may pick the other one.
#'
#' @inheritParams estimate_delay
#' @param delay Embedding delay (e.g. from [estimate_delay()]; default 1).
#' @param dim_max Largest dimension evaluated (default 10).
#' @param threshold E1 level that counts as saturated (default 0.95).
#' @param max_change Largest relative change of E1 that counts as stable
#'   (default 0.1).
#' @param metric `"maximum"` (default, Cao 1997) or `"euclidean"`.
#' @param x,object A `dynrqa_embedding` result.
#'
#' @return An object of class `dynrqa_embedding`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per sequence: the unit columns, `dimension` (`NA` with a
#'     `dynrqa_no_dimension` warning when E1 does not saturate below
#'     `dim_max`) and `E1` there.
#'   - [cao_statistics()] returns E, E*, E1 and E2 at every dimension.
#'   - `print()` returns `x` invisibly; `plot()` draws E1 and E2 of one
#'     sequence against d, with the chosen dimension marked, and returns
#'     `NULL` invisibly.
#'
#' @references
#' Cao, L. (1997). Practical method for determining the minimum embedding
#' dimension of a scalar time series. *Physica D, 110*(1-2), 43-50.
#'
#' Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
#' embedding dimension for phase-space reconstruction using a geometrical
#' construction. *Physical Review A, 45*(6), 3403-3411.
#'
#' @seealso [cao_statistics()], [false_neighbors()], [estimate_delay()],
#'   [rqa()]
#'
#' @examples
#' dims <- estimate_embedding(sunspot.year, delay = 3, dim_max = 8)
#' dims
#' plot(dims)
#' @export
estimate_embedding <- function(data, actor = NULL, action = NULL, value = NULL,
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
    "estimate_embedding() needs continuous data: it measures distances.",
    class = "dynrqa_bad_input"
  )
  .check(all(vapply(input$seqs, \(s) NCOL(s) == 1L, logical(1))),
    "estimate_embedding() works on one variable at a time.",
    class = "dynrqa_not_univariate"
  )
  dims <- seq_len(as.integer(dim_max))
  stats <- lapply(input$seqs, \(s) {
    v <- as.numeric(s)
    .check(!anyNA(v), "estimate_embedding() needs sequences without NA.",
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

#' @rdname estimate_embedding
#' @export
print.dynrqa_embedding <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    "Embedding dimension by Cao's method (delay %d, %s distance)\n",
    x$delay, x$metric
  ))
  .print_preview(.tidy_table(x$dimensions, digits), digits, "summary()")
  invisible(x)
}

#' @rdname estimate_embedding
#' @export
summary.dynrqa_embedding <- function(object, digits = 2L, ...) {
  .tidy_table(object$dimensions, digits)
}

#' @rdname estimate_embedding
#' @export
plot.dynrqa_embedding <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  idx <- .match_unit(x$dimensions$unit, unit)
  label <- x$dimensions$unit[idx]
  st <- x$statistics[x$statistics$unit == label, , drop = FALSE]
  st <- st[!is.na(st$E1), , drop = FALSE]
  .plot_trajectories(
    list(E1 = st[c("dimension", "E1")], E2 = st[c("dimension", "E2")]),
    measure = "E1(d), E2(d)", xlab = "dimension d",
    main = sprintf(
      "Cao's method for %s (chosen d = %s)", label,
      x$dimensions$dimension[idx]
    ),
    points = TRUE
  )
  invisible(NULL)
}

#' Cao's Statistics by Dimension
#'
#' Returns E, E*, E1 and E2 at every dimension behind an
#' [estimate_embedding()] result.
#'
#' @param x A `dynrqa_embedding` result.
#' @param unit `NULL` (all sequences), or unit labels or row numbers.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table`: the unit columns,
#'   `dimension`, `E`, `E_star`, `E1` and `E2` (`E1` and `E2` are `NA` at
#'   the largest dimension).
#'
#' @examples
#' cao_statistics(estimate_embedding(sunspot.year, delay = 3, dim_max = 6))
#' @export
cao_statistics <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_embedding"),
    "`x` must be a result of estimate_embedding()."
  )
  st <- x$statistics
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$dimensions$unit, u), integer(1))
    st <- st[st$unit %in% x$dimensions$unit[idx], , drop = FALSE]
  }
  .tidy_table(st, digits)
}

#' Choose the Recurrence Threshold for a Target Recurrence Rate
#'
#' `choose_radius()` finds, for every continuous sequence, the smallest
#' radius at which the recurrence rate reaches `target` percent: the
#' order statistic of all pairwise distances (the same cells the RQA
#' counts, including the line of identity unless a Theiler window removes
#' it). Fixing the recurrence rate rather than the radius keeps RQA
#' measures comparable across sequences and embedding dimensions (Marwan
#' 2011; Kraemer et al. 2018). The verbs that take `radius` also take
#' `target_rr =`, which applies this rule to each unit inside the call.
#'
#' The radius is the empirical quantile of the distances at
#' `target / 100` (`stats::quantile(type = 1)`, the smallest distance whose
#' share of cells reaches the target). Ties can push the achieved RR
#' above the target; `RR` reports it.
#'
#' @inheritParams rqa
#' @param group Column name(s) to analyse by: each actor and session is
#'   split into one sequence per group value. Each piece is normalised on
#'   its own and gets the radius that reaches `target`.
#' @param target Target recurrence rate in percent (default 5).
#' @param x,object A `dynrqa_radius` result.
#' @param unit For `plot()`: the sequence to draw (label or row number).
#'   Default: the first.
#' @param digits Decimals shown (default 2).
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_radius`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per sequence: the unit columns, `target`, `radius` and `RR` (the
#'     recurrence rate achieved at that radius).
#'   - `print()` returns `x` invisibly; `plot()` draws the recurrence rate
#'     of one sequence as a function of the radius with the chosen radius
#'     marked, and returns `NULL` invisibly.
#'
#' @references
#' Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
#' based data analysis. *International Journal of Bifurcation and Chaos,
#' 21*(4), 1003-1017.
#'
#' Kraemer, K. H., Donner, R. V., Heitzig, J., & Marwan, N. (2018).
#' Recurrence threshold selection for obtaining robust recurrence
#' characteristics in different embedding dimensions. *Chaos, 28*(8),
#' 085720.
#'
#' @seealso [rqa()], [estimate_delay()], [estimate_embedding()]
#'
#' @examples
#' r <- choose_radius(sunspot.year,
#'   target = 5, embed = 2, delay = 3,
#'   normalize = "zscore"
#' )
#' r
#' plot(r)
#' # or directly: one call, the radius chosen inside
#' rqa(sunspot.year, target_rr = 5, embed = 2, delay = 3, normalize = "zscore")
#' @export
choose_radius <- function(data, actor = NULL, action = NULL, value = NULL,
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
    "choose_radius() needs continuous data: categorical recurrence is exact.",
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
    r <- .radius_for_rr(d, pp$px$n * pp$py$n, target)
    list(
      radius = r,
      RR = 100 * sum(.within_radius(d, r), na.rm = TRUE) /
        (pp$px$n * pp$py$n),
      distances = d, cells = pp$px$n * pp$py$n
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
# k-th order statistic, k = ceiling(target / 100 * cells).
.radius_for_rr <- function(d, cells, target) {
  d <- d[!is.na(d)]
  # at least one cell: a target below one cell's share asks for the closest
  # pair
  k <- max(1, ceiling(round(target / 100 * cells, 9)))
  .check(k <= length(d),
    sprintf(
      paste0(
        "A recurrence rate of %s%% is out of reach: only %d of %d ",
        "cells can recur (Theiler window or missing values)."
      ),
      format(target), length(d), cells
    ),
    class = "dynrqa_target_unreachable"
  )
  sort(d, partial = k)[k]
}

#' @rdname choose_radius
#' @export
print.dynrqa_radius <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    "Radius for a target recurrence rate (%s distance%s)\n",
    x$settings$metric,
    if (x$settings$rescale != "none") {
      paste(", rescale", x$settings$rescale)
    } else {
      ""
    }
  ))
  .print_preview(.tidy_table(x$radii, digits), digits, "summary()")
  invisible(x)
}

#' @rdname choose_radius
#' @export
summary.dynrqa_radius <- function(object, digits = 2L, ...) {
  .tidy_table(object$radii, digits)
}

#' @rdname choose_radius
#' @export
plot.dynrqa_radius <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  idx <- .match_unit(x$radii$unit, unit)
  cv <- x$curves[[idx]]
  d <- sort(cv$distances)
  rr <- 100 * seq_along(d) / cv$cells
  old <- graphics::par(mar = c(4.5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(d, rr,
    type = "s", col = .okabe_ito[5], lwd = 1.5,
    xlab = "radius", ylab = "recurrence rate (%)", las = 1,
    main = sprintf("Recurrence rate by radius: %s", x$radii$unit[idx])
  )
  r <- x$radii$radius[idx]
  graphics::abline(h = x$radii$target[idx], v = r, lty = 2, col = .okabe_ito[8])
  graphics::points(r, x$radii$RR[idx],
    pch = 1, cex = 2, lwd = 2,
    col = .okabe_ito[6]
  )
  graphics::text(r, x$radii$RR[idx],
    pos = 4, col = .okabe_ito[6], cex = 0.85,
    labels = sprintf(
      "radius %s (RR %s%%)", .fmt_num(r, digits),
      .fmt_num(x$radii$RR[idx], digits)
    )
  )
  invisible(NULL)
}
