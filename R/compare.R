#' Compare RQA measures between groups
#'
#' @description
#' A group comparison examines whether the recurrence measures of the
#' sequences in one group differ from those in another. Each measure is
#' summarized by its group means, and the difference between two means is
#' described by its size, its uncertainty and a test against random
#' assignment of the sequences to the groups.
#'
#' `compare_rqa()` compares each measure between every pair of groups of a
#' result fitted with `group`. For each measure and pair of groups, the
#' result provides the group means and their difference with a bootstrap
#' confidence interval, together with Hedges' g (Hedges 1981) and a
#' permutation test of the difference.
#'
#' The comparison treats the units as the observations. When an actor
#' contributes several units, whole actors are resampled and relabelled,
#' so that the intervals and the test respect the nesting. For the mean of
#' each group with its interval, use [group_measures()].
#'
#' @details
#' Units in which a measure is undefined do not enter the comparison of
#' that measure. An example is `TT` for a unit without vertical lines.
#' The columns `n_a` and `n_b` report the units used. When a group has
#' fewer than two such units, the comparison reports the means without an
#' interval or a test.
#'
#' A difference between groups describes the units analysed. Recurrence
#' measures depend on the length of a sequence, so that groups whose
#' sequences differ in length can differ in a measure for that reason.
#'
#' @section Confidence intervals:
#' The intervals come from a bootstrap stratified by group, in which
#' blocks are drawn with replacement within each group. With
#' `block = "auto"`, a block is an actor with all of its units when an
#' actor has several units, and a single unit otherwise. With `"actor"`, a
#' block is always an actor, which requires units with an `actor` column.
#' With `"none"`, a block is always a single unit. `block` can also name a
#' unit column, such as `"team"`, whose values are then the blocks. The
#' group is required to be constant within a block. The columns
#' `n_blocks_a` and `n_blocks_b` report the independent blocks, and the
#' interval and the test need at least two blocks in each group: two units
#' of one block count once. The percentile
#' interval follows the `boot.ci()` function of the boot package (Davison
#' & Hinkley 1997).
#'
#' The alternative is the bias-corrected and accelerated interval of
#' Efron (1987), which adjusts the percentile interval for bias and
#' skewness of the bootstrap distribution. It is computed as in
#' `boot.ci()`, with jackknife influence values over the resampled blocks.
#' It is `NA` when it cannot be computed. This occurs when every bootstrap
#' replicate lies on one side of the estimate, when the data do not vary,
#' or when leaving one block out leaves a group too small for the
#' statistic. Hedges' g requires two units per group.
#'
#' @section Pairs that share a participant:
#' The pairs of a [cross_rqa()] result are not independent when they share
#' a participant, as the pairs within a team do. Under `block = "auto"` or
#' `"none"` the independent unit is then unknown, so that the comparison
#' gives the means, the difference and Hedges' g, but no interval and no
#' test: `ci_lower`, `ci_upper`, `g_lower`, `g_upper`, `effect_size`, `p`,
#' `p_adjusted`, `n_blocks_a` and `n_blocks_b` are `NA`, with a warning of
#' class `dynrqa_dependent_units`. Naming a unit column in `block`, such as
#' `block = "team"`, tests at the level of its blocks. The column is taken
#' as the caller's statement of the independent unit: its blocks should
#' hold every pair of a participant.
#'
#' @section Permutation test:
#' The test relabels the blocks. Its p-value is two-sided and equals
#' \eqn{(b + 1) / (m + 1)} for \eqn{b} of \eqn{m} relabellings whose
#' absolute difference is at least the observed one. When the two groups
#' admit at most `iter` distinct relabellings, each is used once and the
#' test is exact. The exact p-value equals that of the exact
#' `oneway_test()` of the coin package. p-values are adjusted over all
#' rows of the table by the method of Benjamini and Hochberg (1995).
#'
#' @param x A result of [rqa()], [cross_rqa()], [md_rqa()] or
#'   [joint_rqa()] that was fitted with `group`. For the methods: a
#'   `dynrqa_comparison` result.
#' @param group Name of the unit column that defines the groups. Default
#'   `"group"`. It cannot be `unit` or a measure.
#' @param measures Names of the measures to compare, from the thirteen of
#'   [rqa()]; at least one, each named once. Default `RR`, `DET`, `L`,
#'   `ENTR`, `LAM` and `TT`.
#' @param iter Number of bootstrap resamples and maximum number of
#'   relabellings; a positive integer. Default 1000.
#' @param ci Confidence level of the intervals; between 0 and 1. Default
#'   0.95.
#' @param block Resampling unit: `"auto"` (default), `"actor"`, `"none"`
#'   or the name of a unit column, such as `"team"`. See *Confidence
#'   intervals*.
#' @param seed Optional. Seed for the resamples and relabellings; a single
#'   number. The random number state of the caller is restored afterwards.
#' @param interval `"percentile"` (default) or `"bca"`, the bias-corrected
#'   and accelerated interval.
#' @param object A `dynrqa_comparison` result.
#' @param digits Number of decimals shown. Default 2. p-values are shown
#'   unrounded.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_comparison`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   measure and pair of groups, with the columns
#'   \describe{
#'     \item{`measure`}{character: the measure.}
#'     \item{`group_a`, `group_b`}{character: the two groups, in
#'       alphabetical order.}
#'     \item{`n_a`, `n_b`}{integer: the units of each group in which the
#'       measure is defined.}
#'     \item{`n_blocks_a`, `n_blocks_b`}{integer: the independent blocks
#'       among those units. `NA` when pairs share participants and no
#'       block column is named.}
#'     \item{`mean_a`, `mean_b`}{numeric: the group means.}
#'     \item{`difference`}{numeric: the mean of group a minus the mean of
#'       group b.}
#'     \item{`ci_lower`, `ci_upper`}{numeric: the bootstrap interval of the
#'       difference.}
#'     \item{`g`}{numeric: Hedges' g, the difference over the pooled
#'       standard deviation with the small-sample correction. It is `NA`
#'       when the pooled standard deviation is 0.}
#'     \item{`g_lower`, `g_upper`}{numeric: the bootstrap interval of g.}
#'     \item{`effect_size`}{numeric: the difference divided by the standard
#'       deviation of the relabelled differences. This is the effect size
#'       of the permutation tests in the Nestimate and tna packages.}
#'     \item{`permutations`}{integer: the number of relabellings used.}
#'     \item{`p`}{numeric: the permutation p-value.}
#'     \item{`p_adjusted`}{numeric: `p` adjusted over all rows.}
#'   }
#'
#'   `print()` returns `x` invisibly. `plot()` draws Hedges' g with its
#'   interval for every row. The marker is filled where the adjusted
#'   p-value is below .05. It returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_missing_column`}{The units have no column of the name
#'     given in `group` or `block`, or the result lacks one of the measures.
#'     The first is the case for a result fitted without groups.}
#'   \item{`dynrqa_no_pairs`}{That column has fewer than two groups.}
#'   \item{`dynrqa_bad_grouping`}{The group changes within a block.}
#'   \item{`dynrqa_bad_input`}{Any other invalid argument, including an
#'     empty or repeated `measures`.}
#'   \item{`dynrqa_dependent_units`}{This warning reports that pairs share
#'     participants and that no interval or test is given.}
#'   \item{`dynrqa_no_interval`}{This warning reports how many of the
#'     bias-corrected intervals could not be computed.}
#' }
#'
#' @references
#' Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
#' rate: A practical and powerful approach to multiple testing. *Journal of
#' the Royal Statistical Society: Series B, 57*(1), 289-300.
#' \doi{10.1111/j.2517-6161.1995.tb02031.x}
#'
#' Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
#' application*. Cambridge University Press.
#' \doi{10.1017/CBO9780511802843}
#'
#' Efron, B. (1987). Better bootstrap confidence intervals. *Journal of the
#' American Statistical Association, 82*(397), 171-185.
#' \doi{10.1080/01621459.1987.10478410}
#'
#' Hedges, L. V. (1981). Distribution theory for Glass's estimator of effect
#' size and related estimators. *Journal of Educational Statistics, 6*(2),
#' 107-128. \doi{10.3102/10769986006002107}
#'
#' @seealso [group_measures()] for the mean of each group with its
#'   interval. [surrogate_rqa()] for tests within one unit.
#'
#' @examples
#' # Teams 1 to 100 are high achievers and 101 to 200 low: ten of each.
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
  interval <- match.arg(interval)
  iter <- .check_iter(iter)
  .check(iter >= 1L, "`iter` must be at least 1.")
  .check(
    is.numeric(ci) && length(ci) == 1L && ci > 0 && ci < 1,
    "`ci` must be a single number between 0 and 1."
  )
  units <- x$metrics
  .check_measures(measures, names(units))
  .check_group_column(group, units)
  block <- .block_choice(block, units)
  labels <- as.character(units[[group]])
  levels <- sort(unique(labels[!is.na(labels)]))
  .check(length(levels) >= 2L, "Comparison needs at least two groups.",
    class = "dynrqa_no_pairs"
  )

  blocks <- .unit_blocks(block, units)
  # units without a group enter no comparison
  .constant_group_within(labels[!is.na(labels)], blocks[!is.na(labels)])
  # Pairs that share a participant are dependent. Unless the caller names a
  # column whose blocks hold them together, the independent unit is unknown
  # and the comparison stays descriptive.
  explicit <- !block %in% c("auto", "actor", "none")
  dependent <- !explicit && .shared_participants(units, blocks, !is.na(labels))
  if (dependent) {
    .warn(
      paste0(
        "Pairs that share a participant are not independent, so the ",
        "p-values and intervals are NA. Name a unit column whose blocks ",
        "hold every pair of a participant, for example block = ",
        if ("team" %in% names(units)) "\"team\"" else "\"<column>\"",
        ", to test at the level of those blocks."
      ),
      "dynrqa_dependent_units"
    )
  }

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
      blocks[keep], iter, ci, interval,
      inference = !dependent
    )
    cbind(data.frame(measure = m, group_a = ab[1L], group_b = ab[2L]), res)
  }))
  table <- do.call(rbind, rows)
  tested <- table$permutations > 0L
  lost <- sum(tested & (
    (is.na(table$ci_lower) & !is.na(table$difference)) |
      (is.na(table$g_lower) & !is.na(table$g))
  ))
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
      block = block, inference = !dependent,
      kind = x$kind, call = match.call()
    ),
    class = "dynrqa_comparison"
  )
}

