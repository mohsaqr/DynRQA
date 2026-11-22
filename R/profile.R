# Lag-specific recurrence: diagonal recurrence profiles (Wallot & Leonardi
# 2018) and the team synchrony networks built from them. Recurrence at lag k
# is the percentage of recurrent cells on diagonal k, i.e. how often y
# repeats x exactly k steps later. Chance is the recurrence rate of the
# whole cross-plot, which no reordering of either sequence can change.

# Percentage recurrence on each diagonal in `lags`.
.lag_rec <- function(px, py, lags, settings) {
  vapply(lags, \(k) {
    j <- .diag_index(k, px$n, py$n)
    if (length(j) == 0L) {
      return(NA_real_)
    }
    100 * mean(.rec_idx(px, py, j, j + k, settings))
  }, numeric(1))
}

# Same, for `iter` reorderings of y at once; `idx` is an iter x n_y matrix
# of row indices into y. Returns an iter x length(lags) matrix.
.lag_rec_surrogate <- function(px, py, lags, settings, idx) {
  iter <- nrow(idx)
  out <- vapply(lags, \(k) {
    j <- .diag_index(k, px$n, py$n)
    if (length(j) == 0L) {
      return(rep(NA_real_, iter))
    }
    r <- .rec_idx(
      px, py, rep(j, each = iter),
      as.vector(idx[, j + k, drop = FALSE]), settings
    )
    100 * rowMeans(matrix(r, nrow = iter))
  }, numeric(iter))
  matrix(out, nrow = iter)
}

# Recurrence rate of the whole cross-plot, in percent.
.overall_rec <- function(px, py, settings) {
  if (px$kind == "categorical") {
    states <- max(c(px$id, py$id, 0L), na.rm = TRUE)
    shared <- sum(as.numeric(tabulate(px$id, states)) * tabulate(py$id, states))
    return(100 * shared / (as.numeric(px$n) * py$n))
  }
  ks <- seq.int(-(px$n - 1L), py$n - 1L)
  hits <- vapply(ks, \(k) {
    j <- .diag_index(k, px$n, py$n)
    sum(.rec_idx(px, py, j, j + k, settings))
  }, integer(1))
  100 * sum(as.numeric(hits)) / (as.numeric(px$n) * py$n)
}

# Surrogate orders of a series of length n, as an index matrix with one row
# per surrogate (NULL when none is admissible).
# "shift": circular shifts that move every position by more than max_lag.
#   When there are at most `iter` such shifts, every one is used once and the
#   test is exact; otherwise `iter` distinct shifts are drawn.
# "shuffle": random permutations; when n! <= iter, every non-identity
#   permutation is used once (exact test).
# Drawing with replacement from a small set would make (b + 1) / (m + 1)
# anti-conservative (Phipson & Smyth 2010), so it is never done.
.surrogate_index <- function(n, iter, max_lag, method) {
  if (method == "shuffle") {
    if (n < 2L) {
      return(NULL)
    }
    if (factorial(n) <= iter) {
      perms <- .all_permutations(n)
      return(perms[-1L, , drop = FALSE])
    }
    return(t(vapply(seq_len(iter), \(b) sample.int(n), integer(n))))
  }
  shifts <- seq.int(max_lag + 1L, length.out = max(0L, n - 2L * max_lag - 1L))
  if (length(shifts) == 0L) {
    return(NULL)
  }
  s <- if (length(shifts) <= iter) {
    shifts
  } else {
    shifts[sample.int(length(shifts), iter)]
  }
  (outer(s, seq_len(n) - 1L, "+") %% n) + 1L
}

# Every permutation of 1..n (n! rows), identity first.
.all_permutations <- function(n) {
  Reduce(\(acc, k) {
    do.call(rbind, lapply(seq_len(nrow(acc)), \(r) {
      t(vapply(
        rev(seq_len(k)) - 1L, \(pos) append(acc[r, ], k, after = pos),
        integer(k)
      ))
    }))
  }, seq_len(n)[-1L], matrix(1L, 1L, 1L))
}

