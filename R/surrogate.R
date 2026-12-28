#' Surrogate tests for RQA measures
#'
#' @description
#' A surrogate test examines whether a recurrence measure reflects more
#' structure than a stated null hypothesis allows. Surrogate sequences
#' preserve selected properties of the data, such as the frequencies of
#' the states or the autocorrelation, and remove the remaining structure.
#' The measures of the surrogates represent the distribution expected
#' under the null hypothesis (Theiler et al. 1992; Schreiber & Schmitz
#' 2000; Marwan et al. 2007).
#'
#' `surrogate()` applies such a test to every measure of every unit of
#' a result. The surrogates of each unit are analysed with the settings of
#' the fit, and the observed measure is compared with the measures of up
#' to `iter` surrogates. The result provides the surrogate mean and
#' standard deviation of each measure, together with a p-value and its
#' adjustment for the number of units.
#'
#' The null hypothesis is determined by `method`. For confidence intervals
#' of the measures of a single plot, use [bootstrapped()].
#'
#' `surrogate_rqa()` is the same function under its full name.
#'
#' @details
#' One sequence of each unit is replaced by its surrogates. For a result
#' of [cross()] this is the second sequence, `y`, with every method,
#' and `x` remains as observed. The rows of a multidimensional or joint
#' unit are moved together, which preserves the relations between its
#' variables at each time point.
#'
#' When a sequence admits at most `iter` distinct shuffles or shifts, each
#' is used once and the test is exact. Otherwise `iter` surrogates are
#' drawn at random (Phipson & Smyth 2010). Markov and Fourier surrogates
#' are always drawn at random. The p-value is \eqn{(b + 1) / (m + 1)} for
#' \eqn{b} of \eqn{m} surrogates at least as extreme. In a two-sided test,
#' as extreme means as far from the mean of the surrogates. Surrogates in
#' which a measure is undefined do not enter the null distribution of that
#' measure.
#'
#' The radius of each unit is the radius of the fit, also when the fit
#' determined it with `target_rr`. For a joint result fitted with
#' `target_rr`, the radius of each variable is determined again for every
#' surrogate.
#'
#' @section Methods:
#' \describe{
#'   \item{`"shuffle"`}{The order of the sequence is permuted. This
#'     preserves the frequencies of the states or the values and removes
#'     every sequential dependency.}
#'   \item{`"markov"`}{For categorical data. The surrogate is a uniformly
#'     random sequence with the same transition counts, first state and
#'     last state as the data. This is the doublet-preserving shuffle
#'     (Altschul & Erickson 1985; Kandel et al. 1996). It is drawn with the
#'     algorithm of Wilson (1996), as in uShuffle (Jiang et al. 2008). Under
#'     a first-order Markov chain all such sequences are equally likely, so
#'     that the test is exact. A measure that differs from these surrogates
#'     indicates structure beyond first-order dependence. A missing
#'     position ends a run. Runs are shuffled separately, and missing
#'     positions stay in place.}
#'   \item{`"shift"`}{For results of [cross()]. `y` is circularly
#'     shifted against `x`. This preserves both sequences and breaks their
#'     alignment.}
#'   \item{`"fourier"`}{The phases of the Fourier transform are rotated by
#'     random angles (Theiler et al. 1992). This preserves the power
#'     spectrum, and with it the linear autocorrelation. The values become
#'     Gaussian-like. The null hypothesis is a linear Gaussian process.}
#'   \item{`"aaft"`}{The amplitude-adjusted Fourier transform (Theiler et
#'     al. 1992). It preserves the values and approximates the power
#'     spectrum. The null hypothesis is a linear Gaussian process observed
#'     through a monotonic measurement function.}
#'   \item{`"iaaft"`}{The iterated amplitude-adjusted Fourier transform
#'     (Schreiber & Schmitz 1996). It alternates between restoring the
#'     power spectrum and restoring the values until the spectrum stops
#'     improving. It preserves the values and matches the spectrum more
#'     closely than the method before.}
#' }
#'
#' The three Fourier methods apply to continuous data. They require the
#' replaced sequence to be one variable of at least four values without a
#' missing value, and are therefore unavailable for multidimensional and
#' joint results. They treat the series as periodic, so that a large
#' mismatch between its two ends adds spurious high-frequency power
#' (Schreiber & Schmitz 2000).
#'
#' @section Interpretation:
#' A small p-value indicates that a measure differs from what the
#' surrogates produce. Its meaning depends on the properties that the
#' surrogates preserve, and it does not identify the kind of structure
#' that is present. Consider one sequence compared with itself, without
#' embedding and with a Theiler window of 0 or 1. At a fixed radius its
#' recurrence rate depends on its states or values and is unaffected by
#' their order. `RR` therefore stays constant under the shuffle and under
#' the two amplitude-adjusted methods, which preserve the values. The
#' line measures, such as `DET` and `LAM`, carry the test in this case.
#'
#' @param x A result of [rqa()], [cross()], [md()] or
#'   [joint()]. For the methods: a `dynrqa_surrogate` result.
#' @param method The surrogate: `"shuffle"` (default), `"markov"`,
#'   `"shift"`, `"fourier"`, `"aaft"` or `"iaaft"`. See *Methods*.
#' @param iter Maximum number of surrogates; a positive integer. Default
#'   199.
#' @param alternative `"two.sided"` (default), `"greater"` or `"less"`.
#'   With `"greater"`, the test asks whether the observed measure lies
#'   above the surrogates.
#' @param seed Optional. Seed for the surrogates; a single number. The
#'   random number state of the caller is restored afterwards.
#' @param object A `dynrqa_surrogate` result.
#' @param measures For `summary()`: the measures to keep. Default `NULL`,
#'   all thirteen.
#' @param measure For `plot()`: the measure to draw. Default `"DET"`.
#' @param type For `plot()`: the view. `"null"` (default) draws the
#'   surrogate values of one measure with the observed value marked.
#'   `"measures"` draws all thirteen measures of one unit, each as its
#'   observed value in standard deviations of its surrogates (`z`), with
#'   the p-value beside it.
#' @param unit For `plot()`: the unit to draw, given as a label from the
#'   `unit` column or as its row number. Default: the first.
#' @param digits Number of decimals shown. Default 2. p-values are shown
#'   unrounded.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_surrogate`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   unit and measure, with the unit columns of the result and
#'   \describe{
#'     \item{`measure`}{character: one of the thirteen measures of
#'       [rqa()].}
#'     \item{`observed`}{numeric: its value in the fit.}
#'     \item{`surrogate_mean`, `surrogate_sd`}{numeric: the mean and the
#'       standard deviation of the measure over the surrogates.}
#'     \item{`z`}{numeric: the observed value minus the surrogate mean,
#'       divided by the surrogate standard deviation. It is `NA` when the
#'       surrogates do not vary.}
#'     \item{`surrogates`}{integer: the number of surrogates in which the
#'       measure is defined.}
#'     \item{`p`}{numeric: the p-value. It is `NA` when the observed
#'       measure is undefined or no surrogate defines it.}
#'     \item{`p_adjusted`}{numeric: `p` adjusted over the units, within
#'       each measure, by the method of Benjamini and Hochberg (1995).}
#'   }
#'
#'   `print()` returns `x` invisibly. `plot()` draws the null distribution
#'   of one measure for one unit and marks the observed value, or with
#'   `type = "measures"` every measure of one unit against its surrogates.
#'   In that view the shaded band covers 1.96 standard deviations on each
#'   side of the surrogate mean and a filled point has a p-value below
#'   .05; the p-values are those adjusted over the units when the result
#'   has more than one. The band is a reading aid: the p-value is counted
#'   from the surrogates and does not assume a normal null. `plot()`
#'   returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_surrogate`}{The method does not fit the result.
#'     This covers the shift without a cross-recurrence result, the Markov
#'     method on continuous data, a Fourier method on data it does not
#'     apply to, and a constant sequence.}
#'   \item{`dynrqa_too_short`}{A sequence has a single position.}
#'   \item{`dynrqa_bad_input`}{Any other invalid argument.}
#'   \item{`dynrqa_no_converge`}{This warning reports how many surrogates
#'     of the iterated method reached the iteration limit before their
#'     spectrum stopped improving.}
#' }
#'
#' @references
#' Altschul, S. F., & Erickson, B. W. (1985). Significance of nucleotide
#' sequence alignments: A method for random sequence permutation that
#' preserves dinucleotide and codon usage. *Molecular Biology and Evolution,
#' 2*(6), 526-538. \doi{10.1093/oxfordjournals.molbev.a040370}
#'
#' Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
#' rate: A practical and powerful approach to multiple testing. *Journal of
#' the Royal Statistical Society: Series B, 57*(1), 289-300.
#' \doi{10.1111/j.2517-6161.1995.tb02031.x}
#'
#' Jiang, M., Anderson, J., Gillespie, J., & Mayne, M. (2008). uShuffle: A
#' useful tool for shuffling biological sequences while preserving the
#' k-let counts. *BMC Bioinformatics, 9*, 192.
#' \doi{10.1186/1471-2105-9-192}
#'
#' Kandel, D., Matias, Y., Unger, R., & Winkler, P. (1996). Shuffling
#' biological sequences. *Discrete Applied Mathematics, 71*(1-3), 171-185.
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
#' zero: Calculating exact p-values when permutations are randomly drawn.
#' *Statistical Applications in Genetics and Molecular Biology, 9*(1), 39.
#' \doi{10.2202/1544-6115.1585}
#'
#' Schreiber, T., & Schmitz, A. (1996). Improved surrogate data for
#' nonlinearity tests. *Physical Review Letters, 77*(4), 635-638.
#' \doi{10.1103/PhysRevLett.77.635}
#'
#' Schreiber, T., & Schmitz, A. (2000). Surrogate time series. *Physica D:
#' Nonlinear Phenomena, 142*(3-4), 346-382.
#' \doi{10.1016/S0167-2789(00)00043-9}
#'
#' Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
#' (1992). Testing for nonlinearity in time series: The method of surrogate
#' data. *Physica D, 58*(1-4), 77-94. \doi{10.1016/0167-2789(92)90102-S}
#'
#' Wilson, D. B. (1996). Generating random spanning trees more quickly than
#' the cover time. In *Proceedings of the 28th Annual ACM Symposium on
#' Theory of Computing* (pp. 296-303). \doi{10.1145/237814.237880}
#'
#' @seealso [surrogate_draws()] for the measures of every surrogate.
#'   [bootstrapped()] for confidence intervals of the measures of
#'   one plot. [compared()] for differences between groups.
#'   [diagonal_profile()] and [sync_network()], which test lagged
#'   recurrence against shifted surrogates.
#'
#' @examples
#' students <- subset(group_regulation_long, Group <= 2)
#' fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
#' null <- surrogate(fit, method = "markov", iter = 99, seed = 1)
#' null
#' plot(null, measure = "DET", unit = "3")
#' @export
surrogate <- function(x,
                          method = c(
                            "shuffle", "markov", "shift", "fourier", "aaft",
                            "iaaft"
                          ),
                          iter = 199L,
                          alternative = c("two.sided", "greater", "less"),
                          seed = NULL) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross() or md()."
  )
  method <- match.arg(method)
  alternative <- match.arg(alternative)
  iter <- .check_iter(iter)
  .check(iter >= 1L, "`iter` must be at least 1.")
  .check(method != "shift" || x$kind == "cross",
    "method = \"shift\" needs a cross() result: it shifts y against x.",
    class = "dynrqa_bad_surrogate"
  )
  .check(method != "markov" || x$settings$type == "categorical",
    "method = \"markov\" needs categorical data.",
    class = "dynrqa_bad_surrogate"
  )

  spectral <- method %in% c("fourier", "aaft", "iaaft")
  .check(!spectral || x$settings$type == "continuous",
    sprintf("method = \"%s\" needs continuous data.", method),
    class = "dynrqa_bad_surrogate"
  )
  rows <- .with_seed(seed, lapply(seq_along(x$raw), \(u) {
    r <- x$raw[[u]]
    target <- if (is.null(r$y)) r$x else r$y
    variants <- .surrogate_sequences(target, method, iter)
    null <- do.call(rbind, lapply(variants, \(v) {
      rr <- r
      if (is.null(r$y)) rr$x <- v else rr$y <- v
      pp <- .prepare_pairs(list(rr), x$settings)[[1L]]
      s <- x$settings
      s$scale <- .distance_scale(pp$px, pp$py, s$rescale, s$metric)
      s$radius <- x$settings$radii[u]
      .rqa_core(pp$px, pp$py, s)$metrics
    }))
    observed <- unlist(x$metrics[u, .rqa_measures])
    stats <- do.call(rbind, lapply(.rqa_measures, \(m) {
      .surrogate_stats(observed[[m]], null[, m], alternative)
    }))
    list(
      table = cbind(x$units[u, , drop = FALSE],
        measure = .rqa_measures,
        stats, row.names = NULL
      ),
      null = null
    )
  }))
  table <- do.call(rbind, lapply(rows, `[[`, "table"))
  table$p_adjusted <- stats::ave(table$p, table$measure,
    FUN = \(p) stats::p.adjust(p, "BH")
  )
  rownames(table) <- NULL
  structure(
    list(
      tests = table, method = method, iter = iter, alternative = alternative,
      kind = x$kind, settings = x$settings,
      nulls = stats::setNames(lapply(rows, `[[`, "null"), x$metrics$unit),
      call = match.call()
    ),
    class = "dynrqa_surrogate"
  )
}