# `measures`: a nonempty set of distinct measure names that the result has.
.check_measures <- function(measures, available) {
  .check(
    is.character(measures) && length(measures) >= 1L && !anyNA(measures),
    "`measures` must name at least one measure."
  )
  .check(
    anyDuplicated(measures) == 0L,
    sprintf(
      "`measures` names %s more than once.",
      paste(sQuote(unique(measures[duplicated(measures)]), FALSE),
        collapse = ", "
      )
    )
  )
  unknown <- setdiff(measures, .rqa_measures)
  .check(
    length(unknown) == 0L,
    sprintf(
      "`measures` must be among %s. Not a measure: %s.",
      paste(.rqa_measures, collapse = ", "),
      paste(sQuote(unknown, FALSE), collapse = ", ")
    )
  )
  .check(
    all(measures %in% available),
    sprintf(
      "This result has no measure %s; recompute it with this version.",
      paste(sQuote(setdiff(measures, available), FALSE), collapse = ", ")
    ),
    class = "dynrqa_missing_column"
  )
}

# `group`: one unit column that is neither the unit label nor a measure.
.check_group_column <- function(group, units) {
  .check(
    is.character(group) && length(group) == 1L && !is.na(group),
    "`group` must be the name of one unit column."
  )
  .check(
    !group %in% c("unit", .rqa_measures),
    sprintf(
      "`group` names %s, which is not a grouping column.",
      sQuote(group, FALSE)
    )
  )
  .check(
    group %in% names(units),
    sprintf(paste0(
      "The units have no %s column. Pass `group =` to rqa() (or name a ",
      "unit column)."
    ), sQuote(group, FALSE)),
    class = "dynrqa_missing_column"
  )
}

