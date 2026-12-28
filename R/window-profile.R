#' Diagonal recurrence profiles in sliding windows
#'
#' @description
#' A windowed diagonal recurrence profile describes how the coupling
#' between two sequences develops over time. The profile is computed
#' within windows that move along the two sequences, so that changes in
#' the strength of the coupling and in the lag at which it is strongest
#' become visible (Coco & Dale 2014; Coco et al. 2021).
#'
#' `window_profile()` computes the profile of every pair of sequences
#' within windows of `window` consecutive positions, moved forward by
#' `step` positions. The result provides the recurrence at each lag of
#' each window. Recurrence at lag \eqn{k} is the percentage of recurrent
#' points on diagonal \eqn{k} of the cross-recurrence plot of the window,
#' and positive lags represent `y` later than `x`.
#'
#' Pairs are formed as in [cross()]. For the profile of the whole
#' pair and a test of its peak, use [diagonal_profile()].
#'
#' @details
#' The profiles of successive windows describe change within a pair. A
#' window holds fewer points than the whole pair, so that the recurrence
#' at a single lag is less stable within a window. Lags beyond the length
#' of a window are omitted. When the two
#' sequences of a pair differ in length, the windows cover the positions
#' that both sequences have.
#'
#' @section Windows:
#' The windows follow the `windowdrp()` function of crqa. Let \eqn{w} be
#' `window`, \eqn{m} be `embed` and \eqn{\tau}{tau} be `delay`.
#'
#' Continuous series are normalized once, over the whole series, before
#' the windows are formed. A window is taken from the original series and
#' embedded afterwards, so that a window of \eqn{w} positions has
#' \eqn{w - (m - 1) \tau}{w - (m - 1) tau} points. `rescale` is applied
#' within each window. With `target_rr`, the radius is determined once for
#' the whole pair and used in every window.
#'
#' For a pair of \eqn{n} positions, the full windows start at position 1
#' and then at every `step` positions, and the last of them starts at or
#' before position \eqn{n - w - 1}. One further window runs from the
#' position after the last full window to position \eqn{n}. It has at
#' least 2 positions and at most one more than `step`. It is therefore
#' shorter than the full windows when `step` is small, and it can be
#' longer than them when `step` is large. It is omitted when it is too
#' short to embed. With `step` above `window`, the positions between two
#' full windows belong to no window. A pair shorter than \eqn{w + 2}
#' positions has no window.
#'
#' `windowdrp()` returns one number per window, the mean of the profile of
#' the window as a fraction. This number equals the mean of `recurrence`
#' over the lags of a window, divided by 100.
#'
#' @inheritParams diagonal_profile
#' @param target_rr For continuous data, an alternative to `radius`: a
#'   recurrence rate in percent. Each pair receives the smallest radius
#'   that reaches it in the plot of its whole series. The radius is not
#'   reported.
#' @param window Window length in positions of the original series; an
#'   integer of 2 or more. It has no default.
#' @param step Distance between the starts of the full windows; a positive
#'   integer. Default: a fifth of `window`, rounded down, and at least 1.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per pair, window
#'   and lag, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the pair.}
#'     \item{`team`, `group`}{character: present only when given. `group`
#'       is `NA` for a pair whose two sequences differ in group.}
#'     \item{`x`, `y`}{character: the labels of the two sequences.}
#'     \item{`window`}{integer: the number of the window within the pair.}
#'     \item{`start`, `end`}{integer: the first and the last position of
#'       the window in the original series.}
#'     \item{`lag`}{integer: the lag, up to `max_lag` on both sides or as
#'       far as the window reaches.}
#'     \item{`recurrence`}{numeric: the percentage of the points on that
#'       diagonal that are recurrent.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_window_too_long`}{This error is raised when no pair has
#'     a window. A warning of the same class names the pairs that are too
#'     short for a window when other pairs have one.}
#'   \item{`dynrqa_constant_series`}{This warning is given for a window
#'     whose distances are all zero or missing. Such a window cannot be
#'     rescaled, and its `recurrence` is `NA`.}
#' }
#' The other conditions are those of [cross()].
#'
#' @references
#' Coco, M. I., & Dale, R. (2014). Cross-recurrence quantification analysis
#' of categorical and continuous time series: An R package. *Frontiers in
#' Psychology, 5*, 510. \doi{10.3389/fpsyg.2014.00510}
#'
#' Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence
#' quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
#' \doi{10.32614/RJ-2021-062}
#'
#' @seealso [diagonal_profile()] for the profile of the whole pair and its
#'   test. [windowed()] for the RQA measures in sliding windows.
#'
#' @encoding UTF-8
#'
#' @examples
#' window_profile(mdeaths,
#'   y = fdeaths, target_rr = 10, normalize = "zscore",
#'   window = 24, step = 12, max_lag = 2
#' )
#' @export
window_profile <- function(data, y = NULL, actor = NULL, action = NULL,
                           value = NULL,
                           time = NULL, session = NULL, order = NULL,
                           group = NULL, team = NULL, time_threshold = 900,
                           type = c("auto", "categorical", "continuous"),
                           radius = NULL, target_rr = NULL,
                           embed = 1L, delay = 1L,
                           normalize = c("none", "unit", "zscore"),
                           rescale = c("none", "mean", "max"),
                           metric = c("euclidean", "maximum", "manhattan"),
                           window, step = NULL, max_lag = 10L,
                           digits = 2L, non_recurrent = NULL) {
  type <- match.arg(type)
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  .check(
    !missing(window) && .is_count(window, min = 2),
    "`window` must be a single integer >= 2."
  )
  window <- as.integer(window)
  step <- step %||% max(1L, window %/% 5L)
  .check(.is_count(step), "`step` must be a single integer >= 1.")
  step <- as.integer(step)
  .check(
    .is_count(max_lag, min = 0),
    "`max_lag` must be a single integer >= 0."
  )
  max_lag <- as.integer(max_lag)
  digits <- .check_digits(digits)
  set <- .pair_set(
    data, y, actor, action, time, session, order, group, team,
    time_threshold
  )
  settings <- .rqa_settings(
    .resolve_type(set$seqs, type), radius, embed,
    delay, normalize, rescale, metric, 2L, 2L, 0L, target_rr
  )
  set$seqs <- .non_recurrent(set$seqs, non_recurrent, settings$type)
  units <- set$pairs$units

  per_pair <- lapply(seq_len(nrow(units)), \(r) {
    ij <- c(set$pairs$i[r], set$pairs$j[r])
    rows <- .window_profile_pair(
      set$seqs[ij], set$labels[ij], settings, window, step, max_lag
    )
    if (is.null(rows)) {
      return(NULL)
    }
    cbind(units[r, , drop = FALSE], rows, row.names = NULL)
  })
  skipped <- vapply(per_pair, is.null, logical(1))
  .check(!all(skipped),
    sprintf(
      paste0(
        "No pair has a window: every pair is shorter than window + 2 = %d ",
        "or has no window long enough for embed = %d, delay = %d."
      ),
      window + 2L, settings$embed, settings$delay
    ),
    class = "dynrqa_window_too_long"
  )
  if (any(skipped)) {
    .warn(
      sprintf(
        "%d pair(s) shorter than window + 2 = %d have no window: %s.",
        sum(skipped), window + 2L,
        paste(utils::head(units$unit[skipped], 5L), collapse = ", ")
      ),
      "dynrqa_window_too_long"
    )
  }
  table <- do.call(rbind, per_pair[!skipped])
  if (anyNA(table$recurrence)) {
    .warn(
      sprintf(
        paste0(
          "Some windows have only zero or missing distances, where ",
          "rescale = \"%s\" is undefined: their recurrence is NA."
        ),
        settings$rescale
      ),
      "dynrqa_constant_series"
    )
  }
  .tag_table(.tidy_table(table, digits), "dynrqa_window_profile")
}