# Peak of a lag profile: largest excess; ties go to the smallest |lag|,
# then to the negative lag (deterministic). Lags with no overlap (excess NA)
# are never the peak. When no lag has overlap the peak is undefined:
# lag NA and excess NA, so no lag is reported for a quantity that does not
# exist.
.peak <- function(lags, excess) {
  defined <- !is.na(excess)
  if (!any(defined)) {
    return(c(lag = NA_real_, excess = NA_real_))
  }
  o <- order(-excess, abs(lags), lags, na.last = NA)
  c(lag = lags[o[1L]], excess = excess[o[1L]])
}

# Null statistic of each surrogate: the largest excess over the lags with
# overlap, one value per row of the iter x lags matrix `excess`. A row with
# no defined lag gives NA rather than -Inf.
.null_peaks <- function(excess) {
  apply(excess, 1L, \(row) {
    row <- row[!is.na(row)]
    if (length(row) == 0L) NA_real_ else max(row)
  })
}

# Returns c(p, surrogates): the Monte Carlo / exact p-value (b + 1) / (m + 1)
# and the number m of surrogates actually used. An undefined observed peak
# has no test (p NA, 0 surrogates). Only finite null draws are compared and
# counted; a draw is undefined only when its plot has no overlap at any lag.
.surrogate_p <- function(observed, null) {
  null <- null[is.finite(null)]
  if (!is.finite(observed) || length(null) == 0L) {
    return(c(p = NA_real_, surrogates = 0))
  }
  tol <- sqrt(.Machine$double.eps)
  c(
    p = (sum(null >= observed - tol) + 1) / (length(null) + 1),
    surrogates = length(null)
  )
}

# Text for the number of surrogates actually used, from the per-unit counts
# (units without a test, count 0, are left out): "7 surrogates" or
# "5 to 1000 surrogates". When fewer than `iter` were admissible the
# requested budget is named as well.
.surrogate_count_text <- function(used, iter) {
  used <- used[used > 0L]
  if (length(used) == 0L) {
    return(sprintf("none admissible, iter = %d", iter))
  }
  lo <- min(used)
  hi <- max(used)
  sprintf(
    "%s surrogate%s%s",
    if (lo == hi) sprintf("%d", hi) else sprintf("%d to %d", lo, hi),
    if (hi == 1L) "" else "s",
    if (hi < iter) sprintf(" (all admissible; iter = %d)", iter) else ""
  )
}

.check_iter <- function(iter) {
  .check(.is_count(iter, min = 0), "`iter` must be a single integer >= 0.")
  as.integer(iter)
}