# `block`: "auto", "actor", "none" or the name of a unit column whose values
# are the independent blocks.
.block_choice <- function(block, units) {
  keywords <- c("auto", "actor", "none")
  if (identical(block, keywords)) {
    return("auto")
  }
  .check(
    is.character(block) && length(block) == 1L && !is.na(block),
    "`block` must be \"auto\", \"actor\", \"none\" or one unit column."
  )
  if (block %in% keywords) {
    .check(
      block != "actor" || "actor" %in% names(units),
      "block = \"actor\" needs units with an `actor` column."
    )
    return(block)
  }
  .check(
    block %in% names(units) && !block %in% c("unit", .rqa_measures),
    sprintf(
      "`block` names %s, which is not a unit column.",
      sQuote(block, FALSE)
    ),
    class = "dynrqa_missing_column"
  )
  .check(
    !anyNA(units[[block]]),
    sprintf("The block column %s has missing values.", sQuote(block, FALSE))
  )
  block
}

# The resampling block of every unit.
.unit_blocks <- function(block, units) {
  repeated_actor <- "actor" %in% names(units) && anyDuplicated(units$actor) > 0L
  if (block == "actor" || (block == "auto" && repeated_actor)) {
    return(as.character(units$actor))
  }
  if (block %in% c("auto", "none")) {
    return(as.character(seq_len(nrow(units))))
  }
  as.character(units[[block]])
}