#' @rdname surrogate
#' @export
surrogate_rqa <- surrogate

# Surrogate versions of one sequence (vector or matrix with time in rows).
.surrogate_sequences <- function(v, method, iter) {
  n <- NROW(v)
  if (method %in% c("fourier", "aaft", "iaaft")) {
    .check(NCOL(v) == 1L && is.numeric(v) && !anyNA(v) && n >= 4L,
      sprintf(paste0(
        "method = \"%s\" needs one numeric variable of at least four ",
        "values without NA."
      ), method),
      class = "dynrqa_bad_surrogate"
    )
    v <- as.numeric(v)
    .check(stats::var(v) > 0, "A constant sequence has no surrogate.",
      class = "dynrqa_bad_surrogate"
    )
    out <- lapply(seq_len(iter), \(b) {
      switch(method,
        fourier = .rotate_phases(v, .random_phases(n)),
        aaft = .aaft_surrogate(v, stats::rnorm(n), .random_phases(n)),
        iaaft = .iaaft_surrogate(v, v[sample.int(n)])
      )
    })
    stuck <- sum(vapply(out, \(s) isFALSE(attr(s, "converged")), logical(1)))
    if (stuck > 0L) {
      .warn(
        sprintf(
          "%d of %d IAAFT surrogates reached the iteration limit.",
          stuck, iter
        ),
        "dynrqa_no_converge"
      )
    }
    return(lapply(out, as.numeric))
  }
  take <- \(idx) if (is.matrix(v)) v[idx, , drop = FALSE] else v[idx]
  if (method == "markov") {
    return(lapply(seq_len(iter), \(b) .markov_surrogate(v)))
  }
  idx <- if (method == "shuffle") {
    .surrogate_index(n, iter, max_lag = 0L, method = "shuffle")
  } else {
    shifts <- seq_len(n - 1L)
    s <- if (length(shifts) <= iter) {
      shifts
    } else {
      shifts[sample.int(length(shifts), iter)]
    }
    (outer(s, seq_len(n) - 1L, "+") %% n) + 1L
  }
  .check(!is.null(idx) && nrow(idx) >= 1L,
    "A sequence of length 1 has no surrogate.",
    class = "dynrqa_too_short"
  )
  lapply(seq_len(nrow(idx)), \(b) take(idx[b, ]))
}

