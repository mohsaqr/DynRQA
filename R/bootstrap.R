#' Bootstrap confidence intervals for the measures of one recurrence plot
#'
#' @description
#' A bootstrap of the line structures describes the stability of the line
#' measures of a single recurrence plot. The method resamples the lines of
#' the plot and recomputes the measures from each resample (Schinkel et
#' al. 2009; first proposed by Marwan et al. 2008). Marwan (2011) names
#' this resampling of line structures as one way to obtain confidence
#' intervals and advises against deriving them by shuffling the data.
#'
#' `bootstrapped()` applies the method to each unit of a result. The plot
#' is reduced to two lists, the lengths of its diagonal lines and the
#' lengths of its vertical lines, in which single recurrent points count
#' as lines of length 1. Each list is drawn again with replacement, with
#' as many lines as it holds. The result provides the observed value of
#' each measure, together with the percentile interval of `iter`
#' resamples.
#'
#' For a test against a null hypothesis, use [surrogate()].
#'
#' `bootstrap_rqa()` is the same function under its full name.
#'
#' @details
#' The intervals describe the stability of a measure given the lines of
#' the plot. A line is treated as one independent observation. In the plot
#' of one series against itself, every diagonal line appears twice, once
#' in each triangle, and neighbouring lines are dependent. The intervals
#' are therefore a lower bound on the uncertainty, as in the reference.
#' They do not include the uncertainty of the embedding or of the radius.
#'
#' The entropies are plug-in estimates. They are biased downwards in a
#' resample, because a resample holds at most the lengths of the plot.
#' Their intervals are correspondingly low and are offered with that
#' caveat.
#'
#' @section Available measures:
#' The method applies to measures that are a function of a list of line
#' lengths. These are `DET`, `L` and `ENTR` from the diagonal list, and
#' `LAM`, `TT` and `VENTR` from the vertical list. `RR` is not a property
#' of the lines. `maxL`, `maxV` and `DIV` are extremes. The bootstrap is
#' not consistent for extremes (Bickel & Freedman 1981), and a resample
#' cannot exceed the observed value. These four measures are unavailable.
#'
#' @section The line of identity:
#' Without a Theiler window, which is the default of [rqa()], the plot of
#' a series against itself keeps its main diagonal as one diagonal line of
#' the length of the series. A resample contains that line zero, one, two
#' or more times, and each copy adds the whole series length to `DET` and
#' `L`. Their intervals then largely reflect how often that one line was
#' drawn. The reference program requires a Theiler window, and a fit with
#' a window of 1 or more is recommended before bootstrapping.
#' `bootstrapped()` uses the fit as it is and gives a warning.
#' Cross-recurrence plots have no line of identity and are unaffected.
#'
#' @section Agreement with the reference program:
#' The measures are recomputed as in rqaci, the reference program of
#' Schinkel et al. (2009). The share measures divide by the points of the
#' resample. `DET` is the number of points on drawn diagonal lines that
#' reach the minimum length, divided by the number of points on all drawn
#' diagonal lines. `LAM` is the same for the vertical list. `L` and `TT`
#' are the mean length of the drawn lines that reach the minimum. The
#' minimum line lengths and the Theiler window are those of the fit.
#'
#' Two conventions differ from rqaci. The percentile rule is that of the
#' `boot.ci()` function of the boot package (Davison & Hinkley 1997),
#' which is used throughout this package, whereas rqaci uses the `prctile`
#' function of MATLAB. The two bounds differ by less than the gap between
#' two neighbouring resampled values. A resample in which a measure is
#' undefined is omitted here, and `resamples` reports the number that
#' remain, whereas rqaci keeps it and returns no upper bound.
#'
#' @param x A result of [rqa()], [cross()], [md()] or
#'   [joint()].
#'   For `plot()`: the table that `bootstrapped()` returned.
#' @param measures Names of the measures to bootstrap, each given once,
#'   from `"DET"`, `"L"`, `"ENTR"`, `"LAM"`, `"TT"` and `"VENTR"`. Default
#'   `DET`, `L`, `LAM` and `TT`, the four of Schinkel et al. (2009).
#' @param iter Number of bootstrap resamples; a positive integer. Default
#'   1000.
#' @param ci Confidence level of the intervals; between 0 and 1. Default
#'   0.95.
#' @param seed Optional. Seed for the resamples; a single number. The
#'   random number state of the caller is restored afterwards.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and
#'   measure, with the unit columns of the result and
#'   \describe{
#'     \item{`measure`}{character: the measure.}
#'     \item{`observed`}{numeric: its value in the fit. `DET` and `LAM` are
#'       percentages, as in `summary()`.}
#'     \item{`lower`, `upper`}{numeric: the bounds of the percentile
#'       interval at level `ci`. They are `NA` when no resample defines the
#'       measure, as for a plot without recurrent points.}
#'     \item{`resamples`}{integer: the number of resamples in which the
#'       measure was defined. A resample without a line that reaches the
#'       minimum length has no `L`, `TT` or entropy and is left out.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_measure`}{`measures` names a measure that is not a
#'     function of the line lengths, or names one twice.}
#'   \item{`dynrqa_bad_input`}{Any other invalid argument.}
#'   \item{`dynrqa_line_of_identity`}{This warning is given when the
#'     result was fitted without a Theiler window and is not a
#'     cross-recurrence result.}
#' }
#'
#' @references
#' Bickel, P. J., & Freedman, D. A. (1981). Some asymptotic theory for the
#' bootstrap. *The Annals of Statistics, 9*(6), 1196-1217.
#' \doi{10.1214/aos/1176345637}
#'
#' Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
#' application*. Cambridge University Press.
#' \doi{10.1017/CBO9780511802843}
#'
#' Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
#' based data analysis. *International Journal of Bifurcation and Chaos,
#' 21*(4), 1003-1017. \doi{10.1142/S0218127411029008}
#'
#' Marwan, N., Schinkel, S., & Kurths, J. (2008). Significance for a
#' recurrence based transition analysis. *Proceedings of the International
#' Symposium on Nonlinear Theory and its Applications (NOLTA2008)*,
#' Budapest, 412-415.
#'
#' Schinkel, S., Marwan, N., Dimigen, O., & Kurths, J. (2009). Confidence
#' bounds of recurrence-based complexity measures. *Physics Letters A,
#' 373*(26), 2245-2250.\cr \doi{10.1016/j.physleta.2009.04.045}
#'
#' @seealso [line_lengths()] for the lists that are resampled.
#'   [surrogate()] for a test against surrogate data. [compared()]
#'   for groups of units.
#'
#' @examples
#' sun <- rqa(sunspot.year,
#'   target_rr = 5, normalize = "zscore", theiler = 1
#' )
#' bootstrapped(sun, iter = 200, seed = 1)
#' bootstrapped(sun, measures = c("ENTR", "VENTR"), iter = 200, seed = 1)
#' @export
bootstrapped <- function(x, measures = c("DET", "L", "LAM", "TT"),
                          iter = 1000L, ci = 0.95, seed = NULL,
                          digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross(), md() or joint()."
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
  .tag_table(
    .tidy_table(cbind(shown, do.call(rbind, rows)), digits),
    "dynrqa_bootstrap"
  )
}

#' @rdname bootstrapped
#' @export
bootstrap_rqa <- bootstrapped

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
