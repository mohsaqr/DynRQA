#' Bootstrap Confidence Intervals for the Measures of One Recurrence Plot
#'
#' `bootstrap_rqa()` gives each line-based RQA measure of each unit a
#' confidence interval by resampling the line structures of its recurrence
#' plot, the method of Schinkel et al. (2009), first proposed by Marwan et
#' al. (2008). The plot is reduced to two lists: the lengths of all its
#' diagonal lines and the lengths of all its vertical lines, lines of length
#' 1 (single recurrent points) included. Each list is drawn again with
#' replacement, as many lines as it holds, and the measures are recomputed
#' from the drawn lines; the interval is the percentile interval of `iter`
#' such resamples. Marwan (2011, sec. 3.8) names this resampling of line
#' structures as one way to obtain confidence intervals and advises against
#' deriving them by shuffling the data.
#'
#' The measures are recomputed as Schinkel's reference program `rqaci` does.
#' The share measures divide by the points of the resample, not of the plot:
#' `DET` is the points on drawn diagonal lines of at least `min_diag`
#' divided by the points on all drawn diagonal lines, and `LAM` the same for
#' the vertical list and `min_vert`. `L` and `TT` are the mean length of the
#' drawn lines that reach the minimum. The minimum line lengths and the
#' Theiler window are those of the fit. Two things differ from `rqaci`. The
#' percentile rule is the one used elsewhere in this package (see the
#' return value) and not MATLAB's `prctile`; the two bounds differ by less
#' than the gap between two neighbouring resampled values. And a resample in
#' which a measure is undefined is left out and counted in `resamples`,
#' where `rqaci` keeps it and returns no upper bound.
#'
#' What the intervals do and do not say. A line is treated as one
#' independent observation. In the plot of one series against itself every
#' diagonal line appears twice (once in each triangle), and neighbouring
#' lines are dependent, so the intervals are a lower bound on the
#' uncertainty, as in the reference. They describe the stability of a
#' measure given the lines of this plot; they do not carry the uncertainty
#' of the embedding or of the radius.
#'
#' The line of identity. With `theiler = 0`, the default of [rqa()], the
#' plot of a series against itself keeps its main diagonal, which is one
#' diagonal line as long as the series. A resample holds that line zero,
#' one, two or more times, and each copy adds the whole series length to
#' `DET` and `L`, so their intervals then mostly reflect how often that one
#' line was drawn. Fit with `theiler = 1` (or more) before bootstrapping,
#' as the reference program requires; `bootstrap_rqa()` uses the fit as it
#' is and warns (class `dynrqa_line_of_identity`). Cross-recurrence plots
#' have no line of identity and are not affected.
#'
#' Which measures. Only measures that are a function of a line-length list
#' can be resampled this way: `DET`, `L`, `ENTR` (diagonal list) and `LAM`,
#' `TT`, `VENTR` (vertical list). The entropies are plug-in estimates, which
#' are biased downwards in a resample (a resample holds at most the lengths
#' of the plot), so their intervals sit low and are offered with that
#' caveat. `RR` is not a property of the lines; `maxL`, `maxV` and `DIV`
#' are extremes, for which the bootstrap is not consistent (Bickel &
#' Freedman 1981) and a resample can never exceed the observed value.
#' These are not available.
#'
#' @param x A result of [rqa()], [cross_rqa()], [md_rqa()] or [joint_rqa()].
#' @param measures Measures to bootstrap, from `"DET"`, `"L"`, `"ENTR"`,
#'   `"LAM"`, `"TT"` and `"VENTR"` (default `DET`, `L`, `LAM`, `TT`, the
#'   four of Schinkel et al. 2009).
#' @param iter Number of bootstrap resamples (default 1000).
#' @param ci Confidence level of the intervals (default 0.95).
#' @param seed Optional seed; the caller's random state is restored.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per unit and
#'   measure: the unit columns, `measure`, `observed` (the value of the
#'   fit), `lower` and `upper` (the bounds of the percentile interval at
#'   level `ci`, computed as `boot::boot.ci(type = "perc")` does; Davison &
#'   Hinkley 1997) and `resamples` (the number of resamples in which the
#'   measure was defined; a resample without a line that reaches the minimum
#'   length has no `L`, `TT` or entropy and is left out). The bounds are
#'   `NA` when no resample defines the measure, as for a plot without
#'   recurrent points. `DET` and `LAM` are percentages, as in `summary()`.
#'
#' @references
#' Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
#' bounds of recurrence-based complexity measures. *Physics Letters A,
#' 373*(26), 2245-2250. \doi{10.1016/j.physleta.2009.04.045}
#'
#' Marwan, N., Schinkel, S., & Kurths, J. (2008). Significance for a
#' recurrence based transition analysis. *Proceedings of the International
#' Symposium on Nonlinear Theory and its Applications (NOLTA2008)*,
#' Budapest, 412-415.
#'
#' Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
#' based data analysis. *International Journal of Bifurcation and Chaos,
#' 21*(4), 1003-1017. \doi{10.1142/S0218127411029008}
#'
#' Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
#' application*. Cambridge University Press.
#'
#' Bickel, P. J., & Freedman, D. A. (1981). Some asymptotic theory for the
#' bootstrap. *The Annals of Statistics, 9*(6), 1196-1217.
#' \doi{10.1214/aos/1176345637}
#'
#' @seealso [rqa()], [line_lengths()] for the lists that are resampled,
#'   [surrogate_rqa()] for a test against surrogate data, [compare_rqa()]
#'   for differences between groups of units.
#'
#' @examples
#' sun <- rqa(sunspot.year,
#'   target_rr = 5, normalize = "zscore", theiler = 1
#' )
#' bootstrap_rqa(sun, iter = 200, seed = 1)
#' bootstrap_rqa(sun, measures = c("ENTR", "VENTR"), iter = 200, seed = 1)
#' @export
bootstrap_rqa <- function(x, measures = c("DET", "L", "LAM", "TT"),
                          iter = 1000L, ci = 0.95, seed = NULL,
                          digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa(), md_rqa() or joint_rqa()."
  )
  .check(
    is.character(measures) && length(measures) >= 1L &&
      !anyNA(measures) && all(measures %in% names(.boot_measures)) &&
      anyDuplicated(measures) == 0L,
    sprintf(
      paste(
        "`measures` must be distinct names from %s: the measures that are",
        "a function of the line lengths."
      ),
      paste(names(.boot_measures), collapse = ", ")
    ),
    class = "dynrqa_bad_measure"
  )
  iter <- .check_iter(iter)
  .check(iter >= 1L, "`iter` must be at least 1.")
  .check(
    is.numeric(ci) && length(ci) == 1L && !is.na(ci) && ci > 0 && ci < 1,
    "`ci` must be a single number between 0 and 1."
  )
  digits <- .check_digits(digits)
  s <- x$settings
  if (x$kind != "cross" && s$theiler == 0L) {
    .warn(
      paste(
        "The fit has theiler = 0, so the line of identity is one diagonal",
        "line as long as the series and dominates the resampled DET and L.",
        "Fit with theiler = 1 before bootstrapping."
      ),
      class = "dynrqa_line_of_identity"
    )
  }
  units <- x$units
  rows <- .with_seed(seed, lapply(seq_len(nrow(units)), \(u) {
    # by position within the units, so a missing or repeated label is safe
    of_unit <- x$lines[
      match(x$lines$unit, units$unit, incomparables = NULL) == u, ,
      drop = FALSE
    ]
    stats <- .boot_unit_stats(of_unit, s$min_diag, s$min_vert, iter)
    bounds <- vapply(measures, \(m) {
      t <- stats[, .boot_measures[[m]]]
      c(.percentile_ci(t, ci), sum(!is.na(t)))
    }, numeric(3))
    data.frame(
      measure = measures,
      observed = as.numeric(unlist(x$metrics[u, measures], use.names = FALSE)),
      lower = bounds[1L, ],
      upper = bounds[2L, ],
      resamples = as.integer(bounds[3L, ]),
      stringsAsFactors = FALSE
    )
  }))
  shown <- units[rep(seq_len(nrow(units)), each = length(measures)), ,
    drop = FALSE
  ]
  .tidy_table(cbind(shown, do.call(rbind, rows)), digits)
}