# First-order Markov surrogate of a categorical sequence (vector, or matrix
# whose rows are joint states): a uniformly random sequence with exactly the
# same transition counts, first and last state as the original (doublet-
# preserving shuffle; Altschul & Erickson 1985, Kandel et al. 1996). Under a
# first-order chain every such sequence is equally likely, so the test is
# exact. A missing position ends a run: each run between NAs is shuffled on
# its own and NA positions stay in place.
.markov_surrogate <- function(v) {
  key <- if (is.matrix(v)) {
    # codes, not pasted text: no character in a value can merge two rows
    k <- do.call(paste, c(
      lapply(seq_len(ncol(v)), \(j) match(v[, j], unique(v[, j]))), sep = "-"
    ))
    k[rowSums(is.na(v)) > 0L] <- NA_character_
    k
  } else {
    as.character(v)
  }
  states <- unique(key[!is.na(key)])
  ids <- match(key, states)
  runs <- rle(!is.na(ids))
  run_end <- cumsum(runs$lengths)
  run_start <- run_end - runs$lengths + 1L
  observed_runs <- which(runs$values)
  new_ids <- ids
  shuffled <- lapply(observed_runs, \(r) {
    pos <- run_start[r]:run_end[r]
    list(pos = pos, ids = .doublet_shuffle(ids[pos]))
  })
  new_ids[unlist(lapply(shuffled, `[[`, "pos"))] <-
    unlist(lapply(shuffled, `[[`, "ids"))
  if (is.matrix(v)) {
    out <- v
    rows_of_state <- match(states, key)
    keep <- !is.na(new_ids)
    out[keep, ] <- v[rows_of_state[new_ids[keep]], , drop = FALSE]
    out
  } else {
    out <- v
    out[!is.na(new_ids)] <- states[new_ids[!is.na(new_ids)]]
    out
  }
}

