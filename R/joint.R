#' Joint Recurrence Quantification Analysis
#'
#' `joint_rqa()` analyses several variables observed at the same time points
#' through their joint recurrence plot (Romano et al. 2004): two times recur
#' jointly when every variable recurs there in its own recurrence plot.
#' Unlike [md_rqa()], which thresholds one distance across all variables,
#' each variable keeps its own radius (or its own target recurrence rate), so
#' variables on different scales enter on equal terms.
#'
#' The variables come from the same sources as in [md_rqa()]: two sequences
#' (`data` and `y`), team members (`team`), two or more `action` columns, or
#' a matrix with variables in columns. All variables must have the same
#' length; nothing is cut. For categorical data a joint recurrence is a
#' repeat of the whole state vector, the same as [md_rqa()].
#'
#' @inheritParams cross_rqa
#' @param data Variables observed at the same time points: a matrix or data
#'   frame with variables in columns and time in rows, or a long log read
#'   with several `action` columns or with `team`.
#' @param team Column name of a team identifier (constant within an actor).
#'   The members of a team are its variables.
#' @param y A second sequence of the same length as `data`. The two
#'   sequences become the two variables of the joint plot. Give `data` and
#'   `y` directly, without `action`, `value` or `team`.
#' @param group With several `action` columns: as in [rqa()], each sequence
#'   is split into one piece per group value. With `team`: one column that
#'   is constant within a sequence; teams are not split.
#' @param radius Continuous data: one radius, or one per variable (recycled).
#' @param target_rr Continuous data, instead of `radius`: a recurrence rate
#'   in percent that each variable's own plot reaches (Romano et al. 2004
#'   fix the recurrence rate of each subsystem).
#'
#' @return A `dynrqa` object; see [rqa()] for its methods. `summary()` has one
#'   row per unit with `members`, `n` and, for continuous data, `radii` (the
#'   radius of each variable).
#'
#' @references
#' Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004). Multivariate
#' recurrence plots. *Physics Letters A, 330*(3-4), 214-223.
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329.
#'
#' @seealso [md_rqa()], [cross_rqa()]
#'
#' @examples
#' # DAX and FTSE: each index recurs within its own 5% of distances
#' markets <- joint_rqa(EuStockMarkets, target_rr = 5, normalize = "zscore")
#' summary(markets)
#' plot(markets)
#' @export
joint_rqa <- function(data, y = NULL, actor = NULL, action = NULL, value = NULL,
                      time = NULL, session = NULL, order = NULL, group = NULL,
                      team = NULL, time_threshold = 900,
                      type = c("auto", "categorical", "continuous"),
                      radius = NULL, target_rr = NULL, embed = 1L, delay = 1L,
                      normalize = c("none", "unit", "zscore"),
                      rescale = c("none", "mean", "max"),
                      metric = c("euclidean", "maximum", "manhattan"),
                      min_diag = 2L, min_vert = 2L, theiler = 0L) {
  type <- match.arg(type)
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  set <- .joint_set(
    data, y, actor, action, time, session, order, group,
    team, time_threshold
  )
  type <- .resolve_type(set$seqs, type)
  if (type == "continuous" && !is.null(radius)) {
    .check(
      is.numeric(radius) && length(radius) >= 1L &&
        all(is.finite(radius)) && all(radius >= 0),
      "`radius` must be one number >= 0 or one per variable."
    )
  }
  settings <- .rqa_settings(
    type, if (is.null(radius)) NULL else radius[1L], embed, delay,
    normalize, rescale, metric, min_diag, min_vert, theiler, target_rr
  )
  settings$joint <- TRUE
  settings$joint_radius <- radius
  settings$joint_target <- target_rr
  settings$target_rr <- NULL
  raw <- Map(
    \(s, lab) list(x = s, y = NULL, labels = lab),
    set$seqs, set$units$unit
  )
  fit <- .new_dynrqa(raw, set$units, settings,
    kind = "joint",
    call = match.call()
  )
  if (type == "continuous") {
    radii <- vapply(fit$pairs, \(pp) {
      paste(format(signif(pp$px$radii, 4)), collapse = ", ")
    }, character(1))
    at <- match("n", names(fit$metrics))
    fit$metrics <- cbind(fit$metrics[seq_len(at)],
      radii = radii,
      fit$metrics[-seq_len(at)]
    )
  }
  fit
}

# Variables of each unit as one matrix (time in rows), like md_rqa().
.joint_set <- function(data, y, actor, action, time, session, order, group,
                       team, time_threshold) {
  if (!is.null(y)) {
    .check(
      is.null(action) && is.null(team),
      paste(
        "With `y`, `data` and `y` are the two sequences:",
        "drop `action`, `value` and `team`."
      )
    )
    sx <- .resolve_sequences(data)$seqs
    sy <- .resolve_sequences(y)$seqs
    .check(
      length(sx) == 1L && length(sy) == 1L,
      "With `y`, `data` and `y` must each be one sequence."
    )
    .check(NROW(sx[[1L]]) == NROW(sy[[1L]]),
      sprintf(
        "`data` and `y` have different lengths (%d and %d).",
        NROW(sx[[1L]]), NROW(sy[[1L]])
      ),
      class = "dynrqa_unequal_lengths"
    )
    m <- cbind(x = sx[[1L]], y = sy[[1L]])
    return(list(seqs = list(m), units = data.frame(
      unit = "x & y", members = "x, y", stringsAsFactors = FALSE
    )))
  }
  .check(!is.null(team) || length(action) >= 2L || is.null(action),
    paste0(
      "joint_rqa() needs several variables: `y`, `team`, two or more ",
      "`action` columns, or a matrix with variables in columns."
    ),
    class = "dynrqa_not_multivariate"
  )
  input <- .resolve_sequences(data,
    actor = actor, action = action, time = time, session = session,
    order = order, group = group, team = team,
    time_threshold = time_threshold, wide_as = "variables",
    split_group = is.null(team)
  )
  if (!is.null(team)) {
    .team_matrices(input)
  } else {
    .variable_matrices(input, action)
  }
}

# A joint series: each variable prepared on its own, with its own distance
# scale and radius (fixed, or chosen for the target recurrence rate).
.prepare_joint <- function(m, label, settings) {
  m <- .as_series_matrix(m)
  k <- ncol(m)
  radii <- if (is.null(settings$joint_radius)) {
    rep(NA_real_, k)
  } else {
    rep_len(settings$joint_radius, k)
  }
  parts <- lapply(seq_len(k), \(v) {
    p <- .prepare_set(
      list(m[, v]), paste0(label, " variable ", v),
      settings$type, settings$embed, settings$delay,
      settings$normalize
    )[[1L]]
    p$metric <- settings$metric
    if (p$kind == "categorical") {
      p$scale <- 1
      p$radius <- 0
      return(p)
    }
    p$scale <- .distance_scale(p, p, settings$rescale, settings$metric)
    p$radius <- if (is.null(settings$joint_target)) {
      radii[v]
    } else {
      d <- .all_distances(p, p, list(
        theiler = settings$theiler,
        metric = settings$metric,
        scale = p$scale
      ))
      .radius_for_rr(d, p$n * p$n, settings$joint_target)
    }
    p
  })
  list(
    kind = "joint", parts = parts, n = parts[[1L]]$n,
    radii = vapply(parts, `[[`, numeric(1), "radius")
  )
}
