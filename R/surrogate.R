#' Surrogate Tests for RQA Measures
#'
#' `surrogate_rqa()` asks, for every unit of a [rqa()], [cross_rqa()] or
#' [md_rqa()] result, whether each measure differs from what sequences
#' without the tested structure would give. Each surrogate keeps part of the
#' data and destroys the rest; the measures of `iter` surrogates form the
#' null distribution (Theiler et al. 1992; Marwan et al. 2007, sec. 3.5).
#'
#' - `"shuffle"`: the order of the sequence (for cross results, of `y`) is
#'   permuted. Keeps the state frequencies, destroys every sequential
#'   dependency. For categorical auto-RQA, `RR` cannot change.
#' - `"markov"`: categorical only. A uniformly random sequence with exactly
#'   the same transition counts, first and last state (doublet-preserving
#'   shuffle; Altschul & Erickson 1985, Kandel et al. 1996). Under a
#'   first-order Markov chain all such sequences are equally likely, so the
#'   test is exact, and a measure that differs from these surrogates
#'   reflects structure beyond first-order dependence. A missing position
#'   ends a run; runs are shuffled separately and NAs stay in place.
#' - `"shift"`: cross results only. `y` is circularly shifted against `x`.
#'   Keeps both sequences intact and breaks their alignment.
#' - `"fourier"`: continuous data, one variable. The phases of the Fourier
#'   transform are rotated by random angles (Theiler et al. 1992). Keeps the
#'   power spectrum, and with it the linear autocorrelation, exactly; the
#'   values themselves become Gaussian-like. Null hypothesis: a linear
#'   Gaussian process.
#' - `"aaft"`: amplitude-adjusted Fourier transform (Theiler et al. 1992).
#'   Keeps the values exactly and the power spectrum approximately. Null
#'   hypothesis: a linear Gaussian process seen through a monotonic
#'   measurement function.
#' - `"iaaft"`: iterated amplitude-adjusted Fourier transform (Schreiber &
#'   Schmitz 1996). Alternates between restoring the power spectrum and
#'   restoring the values until the spectrum stops improving, so it keeps
#'   the values exactly and the spectrum more closely than `"aaft"`. A
#'   warning (`dynrqa_no_converge`) reports surrogates that reached the
#'   iteration limit first.
#'
#' Without embedding, the recurrence rate of a continuous series at a fixed
#' radius depends only on its values, so `RR` cannot change under
#' `"shuffle"`, `"aaft"` or `"iaaft"`, which keep the values exactly; read
#' the line measures (`DET`, `LAM`) there.
#'
#' The three Fourier methods need a sequence without missing values. They
#' treat the series as periodic, so a large mismatch between its two ends
#' adds spurious high-frequency power (Schreiber & Schmitz 2000).
#'
#' When a sequence admits at most `iter` distinct shuffles or shifts, each is
#' used once and the test is exact; otherwise `iter` distinct ones are drawn
#' (Phipson & Smyth 2010). Markov surrogates are always drawn at random.
#' The p-value is (b + 1) / (m + 1) for b of m surrogates at least as
#' extreme; surrogates for which a measure is undefined (`NA`) are left out
#' of that measure's null, and `surrogates` reports the m used.
#'
#' @param x For `surrogate_rqa()`: a `dynrqa` result. For the methods: a
#'   `dynrqa_surrogate` result.
#' @param method `"shuffle"`, `"markov"`, `"shift"`, `"fourier"`, `"aaft"`
#'   or `"iaaft"` (see Details).
#' @param iter Maximum number of surrogates (default 199).
#' @param alternative `"two.sided"` (default), `"greater"` (observed above the
#'   surrogates) or `"less"`.
#' @param seed Optional seed; the caller's random state is restored.
#' @param object A `dynrqa_surrogate` result.
#' @param measures For `summary()`: measures to keep (default: all).
#' @param measure For `plot()`: the measure to draw (default `"DET"`).
#' @param unit For `plot()`: the unit (label or row number). Default: the
#'   first.
#' @param digits Decimals shown (default 2). p-values are never rounded.
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_surrogate`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per unit and measure: the unit columns, `measure`, `observed`,
#'     `surrogate_mean`, `surrogate_sd`, `z` (`(observed - mean) / sd`, `NA`
#'     when the surrogates do not vary), `surrogates`, `p` and `p_adjusted`
#'     (Benjamini-Hochberg over units, within each measure).
#'   - `print()` returns `x` invisibly. `plot()` draws the null distribution
#'     of one measure for one unit with the observed value marked, and
#'     returns `NULL` invisibly.
#'
#' @references
#' Altschul, S. F., & Erickson, B. W. (1985). Significance of nucleotide
#' sequence alignments: A method for random sequence permutation that
#' preserves dinucleotide and codon usage. *Molecular Biology and Evolution,
#' 2*(6), 526-538.
#'
#' Jiang, M., Anderson, J., Gillespie, J., & Mayne, M. (2008). uShuffle: A
#' useful tool for shuffling biological sequences while preserving the
#' k-let counts. *BMC Bioinformatics, 9*, 192.
#'
#' Kandel, D., Matias, Y., Unger, R., & Winkler, P. (1996). Shuffling
#' biological sequences. *Discrete Applied Mathematics, 71*(1-3), 171-185.
#'
#' Wilson, D. B. (1996). Generating random spanning trees more quickly than
#' the cover time. In *Proceedings of the 28th Annual ACM Symposium on
#' Theory of Computing* (pp. 296-303).
#'
#' Theiler, J., Eubank, S., Longtin, A., Galdrikian, B., & Farmer, J. D.
#' (1992). Testing for nonlinearity in time series: The method of surrogate
#' data. *Physica D, 58*(1-4), 77-94.
#'
#' Schreiber, T., & Schmitz, A. (1996). Improved surrogate data for
#' nonlinearity tests. *Physical Review Letters, 77*(4), 635-638.
#'
#' Schreiber, T., & Schmitz, A. (2000). Surrogate time series. *Physica D,
#' 142*(3-4), 346-382.
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329.
#'
#' Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
#' zero: Calculating exact p-values when permutations are randomly drawn.
#' *Statistical Applications in Genetics and Molecular Biology, 9*(1), 39.
#'
#' @seealso [rqa()], [compare_rqa()]
#'
#' @examples
#' students <- subset(group_regulation_long, Group <= 2)
#' fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
#' null <- surrogate_rqa(fit, method = "markov", iter = 99, seed = 1)
#' null
#' plot(null, measure = "DET", unit = "3")
#' @export
surrogate_rqa <- function(x,
                          method = c(
                            "shuffle", "markov", "shift", "fourier", "aaft",
                            "iaaft"
                          ),
                          iter = 199L,
                          alternative = c("two.sided", "greater", "less"),
                          seed = NULL) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa() or md_rqa()."
  )
  method <- match.arg(method)
  alternative <- match.arg(alternative)
  iter <- .check_iter(iter)
  .check(iter >= 1L, "`iter` must be at least 1.")
  .check(method != "shift" || x$kind == "cross",
    "method = \"shift\" needs a cross_rqa() result: it shifts y against x.",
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

#' @rdname surrogate_rqa
#' @export
print.dynrqa_surrogate <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    "Surrogate tests (%s, up to %d surrogates, %s) of %s, %s\n",
    x$method, x$iter, x$alternative, .kind_label(x$kind), x$settings$type
  ))
  cat("p adjusted with Benjamini-Hochberg over units within each measure\n")
  .print_preview(.tidy_table(x$tests, digits), digits, "summary()")
  invisible(x)
}

#' @rdname surrogate_rqa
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

#' @rdname surrogate_rqa
#' @export
plot.dynrqa_surrogate <- function(x, measure = "DET", unit = NULL,
                                  digits = 2L, ...) {
  .check_measure(measure)
  digits <- .check_digits(digits)
  u <- .match_unit(names(x$nulls), unit)
  label <- names(x$nulls)[u]
  row <- x$tests[x$tests$unit == label & x$tests$measure == measure, ,
    drop = FALSE
  ]
  .plot_null(x$nulls[[u]][, measure], row$observed,
    main = sprintf("%s of %s against %s surrogates", measure, label, x$method),
    xlab = measure, p = row$p, digits = digits
  )
  invisible(NULL)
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