# Uniform random sequence with the same bigram counts, first and last state
# as the integer sequence `ids` (Kandel et al. 1996): draw a random tree of
# last exits leading to the last state, put each state's other exits in
# random order, then walk the resulting Eulerian path from the first state.
# The tree is drawn with Wilson's (1996) loop-erased random walk, as in
# uShuffle (Jiang et al. 2008), so the draw needs no rejection and works for
# strongly persistent sequences.
.doublet_shuffle <- function(ids) {
  n <- length(ids)
  if (n <= 2L) {
    return(ids)
  }
  first <- ids[1L]
  last <- ids[n]
  k <- max(ids)
  exits <- split(ids[-1L], factor(ids[-n], levels = seq_len(k)))
  others <- setdiff(which(lengths(exits) > 0L), last)
  tree <- .last_exit_tree(exits, others, last)
  order_out <- lapply(seq_len(k), \(s) {
    e <- exits[[s]]
    if (length(e) == 0L) {
      return(integer(0))
    }
    if (s %in% others) {
      tail_edge <- tree[match(s, others)]
      rest <- e[-match(tail_edge, e)]
      c(rest[sample.int(length(rest))], tail_edge)
    } else {
      e[sample.int(length(e))]
    }
  })
  walk <- Reduce(\(state, i) {
    cur <- state$cur
    nxt <- order_out[[cur]][state$used[cur] + 1L]
    state$used[cur] <- state$used[cur] + 1L
    state$cur <- nxt
    state
  }, seq_len(n - 1L), list(cur = first, used = integer(k)), accumulate = TRUE)
  vapply(walk, `[[`, integer(1), "cur")
}