# Measures that are a function of one line-length list, and the column of
# .boot_unit_stats() that holds each.
.boot_measures <- c(
  DET = "diag_share", L = "diag_mean", ENTR = "diag_entropy",
  LAM = "vert_share", TT = "vert_mean", VENTR = "vert_entropy"
)

# Bootstrap replicates of one plot: an iter x 6 matrix. `lines` is the
# unit's part of the fit's line table (type, length, count; every run from
# length 1). The diagonal list is drawn first, then the vertical list.
.boot_unit_stats <- function(lines, min_diag, min_vert, iter) {
  diagonal <- lines[lines$type == "diagonal", , drop = FALSE]
  vertical <- lines[lines$type == "vertical", , drop = FALSE]
  d <- .line_stats(
    diagonal$length, .resample_counts(diagonal$count, iter), min_diag
  )
  v <- .line_stats(
    vertical$length, .resample_counts(vertical$count, iter), min_vert
  )
  out <- cbind(d, v)
  colnames(out) <- unname(.boot_measures)
  out
}

# `iter` resamples of a list of lines given as counts per distinct length.
# Drawing sum(count) lines with replacement from the list and counting each
# length is one multinomial draw, so the list is never materialised.
# Returns a lengths x iter matrix of counts.
.resample_counts <- function(count, iter) {
  if (length(count) == 0L) {
    return(matrix(0L, nrow = 0L, ncol = iter))
  }
  stats::rmultinom(iter, sum(count), count)
}

# Share, mean and entropy of line lists as in Schinkel's rqaci: `counts` is
# a lengths x resamples matrix, the number of lines of each length `len`.
# share  = 100 * points on lines >= min_len / points on all lines
# mean   = mean length of the lines >= min_len
# entropy = Shannon entropy (natural log) of the lengths >= min_len
# Undefined quantities (no point, or no line that reaches min_len) are NA.
.line_stats <- function(len, counts, min_len) {
  keep <- len >= min_len
  points <- colSums(counts * len)
  kept <- counts[keep, , drop = FALSE]
  n_kept <- colSums(kept)
  on_lines <- colSums(kept * len[keep])
  has_points <- points > 0
  has_lines <- n_kept > 0
  # a column without a kept line is divided by 1 and set to NA below
  p <- sweep(kept, 2L, pmax(n_kept, 1), `/`)
  plogp <- p * log(p)
  # counts are whole numbers, so the comparison with zero is exact
  plogp[kept == 0L] <- 0
  share <- 100 * on_lines / pmax(points, 1)
  share[!has_points] <- NA_real_
  mean_len <- on_lines / pmax(n_kept, 1)
  mean_len[!has_lines] <- NA_real_
  entropy <- -colSums(plogp)
  entropy[!has_lines] <- NA_real_
  cbind(share = share, mean = mean_len, entropy = entropy)
}
