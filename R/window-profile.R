#' Diagonal Recurrence Profiles in Sliding Windows
#'
#' `window_profile()` computes the diagonal recurrence profile of every pair
#' of sequences inside windows of `window` consecutive positions, moved
#' forward by `step` positions. It shows how the coordination of two
#' sequences, and the lag at which it is strongest, change over time (Coco &
#' Dale 2014; Coco et al. 2021). Recurrence at lag `k` is the percentage of
#' recurrent cells on diagonal `k` of the window's cross-recurrence plot, as
#' in [diagonal_profile()]: positive lags are `y` later than `x`.
#'
#' The windows are those of `crqa::windowdrp()`:
#' - Continuous series are normalised once, over the whole series, before
#'   they are cut.
#' - A window is `window` positions of the original series, and is embedded
#'   after it is cut. With `embed = 1` a window has `window` points;
#'   otherwise `window - (embed - 1) * delay`.
#' - For a pair of `n` positions the windows start at `1`, `1 + step`, ...
#'   up to `n - window - 1`. One more window, shorter than the others, runs
#'   from the end of the last one to position `n`. It is left out when it is
#'   too short to embed.
#' - `rescale` is applied inside each window.
#'
#' With `target_rr` the radius is found once for the whole pair and used in
#' every window. Lags that a window is too short for are not returned. When
#' the two sequences of a pair differ in length, the windows cover the
#' positions that both have. A pair shorter than `window + 2` positions has
#' no window; it is reported in a `dynrqa_window_too_long` warning.
#'
#' `crqa::windowdrp()` returns one number per window: the mean of the
#' window's profile, as a fraction. That is the mean of `recurrence` over
#' the lags of a window, divided by 100.
#'
#' @inheritParams diagonal_profile
#' @param window Window length in positions of the original series.
#' @param step Distance between window starts (default `window %/% 5`, at
#'   least 1).
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per pair,
#'   window and lag: the pair columns (`unit`, `team` when given, `x`, `y`),
#'   `window` (its number), `start` and `end` (first and last position of
#'   the window in the original series), `lag` and `recurrence` (percent of
#'   the cells on that diagonal that recur).
#'
#'   Raises `dynrqa_window_too_long` when every pair is shorter than
#'   `window + 2` positions.
#'
#' @references
#' Coco, M. I., & Dale, R. (2014). Cross-recurrence quantification analysis
#' of categorical and continuous time series: an R package. *Frontiers in
#' Psychology, 5*, 510.
#'
#' Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence quantification
#' analysis with crqa. *The R Journal, 13*(1), 145-163.
#'
#' @seealso [diagonal_profile()], [lag_recurrence()], [window_rqa()]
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
                           digits = 2L) {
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
  .tidy_table(table, digits)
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
    # its profile is NA, as in window_rqa()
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