# Random arborescence towards `last` over the transition multigraph, drawn
# with probability proportional to the product of edge multiplicities
# (Wilson 1996). Returns, for each state in `others`, the state its last
# exit leads to. Wilson's algorithm is a random walk with a random stopping
# time, so it is sequential by nature: the walk is a bounded `repeat` loop,
# the one justified exception to the no-loop rule in this file.
.last_exit_tree <- function(exits, others, last, max_steps = 1e7) {
  state <- list(
    in_tree = seq_along(exits) == last,
    nxt = integer(length(exits)), steps = 0
  )
  state <- Reduce(\(st, v) {
    u <- v
    repeat {
      if (st$in_tree[u]) break
      e <- exits[[u]]
      st$nxt[u] <- e[sample.int(length(e), 1L)]
      u <- st$nxt[u]
      st$steps <- st$steps + 1
      .check(st$steps <= max_steps,
        "No transition-preserving surrogate was found within the step limit.",
        class = "dynrqa_bad_surrogate"
      )
    }
    u <- v
    repeat {
      if (st$in_tree[u]) break
      st$in_tree[u] <- TRUE
      u <- st$nxt[u]
    }
    st
  }, others, state)
  state$nxt[others]
}

.surrogate_stats <- function(observed, null, alternative) {
  null <- null[!is.na(null)]
  m <- length(null)
  if (is.na(observed) || m == 0L) {
    return(data.frame(
      observed = observed, surrogate_mean = NA_real_,
      surrogate_sd = NA_real_, z = NA_real_,
      surrogates = m, p = NA_real_
    ))
  }
  centre <- mean(null)
  spread <- if (m > 1L) stats::sd(null) else NA_real_
  tol <- sqrt(.Machine$double.eps)
  b <- switch(alternative,
    greater = sum(null >= observed - tol),
    less = sum(null <= observed + tol),
    two.sided = sum(abs(null - centre) >= abs(observed - centre) - tol)
  )
  data.frame(
    observed = observed, surrogate_mean = centre, surrogate_sd = spread,
    z = if (isTRUE(spread > 0)) (observed - centre) / spread else NA_real_,
    surrogates = m, p = (b + 1) / (m + 1)
  )
}

