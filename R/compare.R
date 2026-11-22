#' Compare RQA Measures Between Groups
#'
#' `compare_rqa()` compares each RQA measure between every pair of groups of
#' a [rqa()], [cross_rqa()] or [md_rqa()] result. For each measure and pair
#' it reports the group means, their difference with a bootstrap percentile
#' confidence interval, Hedges' g with its interval, the permutation effect
#' size used by Nestimate and tna, and a permutation p-value; p-values are
#' adjusted with Benjamini-Hochberg over all rows. Intervals follow
#' `boot::boot.ci(type = "perc")` (Davison & Hinkley 1997) on a bootstrap
#' stratified by group; the exact permutation p equals
#' `coin::oneway_test(distribution = "exact")`.
#'
#' Units with an undefined measure (`NA`, e.g. `TT` without vertical lines)
#' do not enter that measure's comparison; `n_a` and `n_b` count the units
#' used. When an actor contributes several units (sessions), resampling and
#' relabelling move whole actors (`block = "auto"` or `"actor"`), so the
#' test respects the nesting; the group must then be constant within actor.
#' When the two groups admit at most `iter` distinct relabellings, each is
#' used once and the test is exact.
#'
#' @param x For `compare_rqa()`: a `dynrqa` result whose units carry a group
#'   (`rqa(..., group = )`). For the methods: a `dynrqa_comparison` result.
#' @param group Name of the unit column that defines the groups (default
#'   `"group"`).
#' @param measures Measures to compare (default `RR`, `DET`, `L`, `ENTR`,
#'   `LAM`, `TT`).
#' @param iter Number of bootstrap resamples and maximum number of
#'   permutations (default 1000).
#' @param ci Confidence level of the intervals (default 0.95).
#' @param block `"auto"` (block by actor when an actor has several units),
#'   `"actor"` or `"none"`.
#' @param seed Optional seed; the caller's random state is restored.
#' @param interval `"percentile"` (default) or `"bca"`: the bias-corrected
#'   and accelerated interval of Efron (1987), exactly as
#'   `boot::boot.ci(type = "bca")` with jackknife influence values over the
#'   resampled blocks. It corrects the percentile interval for bias and
#'   skewness of the bootstrap distribution. It is `NA`, with a
#'   `dynrqa_no_interval` warning, when it cannot be computed: every
#'   bootstrap replicate lies on one side of the estimate, the data do not
#'   vary, or leaving one block out leaves a group too small for the
#'   statistic (Hedges' g needs two units per group).
#' @param object A `dynrqa_comparison` result.
#' @param digits Decimals shown (default 2). p-values are never rounded.
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_comparison`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per measure and pair of groups: `measure`, `group_a`, `group_b`,
#'     `n_a`, `n_b`, `mean_a`, `mean_b`, `difference` (`mean_a - mean_b`),
#'     `ci_lower`, `ci_upper`, `g` (Hedges' g), `g_lower`, `g_upper`,
#'     `effect_size` (the difference divided by the standard deviation of
#'     the permuted differences, as in Nestimate's and tna's
#'     `permutation_test()`), `permutations`, `p` and `p_adjusted`.
#'   - `print()` returns `x` invisibly. `plot()` draws Hedges' g with its
#'     interval for every row (filled marker when `p_adjusted < .05`) and
#'     returns `NULL` invisibly.
#'
#' @references
#' Hedges, L. V. (1981). Distribution theory for Glass's estimator of effect
#' size and related estimators. *Journal of Educational Statistics, 6*(2),
#' 107-128.
#'
#' Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
#' application*. Cambridge University Press.
#'
#' Efron, B. (1987). Better bootstrap confidence intervals. *Journal of the
#' American Statistical Association, 82*(397), 171-185.
#'
#' Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
#' rate: A practical and powerful approach to multiple testing. *Journal of
#' the Royal Statistical Society: Series B, 57*(1), 289-300.
#'
#' @seealso [rqa()], [surrogate_rqa()]
#'
#' @examples
#' # teams 1-100 are high achievers, 101-200 low: take ten of each
#' students <- subset(group_regulation_long, Group <= 10 | Group > 190)
#' fit <- rqa(students,
#'   actor = "Actor", action = "Action", time = "Time",
#'   group = "Achiever"
#' )
#' cmp <- compare_rqa(fit, iter = 500, seed = 1)
#' cmp
#' plot(cmp)
#' @export
compare_rqa <- function(x, group = "group",
                        measures = c("RR", "DET", "L", "ENTR", "LAM", "TT"),
                        iter = 1000L, ci = 0.95,
                        block = c("auto", "actor", "none"), seed = NULL,
                        interval = c("percentile", "bca")) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa() or md_rqa()."
  )
  block <- match.arg(block)
  interval <- match.arg(interval)
  iter <- .check_iter(iter)
  .check(iter >= 1L, "`iter` must be at least 1.")
  .check(
    is.numeric(ci) && length(ci) == 1L && ci > 0 && ci < 1,
    "`ci` must be a single number between 0 and 1."
  )
  lapply(measures, .check_measure)
  units <- x$metrics
  .check(
    is.character(group) && length(group) == 1L && group %in% names(units),
    sprintf(paste0(
      "The units have no %s column. Pass `group =` to rqa() (or name a ",
      "unit column)."
    ), sQuote(group, FALSE)),
    class = "dynrqa_missing_column"
  )
  labels <- as.character(units[[group]])
  levels <- sort(unique(labels[!is.na(labels)]))
  .check(length(levels) >= 2L, "Comparison needs at least two groups.",
    class = "dynrqa_no_pairs"
  )

  repeated_actor <- "actor" %in% names(units) && anyDuplicated(units$actor) > 0L
  .check(
    block != "actor" || "actor" %in% names(units),
    "block = \"actor\" needs units with an `actor` column."
  )
  blocks <- if (block == "actor" || (block == "auto" && repeated_actor)) {
    units$actor
  } else {
    as.character(seq_len(nrow(units)))
  }
  .constant_group_within(labels, blocks)

  pairs <- utils::combn(levels, 2L, simplify = FALSE)
  grid <- expand.grid(
    pair = seq_along(pairs), measure = measures,
    stringsAsFactors = FALSE
  )
  rows <- .with_seed(seed, lapply(seq_len(nrow(grid)), \(r) {
    ab <- pairs[[grid$pair[r]]]
    m <- grid$measure[r]
    keep <- labels %in% ab & !is.na(units[[m]])
    res <- .compare_two(
      units[[m]][keep], labels[keep] == ab[1L],
      blocks[keep], iter, ci, interval
    )
    cbind(data.frame(measure = m, group_a = ab[1L], group_b = ab[2L]), res)
  }))
  table <- do.call(rbind, rows)
  lost <- sum(
    (is.na(table$ci_lower) & !is.na(table$difference)) |
      (is.na(table$g_lower) & !is.na(table$g))
  )
  if (interval == "bca" && lost > 0L) {
    .warn(
      sprintf(
        paste0(
          "%d BCa interval(s) could not be computed and are NA: the ",
          "jackknife needs at least three blocks per group and a bootstrap ",
          "distribution on both sides of the estimate."
        ),
        lost
      ),
      "dynrqa_no_interval"
    )
  }
  table$p_adjusted <- stats::p.adjust(table$p, "BH")
  rownames(table) <- NULL
  structure(
    list(
      comparisons = table, group = group, iter = iter, ci = ci,
      blocked = !identical(blocks, as.character(seq_len(nrow(units)))),
      kind = x$kind, call = match.call()
    ),
    class = "dynrqa_comparison"
  )
}

.constant_group_within <- function(labels, blocks) {
  per_block <- tapply(labels, blocks, \(g) length(unique(g)))
  .check(all(per_block == 1L),
    paste0(
      "The group changes within an actor, so actors cannot be resampled ",
      "as blocks. Use block = \"none\"."
    ),
    class = "dynrqa_bad_grouping"
  )
}

# One measure, one pair of groups. `in_a` marks group a; `blocks` are the
# resampling units (actors or single units).
.compare_two <- function(v, in_a, blocks, iter, ci, interval = "percentile") {
  na <- sum(in_a)
  nb <- sum(!in_a)
  if (na < 2L || nb < 2L) {
    return(data.frame(
      n_a = na, n_b = nb, mean_a = .mean_or_na(v[in_a]),
      mean_b = .mean_or_na(v[!in_a]), difference = NA_real_,
      ci_lower = NA_real_, ci_upper = NA_real_, g = NA_real_,
      g_lower = NA_real_, g_upper = NA_real_, effect_size = NA_real_,
      permutations = 0L, p = NA_real_
    ))
  }
  block_of <- match(blocks, unique(blocks))
  block_a <- as.vector(tapply(in_a, block_of, `[`, 1L))
  diff_of <- \(a) mean(v[a]) - mean(v[!a])
  observed <- diff_of(in_a)

  boot <- .boot_replicates(v, block_of, block_a, iter)
  if (interval == "bca") {
    rows_of <- split(seq_along(v), factor(block_of, levels = seq_along(block_a)))
    g_of <- \(rows) .hedges_g(v[rows][in_a[rows]], v[rows][!in_a[rows]])
    d_of <- \(rows) mean(v[rows][in_a[rows]]) - mean(v[rows][!in_a[rows]])
    diff_ci <- .bca_ci(
      boot[1L, ], observed, .jack_influence(d_of, rows_of, block_a), ci
    )
    g_ci <- .bca_ci(
      boot[2L, ], .hedges_g(v[in_a], v[!in_a]),
      .jack_influence(g_of, rows_of, block_a), ci
    )
  } else {
    diff_ci <- .percentile_ci(boot[1L, ], ci)
    g_ci <- .percentile_ci(boot[2L, ], ci)
  }

  null <- vapply(.relabellings(block_a, iter),
                 \(set) diff_of(block_of %in% set), numeric(1))
  tol <- sqrt(.Machine$double.eps)
  null_sd <- if (length(null) > 1L) stats::sd(null) else NA_real_
  data.frame(
    n_a = na, n_b = nb, mean_a = mean(v[in_a]), mean_b = mean(v[!in_a]),
    difference = observed, ci_lower = diff_ci[1L], ci_upper = diff_ci[2L],
    g = .hedges_g(v[in_a], v[!in_a]), g_lower = g_ci[1L], g_upper = g_ci[2L],
    effect_size = if (isTRUE(null_sd > 0)) observed / null_sd else NA_real_,
    permutations = length(null),
    p = (sum(abs(null) >= abs(observed) - tol) + 1) / (length(null) + 1)
  )
}

# Stratified (cluster) bootstrap: blocks are resampled with replacement
# within each group, every unit of a drawn block enters (Davison & Hinkley
# 1997, sec. 3.8). Returns a 2 x iter matrix: mean difference, Hedges' g.
.boot_replicates <- function(v, block_of, block_a, iter) {
  ids_a <- which(block_a)
  ids_b <- which(!block_a)
  rows_of <- split(seq_along(v), factor(block_of, levels = seq_along(block_a)))
  vapply(seq_len(iter), \(b) {
    pick_a <- ids_a[sample.int(length(ids_a), length(ids_a), replace = TRUE)]
    pick_b <- ids_b[sample.int(length(ids_b), length(ids_b), replace = TRUE)]
    .boot_statistic(v, unlist(rows_of[pick_a]), unlist(rows_of[pick_b]))
  }, numeric(2))
}

.boot_statistic <- function(v, rows_a, rows_b) {
  c(mean(v[rows_a]) - mean(v[rows_b]), .hedges_g(v[rows_a], v[rows_b]))
}

# Percentile interval exactly as boot::boot.ci(type = "perc"): order
# statistics (R + 1) * alpha, interpolated on the normal scale when not an
# integer (boot:::norm.inter; Davison & Hinkley 1997, eq. 5.8).
.percentile_ci <- function(t, ci) {
  .norm_inter(t, (1 + c(-ci, ci)) / 2)
}

# BCa interval exactly as boot::boot.ci(type = "bca") given jackknife
# influence values (boot:::bca.ci; Efron 1987; Davison & Hinkley 1997, sec.
# 5.3.2): the percentile levels are shifted by the bias correction `w` (from
# the share of replicates below the estimate `t0`) and the acceleration `a`
# (from the skewness of the influence values). No interval when either is
# not finite, e.g. when every replicate lies on one side of the estimate.
.bca_ci <- function(t, t0, influence, ci) {
  t <- t[is.finite(t)]
  if (length(t) == 0L || !is.finite(t0)) return(c(NA_real_, NA_real_))
  w <- stats::qnorm(sum(t < t0) / length(t))
  a <- sum(influence^3) / (6 * sum(influence^2)^1.5)
  if (!is.finite(w) || !is.finite(a)) return(c(NA_real_, NA_real_))
  z <- stats::qnorm((1 + c(-ci, ci)) / 2)
  # the transform has a pole at a * (w + z) = 1; beyond it the levels no
  # longer run from low to high and there is no interval
  if (any(1 - a * (w + z) <= 0)) return(c(NA_real_, NA_real_))
  .norm_inter(t, stats::pnorm(w + (w + z) / (1 - a * (w + z))))
}

# Jackknife influence values as boot:::usual.jack: for each block,
# (blocks in its stratum - 1) * (estimate - estimate without that block).
# `statistic` takes the row numbers kept.
.jack_influence <- function(statistic, rows_of, stratum) {
  all_rows <- unlist(rows_of, use.names = FALSE)
  t0 <- statistic(all_rows)
  per_stratum <- as.vector(table(stratum)[as.character(stratum)])
  vapply(seq_along(rows_of), \(b) {
    (per_stratum[b] - 1) *
      (t0 - statistic(unlist(rows_of[-b], use.names = FALSE)))
  }, numeric(1))
}

# Order statistics of `t` at the levels `alpha`, interpolated on the normal
# scale when (R + 1) * alpha is not an integer (boot:::norm.inter).
.norm_inter <- function(t, alpha) {
  t <- sort(t[is.finite(t)])
  big_r <- length(t)
  if (big_r == 0L) return(c(NA_real_, NA_real_))
  rk <- (big_r + 1) * alpha
  k <- trunc(rk)
  vapply(seq_along(alpha), \(i) {
    # beyond the sample the extreme order statistics are used, as in boot
    if (k[i] <= 0L) return(t[1L])
    if (k[i] >= big_r) return(t[big_r])
    if (k[i] == rk[i]) return(t[k[i]])
    z <- stats::qnorm(c(alpha[i], k[i] / (big_r + 1), (k[i] + 1) / (big_r + 1)))
    t[k[i]] + (z[1L] - z[2L]) / (z[3L] - z[2L]) * (t[k[i] + 1L] - t[k[i]])
  }, numeric(1))
}

# Relabellings of the blocks for the permutation test: every other split
# when there are at most `iter` of them (exact test), otherwise `iter`
# random splits. Each element lists the blocks assigned to group a.
.relabellings <- function(block_a, iter) {
  n_blocks <- length(block_a)
  n_a <- sum(block_a)
  if (choose(n_blocks, n_a) - 1 <= iter) {
    all_sets <- utils::combn(n_blocks, n_a, simplify = FALSE)
    observed_set <- which(block_a)
    is_observed <- vapply(all_sets, \(set) {
      length(set) == length(observed_set) && all(set == observed_set)
    }, logical(1))
    return(all_sets[!is_observed])
  }
  lapply(seq_len(iter), \(b) sample.int(n_blocks, n_a))
}

.mean_or_na <- function(v) if (length(v) > 0L) mean(v) else NA_real_

# Hedges' g: standardised mean difference with the small-sample correction.
.hedges_g <- function(a, b) {
  na <- length(a)
  nb <- length(b)
  ss <- (na - 1) * stats::var(a) + (nb - 1) * stats::var(b)
  pooled <- sqrt(ss / (na + nb - 2))
  if (!is.finite(pooled) || pooled == 0) {
    return(NA_real_)
  }
  (mean(a) - mean(b)) / pooled * (1 - 3 / (4 * (na + nb) - 9))
}

#' @rdname compare_rqa
#' @export
print.dynrqa_comparison <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    "Group comparison of %s measures by %s: %d comparisons\n",
    .kind_label(x$kind), x$group, nrow(x$comparisons)
  ))
  cat(sprintf(
    "%d%% bootstrap CIs and permutation p (%s), BH-adjusted over all rows\n",
    round(100 * x$ci), if (x$blocked) "actors resampled as blocks" else "units"
  ))
  .print_preview(.tidy_table(x$comparisons, digits), digits, "summary()")
  invisible(x)
}

#' @rdname compare_rqa
#' @export
summary.dynrqa_comparison <- function(object, digits = 2L, ...) {
  .tidy_table(object$comparisons, digits)
}

#' @rdname compare_rqa
#' @export
plot.dynrqa_comparison <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cmp <- x$comparisons
  .plot_forest(
    labels = sprintf("%s: %s vs %s", cmp$measure, cmp$group_a, cmp$group_b),
    estimate = cmp$g, lower = cmp$g_lower, upper = cmp$g_upper,
    significant = cmp$p_adjusted < 0.05,
    p = cmp$p_adjusted, digits = digits,
    xlab = "Hedges' g (group a - group b)",
    main = sprintf("RQA measures by %s", x$group)
  )
  invisible(NULL)
}