# TRUE when, among the units in `keep`, a participant of a pair (`x` or `y`)
# appears in more than one block, so that the blocks are not independent.
.shared_participants <- function(units, blocks, keep) {
  if (!all(c("x", "y") %in% names(units)) || !any(keep)) {
    return(FALSE)
  }
  who <- c(units$x[keep], units$y[keep])
  in_block <- c(blocks[keep], blocks[keep])
  any(tapply(in_block, who, \(b) length(unique(b))) > 1L)
}

.constant_group_within <- function(labels, blocks) {
  per_block <- tapply(labels, blocks, \(g) length(unique(g)))
  .check(all(per_block == 1L),
    paste0(
      "The group changes within a block, so the blocks cannot be ",
      "resampled. Use block = \"none\"."
    ),
    class = "dynrqa_bad_grouping"
  )
}

# One measure, one pair of groups. `in_a` marks group a; `blocks` are the
# resampling units (actors, single units or a named column). The interval
# and the test need two independent blocks per group; with `inference =
# FALSE`, or fewer blocks, only the estimates are given.
.compare_two <- function(v, in_a, blocks, iter, ci, interval = "percentile",
                         inference = TRUE) {
  na <- sum(in_a)
  nb <- sum(!in_a)
  block_of <- match(blocks, unique(blocks))
  # block ids follow first appearance, so this is group a of each block
  block_a <- in_a[!duplicated(block_of)]
  n_blocks_a <- if (inference) sum(block_a) else NA_integer_
  n_blocks_b <- if (inference) sum(!block_a) else NA_integer_
  if (na < 2L || nb < 2L) {
    return(data.frame(
      n_a = na, n_b = nb, n_blocks_a = n_blocks_a, n_blocks_b = n_blocks_b,
      mean_a = .mean_or_na(v[in_a]), mean_b = .mean_or_na(v[!in_a]),
      difference = NA_real_,
      ci_lower = NA_real_, ci_upper = NA_real_, g = NA_real_,
      g_lower = NA_real_, g_upper = NA_real_, effect_size = NA_real_,
      permutations = 0L, p = NA_real_
    ))
  }
  diff_of <- \(a) mean(v[a]) - mean(v[!a])
  observed <- diff_of(in_a)
  estimates <- data.frame(
    n_a = na, n_b = nb, n_blocks_a = n_blocks_a, n_blocks_b = n_blocks_b,
    mean_a = mean(v[in_a]), mean_b = mean(v[!in_a]), difference = observed
  )
  g <- .hedges_g(v[in_a], v[!in_a])
  if (!inference || sum(block_a) < 2L || sum(!block_a) < 2L) {
    return(cbind(estimates,
      ci_lower = NA_real_, ci_upper = NA_real_, g = g,
      g_lower = NA_real_, g_upper = NA_real_, effect_size = NA_real_,
      permutations = 0L, p = NA_real_
    ))
  }

  boot <- .boot_replicates(v, block_of, block_a, iter)
  if (interval == "bca") {
    rows_of <- split(seq_along(v), factor(block_of, levels = seq_along(block_a)))
    g_of <- \(rows) .hedges_g(v[rows][in_a[rows]], v[rows][!in_a[rows]])
    d_of <- \(rows) mean(v[rows][in_a[rows]]) - mean(v[rows][!in_a[rows]])
    diff_ci <- .bca_ci(
      boot[1L, ], observed, .jack_influence(d_of, rows_of, block_a), ci
    )
    g_ci <- .bca_ci(boot[2L, ], g, .jack_influence(g_of, rows_of, block_a), ci)
  } else {
    diff_ci <- .percentile_ci(boot[1L, ], ci)
    g_ci <- .percentile_ci(boot[2L, ], ci)
  }

  null <- vapply(.relabellings(block_a, iter),
                 \(set) diff_of(block_of %in% set), numeric(1))
  tol <- sqrt(.Machine$double.eps)
  null_sd <- if (length(null) > 1L) stats::sd(null) else NA_real_
  cbind(estimates,
    ci_lower = diff_ci[1L], ci_upper = diff_ci[2L],
    g = g, g_lower = g_ci[1L], g_upper = g_ci[2L],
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
  resampled <- if (!isTRUE(x$blocked)) {
    "units"
  } else if (x$block %in% c("auto", "actor")) {
    "actors resampled as blocks"
  } else {
    sprintf("blocks of %s resampled", x$block)
  }
  if (isFALSE(x$inference)) {
    cat(
      "Estimates only: pairs share participants, so p-values and CIs are NA.",
      "Name a block column to test.\n"
    )
  } else {
    cat(sprintf(
      "%d%% bootstrap CIs and permutation p (%s), BH-adjusted over all rows\n",
      round(100 * x$ci), resampled
    ))
  }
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