#' @rdname surrogate
#' @export
print.dynrqa_surrogate <- function(x, digits = 2L, ...) {
  .print_result(x, digits)
}

#' @rdname surrogate
#' @export
summary.dynrqa_surrogate <- function(object, measures = NULL, digits = 2L,
                                     ...) {
  tests <- object$tests
  if (!is.null(measures)) {
    lapply(measures, .check_measure)
    tests <- tests[tests$measure %in% measures, , drop = FALSE]
  }
  .tidy_table(tests, digits)
}

#' @rdname surrogate
#' @export
plot.dynrqa_surrogate <- function(x, measure = "DET", unit = NULL,
                                  type = c("null", "measures"),
                                  digits = 2L, ...) {
  type <- match.arg(type)
  digits <- .check_digits(digits)
  u <- .match_unit(names(x$nulls), unit)
  label <- names(x$nulls)[u]
  if (type == "measures") {
    .plot_null_measures(
      x$tests[x$tests$unit == label, , drop = FALSE], x$nulls[[u]],
      main = sprintf("%s against %s surrogates", label, x$method),
      adjusted = length(x$nulls) > 1L
    )
    return(invisible(NULL))
  }
  .check_measure(measure)
  row <- x$tests[x$tests$unit == label & x$tests$measure == measure, ,
    drop = FALSE
  ]
  .plot_null(x$nulls[[u]][, measure], row$observed,
    main = sprintf("%s of %s against %s surrogates", measure, label, x$method),
    xlab = measure, p = row$p, digits = digits
  )
  invisible(NULL)
}

#' Measures of every surrogate of a surrogate test
#'
#' @description
#' A surrogate test compares an observed measure with its distribution
#' over surrogate sequences (Theiler et al. 1992; Schreiber & Schmitz
#' 2000). `summary()` of a [surrogate()] result condenses that
#' distribution into a mean, a standard deviation and a p-value.
#' `surrogate_draws()` returns the distribution itself: the value of each
#' measure in each surrogate, with full precision, next to the observed
#' value.
#'
#' @param x A result of [surrogate()].
#' @param unit Optional. Unit labels from the `unit` column of `summary()`,
#'   or row numbers. Default `NULL`, every unit.
#' @param measure Optional. Names of measures of [rqa()], such as `"DET"`.
#'   Default `NULL`, all thirteen.
#' @param digits The number of decimals shown when the table is printed.
#'   The values are stored unrounded. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit, measure
#'   and surrogate, in the order of the units, of the measures and of the
#'   surrogates, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the unit.}
#'     \item{`measure`}{character: the name of the measure.}
#'     \item{`draw`}{integer: the number of the surrogate, from 1.}
#'     \item{`value`}{numeric: the measure in that surrogate. It is `NA`
#'       when the measure is undefined in the surrogate; such a surrogate
#'       does not enter the null distribution of the measure.}
#'     \item{`observed`}{numeric: the measure in the fit.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_not_surrogate`}{`x` is not a result of
#'     [surrogate()].}
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#'   \item{`dynrqa_unknown_measure`}{A measure is not one of the measures
#'     of the result.}
#' }
#'
#' @references
#' Schreiber, T., & Schmitz, A. (2000). Surrogate time series. *Physica D:
#' Nonlinear Phenomena, 142*(3-4), 346-382.
#' \doi{10.1016/S0167-2789(00)00043-9}
#'
#' Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
#' (1992). Testing for nonlinearity in time series: The method of surrogate
#' data. *Physica D, 58*(1-4), 77-94. \doi{10.1016/0167-2789(92)90102-S}
#'
#' @seealso [surrogate()] for the test.
#'
#' @examples
#' students <- subset(group_regulation_long, Group <= 2)
#' fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
#' null <- surrogate(fit, method = "markov", iter = 19, seed = 1)
#' surrogate_draws(null, measure = "DET")
#' surrogate_draws(null, unit = "3", measure = c("DET", "LAM"), digits = 3)
#' @export
surrogate_draws <- function(x, unit = NULL, measure = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_surrogate"),
    "`x` must be a result of surrogate().",
    class = "dynrqa_not_surrogate"
  )
  digits <- .check_digits(digits)
  units <- names(x$nulls)
  idx <- if (is.null(unit)) {
    seq_along(units)
  } else {
    vapply(unit, \(u) .match_unit(units, u), integer(1))
  }
  available <- colnames(x$nulls[[1L]])
  measure <- measure %||% available
  .check(
    is.character(measure) && length(measure) >= 1L &&
      all(measure %in% available),
    sprintf(
      "`measure` must be among %s.", paste(available, collapse = ", ")
    ),
    class = "dynrqa_unknown_measure"
  )
  rows <- lapply(idx, \(i) {
    null <- x$nulls[[i]][, measure, drop = FALSE]
    draws <- nrow(null)
    tests <- x$tests[x$tests$unit == units[i], , drop = FALSE]
    data.frame(
      unit = units[i],
      measure = rep(measure, each = draws),
      draw = rep(seq_len(draws), times = length(measure)),
      value = as.vector(null),
      observed = rep(tests$observed[match(measure, tests$measure)],
        each = draws
      ),
      stringsAsFactors = FALSE
    )
  })
  empty <- data.frame(
    unit = character(0), measure = character(0), draw = integer(0),
    value = numeric(0), observed = numeric(0), stringsAsFactors = FALSE
  )
  tab <- if (length(rows) > 0L) do.call(rbind, rows) else empty
  rownames(tab) <- NULL
  attr(tab, "digits") <- digits
  class(tab) <- c("dynrqa_table", "data.frame")
  tab
}

