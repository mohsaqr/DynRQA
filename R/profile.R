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
    return(100 * shared / (px$n * py$n))
  }
  ks <- seq.int(-(px$n - 1L), py$n - 1L)
  hits <- vapply(ks, \(k) {
    j <- .diag_index(k, px$n, py$n)
    sum(.rec_idx(px, py, j, j + k, settings))
  }, integer(1))
  100 * sum(hits) / (px$n * py$n)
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
# then to the negative lag (deterministic).
.peak <- function(lags, excess) {
  o <- order(-excess, abs(lags), lags)
  c(lag = lags[o[1L]], excess = excess[o[1L]])
}

# Returns c(p, surrogates): the Monte Carlo / exact p-value (b + 1) / (m + 1)
# and the number m of surrogates actually used.
.surrogate_p <- function(observed, null) {
  if (is.null(null)) {
    return(c(p = NA_real_, surrogates = 0))
  }
  tol <- sqrt(.Machine$double.eps)
  c(
    p = (sum(null >= observed - tol) + 1) / (length(null) + 1),
    surrogates = length(null)
  )
}

.check_iter <- function(iter) {
  .check(.is_count(iter, min = 0), "`iter` must be a single integer >= 0.")
  as.integer(iter)
}

#' Diagonal Recurrence Profiles: Lead and Lag Within Pairs
#'
#' `diagonal_profile()` measures, for every pair of sequences, how often the
#' second sequence (`y`) repeats the first (`x`) exactly `k` steps later, for
#' `k` from `-max_lag` to `max_lag` (Wallot & Leonardi 2018). Recurrence at
#' lag `k` is the percentage of recurrent cells on diagonal `k` of the
#' cross-recurrence plot. Chance is the recurrence rate of the whole plot:
#' what alignment would give if it carried no information. Excess is
#' recurrence minus chance, in percentage points.
#'
#' A peak at a positive lag means `y` follows `x` (`x` leads); a peak at a
#' negative lag means `x` follows `y`. With `iter > 0`, a circular-shift
#' surrogate test asks whether the peak exceeds what the same two sequences
#' give when their alignment is broken: `y` is shifted by more than
#' `max_lag` steps, which keeps each sequence's own structure.
#'
#' @inheritParams cross_rqa
#' @param max_lag Largest lag in steps (default 10).
#' @param iter Maximum number of surrogates for the test (default 1000; `0`
#'   skips the test). When a sequence admits at most `iter` distinct
#'   surrogates, each is used once and the test is exact; otherwise `iter`
#'   distinct ones are drawn. The p-value is (b + 1) / (m + 1) for b of m
#'   surrogates at least as extreme (Phipson & Smyth 2010).
#' @param seed Optional seed for the surrogates; the caller's random state is
#'   restored afterwards.
#' @param x,object A `dynrqa_profile` result.
#' @param digits Decimals shown (default 2). p-values are never rounded.
#' @param unit For `plot()`: the pair to draw (a label from the `unit`
#'   column of `summary()`, or its row number). Default: the first.
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_profile`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per pair: `unit`, `team` (when given), `x`, `y`, `peak_lag`,
#'     `peak_excess`, `leader` (the sequence that leads at the peak, or
#'     `"none"` when the peak is at lag 0 or has no excess), and, with
#'     `iter > 0`, `surrogates` (the number used), `p` and `p_adjusted`
#'     (Benjamini-Hochberg over pairs).
#'   - [lag_recurrence()] returns the full profile.
#'   - `print()` returns `x` invisibly; `plot()` draws the profile of one pair
#'     and returns `NULL` invisibly.
#'
#' @references
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA) - a tutorial in R. *Frontiers in Psychology, 9*, 2232.
#'
#' Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
#' zero: Calculating exact p-values when permutations are randomly drawn.
#' *Statistical Applications in Genetics and Molecular Biology, 9*(1), 39.
#'
#' Richardson, D. C., & Dale, R. (2005). Looking to understand: The coupling
#' between speakers' and listeners' eye movements and its relationship to
#' discourse comprehension. *Cognitive Science, 29*(6), 1045-1060.
#'
#' @seealso [lag_recurrence()], [window_profile()], [anisotropy()],
#'   [sync_network()], [cross_rqa()]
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
        apply(.lag_rec_surrogate(p[[1L]], p[[2L]], lags, s, idx) - chance,
          1L, max,
          na.rm = TRUE
        )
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
  leader <- ifelse(peaks$excess <= 0 | peaks$lag == 0, "none",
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
    sprintf(paste0(
      "Circular-shift surrogate test, %d surrogates, ",
      "BH-adjusted over pairs\n"
    ), x$iter)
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

#' Lag-by-Lag Recurrence of a Diagonal Profile
#'
#' Returns the full diagonal recurrence profile of a [diagonal_profile()]
#' result: one row per pair and lag.
#'
#' @param x A `dynrqa_profile` result.
#' @param unit `NULL` (all pairs), or pair labels (from the `unit` column of
#'   `summary()`) or row numbers.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table`: the pair columns (`unit`,
#'   `team` when given, `x`, `y`), `lag`, `recurrence` (percent of cells on
#'   that diagonal that recur), `chance` (recurrence rate of the whole plot,
#'   percent) and `excess` (`recurrence - chance`, percentage points).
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