# First and last original position of every window of a pair of `n`
# positions, on crqa::windowdrp()'s grid: full windows start at
# seq(1, n - window - 1, step); a last, shorter window runs from the end of
# the last full one to n. NULL when n < window + 2 (no full window).
.window_grid <- function(n, window, step) {
  if (n < window + 2L) {
    return(NULL)
  }
  starts <- seq.int(1L, n - window - 1L, by = step)
  last <- starts[length(starts)] + window
  data.frame(
    start = c(starts, last),
    end = c(starts + window - 1L, n)
  )
}

# Profiles of every window of one pair: window, start, end, lag, recurrence.
.window_profile_pair <- function(seqs, labels, settings, window, step,
                                 max_lag) {
  # The whole pair, prepared once: checks the input and fixes the radius.
  whole <- .prepare_set(
    seqs, labels, settings$type, settings$embed, settings$delay,
    settings$normalize
  )
  radius <- .pair_settings(whole[[1L]], whole[[2L]], settings)$radius
  series <- Map(\(v, lab) {
    m <- .as_series_matrix(v)
    if (settings$type == "categorical") {
      return(m)
    }
    storage.mode(m) <- "double"
    .normalize_columns(m, settings$normalize, lab)
  }, seqs, labels)
  grid <- .window_grid(
    min(nrow(series[[1L]]), nrow(series[[2L]])), window, step
  )
  if (is.null(grid)) {
    return(NULL)
  }
  span <- (settings$embed - 1L) * settings$delay
  grid <- grid[grid$end - grid$start + 1L - span >= 1L, , drop = FALSE]
  do.call(rbind, lapply(seq_len(nrow(grid)), \(w) {
    idx <- seq.int(grid$start[w], grid$end[w])
    p <- .prepare_set(
      lapply(series, \(m) m[idx, , drop = FALSE]), labels, settings$type,
      settings$embed, settings$delay, "none"
    )
    s <- settings
    s$radius <- radius
    reach <- min(max_lag, p[[1L]]$n - 1L)
    lags <- seq.int(-reach, reach)
    # a window whose distances are all zero or missing cannot be rescaled:
    # its profile is NA, as in windowed()
    recurrence <- tryCatch(
      {
        s$scale <- .distance_scale(
          p[[1L]], p[[2L]], settings$rescale, settings$metric
        )
        .lag_rec(p[[1L]], p[[2L]], lags, s)
      },
      dynrqa_constant_series = \(e) rep(NA_real_, length(lags))
    )
    data.frame(
      window = w, start = grid$start[w], end = grid$end[w], lag = lags,
      recurrence = recurrence
    )
  }))
}