#' Diagonal recurrence profiles: lead and lag within pairs
#'
#' @description
#' The diagonal recurrence profile describes the timing of the coupling
#' between two sequences. Each diagonal of their cross-recurrence plot
#' corresponds to one lag, and the recurrence on a diagonal indicates how
#' often the second sequence repeats the first at that lag. The lag at
#' which the profile peaks indicates which sequence tends to follow the
#' other (Richardson & Dale 2005; Wallot & Leonardi 2018).
#'
#' `diagonal_profile()` computes the profile of every pair of sequences
#' for the lags from `-max_lag` to `max_lag`. The result provides the peak
#' of each profile and the sequence that leads at the peak, together with
#' a surrogate test of the peak when `iter` is above 0.
#'
#' Pairs are formed as in [cross_rqa()]. Use [window_profile()] for the
#' profile within sliding windows.
#'
#' @details
#' Recurrence at lag \eqn{k} is the percentage of recurrent points on
#' diagonal \eqn{k}, which pairs position \eqn{j} of `x` with position
#' \eqn{j + k} of `y`. Chance is the recurrence rate of the whole plot. It
#' represents the recurrence expected if the alignment of the two
#' sequences carried no information, and it is unchanged by any reordering
#' of either sequence. Excess is recurrence minus chance, in percentage
#' points.
#'
#' The peak is the lag with the largest excess. Among equal excesses the
#' lag closest to 0 is taken, and of two such lags the negative one. A
#' peak at a positive lag indicates that `y` follows `x`, so that `x`
#' leads. A peak at a negative lag indicates that `x` follows `y`. A peak
#' describes the timing of shared states. It does not establish that one
#' sequence influences the other.
#'
#' @section Surrogate test:
#' The test examines whether the peak exceeds what the same two sequences
#' produce when their alignment is broken. For each surrogate, `y` is
#' circularly shifted by more than `max_lag` steps, which preserves the
#' structure of each sequence. The test statistic is the largest excess
#' over the lags. When a sequence admits at most `iter` distinct shifts,
#' each shift is used once and the test is exact. Otherwise `iter`
#' distinct shifts are drawn. The p-value is \eqn{(b + 1) / (m + 1)} for
#' \eqn{b} of \eqn{m} surrogates at least as extreme (Phipson & Smyth
#' 2010). A pair too short to be shifted beyond `max_lag` has no
#' surrogate, and its p-value is `NA`.
#'
#' @inheritParams cross_rqa
#' @param target_rr For continuous data, an alternative to `radius`: a
#'   recurrence rate in percent. Each pair receives the smallest radius
#'   that reaches it in its own plot. The radius is not reported.
#' @param max_lag Largest lag in steps; an integer of 0 or more. Default
#'   10.
#' @param iter Maximum number of surrogates for the test. Default 1000. A
#'   value of 0 omits the test.
#' @param seed Optional. Seed for the surrogates; a single number. The
#'   random number state of the caller is restored afterwards.
#' @param x,object A `dynrqa_profile` result.
#' @param digits Number of decimals shown. Default 2. p-values are shown
#'   unrounded.
#' @param unit For `plot()`: the pair to draw, as a label from the
#'   `unit` column of `summary()` or as its row number. Default: the first.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_profile`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   pair, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the pair.}
#'     \item{`team`, `group`}{character: present only when given.}
#'     \item{`x`, `y`}{character: the labels of the two sequences.}
#'     \item{`peak_lag`}{integer: the lag with the largest excess. It is
#'       `NA`, with `peak_excess`, when no lag has overlap.}
#'     \item{`peak_excess`}{numeric: the excess recurrence at that lag, in
#'       percentage points.}
#'     \item{`leader`}{character: the sequence that leads at the peak.
#'       This is `x` for a positive lag and `y` for a negative one. It is
#'       `"none"` when the peak is at lag 0, has no excess or is
#'       undefined.}
#'     \item{`surrogates`}{integer: the number of surrogates used. This
#'       column and the next two are present only when the test is run.}
#'     \item{`p`}{numeric: the p-value of the peak.}
#'     \item{`p_adjusted`}{numeric: `p` adjusted over the pairs by the
#'       method of Benjamini and Hochberg (1995).}
#'   }
#'
#'   [lag_recurrence()] returns the full profile. `print()` reports the
#'   number of surrogates actually used, which is below `iter` when fewer
#'   are admissible, and returns `x` invisibly. `plot()` draws the profile of one pair with its chance
#'   level and peak. It returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_no_pairs`}{No team has two sequences.}
#'   \item{`dynrqa_short_for_surrogates`}{This warning reports how many
#'     pairs are too short for the test.}
#' }
#' The other conditions are those of [cross_rqa()].
#'
#' @references
#' Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
#' rate: A practical and powerful approach to multiple testing. *Journal of
#' the Royal Statistical Society: Series B, 57*(1), 289-300.
#' \doi{10.1111/j.2517-6161.1995.tb02031.x}
#'
#' Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
#' zero: Calculating exact p-values when permutations are randomly drawn.
#' *Statistical Applications in Genetics and Molecular Biology, 9*(1), 39.
#' \doi{10.2202/1544-6115.1585}
#'
#' Richardson, D. C., & Dale, R. (2005). Looking to understand: The coupling
#' between speakers' and listeners' eye movements and its relationship to
#' discourse comprehension. *Cognitive Science, 29*(6), 1045-1060.
#' \doi{10.1207/s15516709cog0000_29}
#'
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA): A tutorial in R. *Frontiers in Psychology, 9*, Article 2232.
#' \doi{10.3389/fpsyg.2018.02232}
#'
#' @seealso [lag_recurrence()] for the profile at every lag.
#'   [window_profile()] for profiles in sliding windows. [sync_network()]
#'   for team networks built from lagged recurrence. [anisotropy()] for
#'   another description of a pair.
#'
#' @examples
#' teams <- subset(group_regulation_long, Group <= 2)
#' prof <- diagonal_profile(teams,
#'   actor = "Actor", action = "Action",
#'   time = "Time", team = "Group", max_lag = 3,
#'   iter = 200, seed = 1
#' )
#' prof
#' plot(prof, unit = "1 | 1 ~ 2")
#' @export
diagonal_profile <- function(data, y = NULL, actor = NULL, action = NULL,
                             value = NULL,
                             time = NULL, session = NULL, order = NULL,
                             group = NULL, team = NULL, time_threshold = 900,
                             type = c("auto", "categorical", "continuous"),
                             radius = NULL, target_rr = NULL,
                             embed = 1L, delay = 1L,
                             normalize = c("none", "unit", "zscore"),
                             rescale = c("none", "mean", "max"),
                             metric = c("euclidean", "maximum", "manhattan"),
                             max_lag = 10L, iter = 1000L, seed = NULL) {
  type <- match.arg(type)
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  .check(
    .is_count(max_lag, min = 0),
    "`max_lag` must be a single integer >= 0."
  )
  max_lag <- as.integer(max_lag)
  iter <- .check_iter(iter)
  set <- .pair_set(
    data, y, actor, action, time, session, order, group, team,
    time_threshold
  )
  settings <- .rqa_settings(
    .resolve_type(set$seqs, type), radius, embed,
    delay, normalize, rescale, metric, 2L, 2L, 0L, target_rr
  )
  lags <- seq.int(-max_lag, max_lag)
  units <- set$pairs$units

  per_pair <- .with_seed(seed, lapply(seq_len(nrow(units)), \(r) {
    ij <- c(set$pairs$i[r], set$pairs$j[r])
    p <- .prepare_set(
      set$seqs[ij], set$labels[ij], settings$type,
      settings$embed, settings$delay, settings$normalize
    )
    s <- .pair_settings(p[[1L]], p[[2L]], settings)
    rec <- .lag_rec(p[[1L]], p[[2L]], lags, s)
    chance <- .overall_rec(p[[1L]], p[[2L]], s)
    peak <- .peak(lags, rec - chance)
    test <- if (iter > 0L) {
      idx <- .surrogate_index(p[[2L]]$n, iter, max_lag, "shift")
      null <- if (is.null(idx)) {
        NULL
      } else {
        .null_peaks(.lag_rec_surrogate(p[[1L]], p[[2L]], lags, s, idx) - chance)
      }
      .surrogate_p(peak[["excess"]], null)
    } else {
      c(p = NA_real_, surrogates = 0)
    }
    list(
      profile = data.frame(
        lag = lags, recurrence = rec, chance = chance,
        excess = rec - chance
      ),
      peak = peak, test = test
    )
  }))

  profile <- do.call(rbind, Map(\(pp, r) {
    cbind(units[r, , drop = FALSE], pp$profile, row.names = NULL)
  }, per_pair, seq_len(nrow(units))))
  peaks <- do.call(rbind, lapply(per_pair, \(pp) {
    as.data.frame(as.list(pp$peak))
  }))
  leader <- ifelse(
    is.na(peaks$excess) | peaks$excess <= 0 | peaks$lag == 0, "none",
    ifelse(peaks$lag > 0, units$x, units$y)
  )
  peak_table <- cbind(units, data.frame(
    peak_lag = as.integer(peaks$lag),
    peak_excess = peaks$excess,
    leader = leader,
    stringsAsFactors = FALSE
  ))
  if (iter > 0L) {
    p <- vapply(per_pair, \(pp) pp$test[["p"]], numeric(1))
    if (anyNA(p)) {
      .warn(
        sprintf(paste0(
          "%d pair(s) are too short for a circular shift beyond ",
          "max_lag = %d: their p is NA."
        ), sum(is.na(p)), max_lag),
        "dynrqa_short_for_surrogates"
      )
    }
    peak_table$surrogates <- vapply(
      per_pair, \(pp) as.integer(pp$test[["surrogates"]]),
      integer(1)
    )
    peak_table$p <- p
    peak_table$p_adjusted <- stats::p.adjust(p, method = "BH")
  }
  rownames(profile) <- NULL
  rownames(peak_table) <- NULL
  structure(
    list(
      peaks = peak_table, profile = profile, settings = settings,
      max_lag = max_lag, iter = iter, call = match.call()
    ),
    class = "dynrqa_profile"
  )
}