# ---- Fourier-based surrogates of a continuous series -------------------------
# The discrete Fourier transform of n real values has floor((n - 1) / 2)
# free phases: frequency 0 (the mean) and, for even n, the Nyquist frequency
# are real and stay as they are.

# One uniform random angle for each free phase.
.random_phases <- function(n) {
  stats::runif((n - 1L) %/% 2L, 0, 2 * pi)
}

# Rotate the free phases of `v` by `phi`, mirrored so the result is real.
# The amplitudes, and so the power spectrum, are unchanged.
.rotate_phases <- function(v, phi) {
  n <- length(v)
  k <- seq_along(phi)
  f <- stats::fft(v)
  f[k + 1L] <- f[k + 1L] * exp(1i * phi)
  f[n - k + 1L] <- Conj(f[k + 1L])
  Re(stats::fft(f, inverse = TRUE)) / n
}

# Values of `sorted_from` arranged in the rank order of `like`.
.match_ranks <- function(sorted_from, like) {
  sort(sorted_from)[rank(like, ties.method = "first")]
}

# Theiler et al. (1992): Gaussian values `gauss` put in the rank order of
# `v`, phase-randomised, and the original values put back in the rank order
# of the result.
.aaft_surrogate <- function(v, gauss, phi) {
  .match_ranks(v, .rotate_phases(.match_ranks(gauss, v), phi))
}

# Schreiber & Schmitz (1996) from the shuffle `start`: give the current
# series the amplitudes of `v`, then put the values of `v` back in its rank
# order. Stops when the root-mean-square error of the squared amplitudes
# changes by no more than atol + rtol * its previous value (the rule of
# nolitsa.surrogates.iaaft), or after `max_iter` rounds; `converged` says
# which. Each round needs the result of the one before, so the rounds are a
# bounded loop: the justified exception to the no-loop rule here.
.iaaft_surrogate <- function(v, start, max_iter = 1000L, atol = 1e-8,
                             rtol = 1e-10) {
  n <- length(v)
  half <- seq_len(n %/% 2L + 1L)
  amp <- Mod(stats::fft(v))
  current <- start
  previous <- -1
  converged <- FALSE
  for (round in seq_len(max_iter)) {
    f <- stats::fft(current)
    size <- Mod(f)
    # a frequency the current series does not contain has no phase to keep:
    # phase zero there (exactly zero is the case that has no direction)
    direction <- ifelse(size == 0, 1 + 0i, f / size)
    spectral <- Re(stats::fft(amp * direction, inverse = TRUE)) / n
    current <- .match_ranks(v, spectral)
    error <- sqrt(mean((amp[half]^2 - Mod(stats::fft(current))[half]^2)^2))
    .check(is.finite(error),
      "The values are too large for the IAAFT spectrum: rescale the series.",
      class = "dynrqa_bad_surrogate"
    )
    if (abs(error - previous) <= atol + rtol * abs(previous)) {
      converged <- TRUE
      break
    }
    previous <- error
  }
  structure(current, converged = converged)
}