#' @rdname diagonal_profile
#' @export
print.dynrqa_profile <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  n <- nrow(x$peaks)
  cat(sprintf(
    "Diagonal recurrence profiles, %s: %d pair%s, lags -%d to %d\n",
    x$settings$type, n, if (n == 1L) "" else "s", x$max_lag, x$max_lag
  ))
  cat(if (x$iter > 0L) {
    sprintf(
      "Circular-shift surrogate test, %s, BH-adjusted over pairs\n",
      .surrogate_count_text(x$peaks$surrogates, x$iter)
    )
  } else {
    "No surrogate test (iter = 0)\n"
  })
  .print_preview(.tidy_table(x$peaks, digits), digits, "summary()")
  invisible(x)
}

#' @rdname diagonal_profile
#' @export
summary.dynrqa_profile <- function(object, digits = 2L, ...) {
  .tidy_table(object$peaks, digits)
}

#' @rdname diagonal_profile
#' @export
plot.dynrqa_profile <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  idx <- .match_unit(x$peaks$unit, unit)
  label <- x$peaks$unit[idx]
  pr <- x$profile[x$profile$unit == label, , drop = FALSE]
  pk <- x$peaks[idx, , drop = FALSE]
  .plot_profile(pr$lag, pr$recurrence, pr$chance[1L], pk$peak_lag,
    main = sprintf("Diagonal recurrence profile: %s", label),
    xlab = sprintf("lag (positive: %s follows %s)", pk$y, pk$x),
    digits = digits
  )
  invisible(NULL)
}

#' Lag-by-lag recurrence of a diagonal profile
#'
#' @description
#' A diagonal recurrence profile gives, for each lag, the percentage of
#' recurrent points on the corresponding diagonal of the cross-recurrence
#' plot (Wallot & Leonardi 2018). The shape of the profile indicates
#' whether the coupling between two sequences is concentrated at one lag
#' or spread over several.
#'
#' `lag_recurrence()` returns the full profile behind a
#' [diagonal_profile()] result, with one row per pair and lag.
#'
#' @param x A `dynrqa_profile` result.
#' @param unit Optional. Pair labels from the `unit` column of `summary()`,
#'   or row numbers. Default `NULL`, every pair.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per pair and lag,
#'   with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the pair. The columns `team`
#'       and `group` follow when given, then `x` and `y`, the labels of
#'       the two sequences.}
#'     \item{`lag`}{integer: the lag. Positive lags are `y` later than
#'       `x`.}
#'     \item{`recurrence`}{numeric: the percentage of the points on that
#'       diagonal that are recurrent. It is `NA` for a lag that exceeds
#'       the length of the pair.}
#'     \item{`chance`}{numeric: the recurrence rate of the whole plot, in
#'       percent. It is the same at every lag of a pair.}
#'     \item{`excess`}{numeric: recurrence minus chance, in percentage
#'       points.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_unknown_unit`}{A pair does not exist.}
#' }
#'
#' @references
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA): A tutorial in R. *Frontiers in Psychology, 9*, Article 2232.
#' \doi{10.3389/fpsyg.2018.02232}
#'
#' @seealso [diagonal_profile()] for the peak of each profile and its
#'   test.
#'
#' @examples
#' prof <- diagonal_profile(c("a", "b", "c", "a", "b", "c", "a", "b"),
#'   y = c("c", "a", "b", "c", "a", "b", "c", "a"),
#'   max_lag = 2, iter = 0
#' )
#' lag_recurrence(prof)
#' @export
lag_recurrence <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_profile"),
    "`x` must be a result of diagonal_profile()."
  )
  profile <- x$profile
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$peaks$unit, u), integer(1))
    profile <- profile[profile$unit %in% x$peaks$unit[idx], , drop = FALSE]
  }
  .tidy_table(profile, digits)
}
