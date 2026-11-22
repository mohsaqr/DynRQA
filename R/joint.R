#' Joint recurrence quantification analysis
#'
#' @description
#' Joint recurrence quantification analysis describes the times at which
#' several variables recur together. Each variable has its own recurrence
#' plot, and the joint recurrence plot marks the pairs of time points that
#' are recurrent in every one of them (Romano et al. 2004; Marwan et al.
#' 2007). Each variable keeps its own radius or its own target recurrence
#' rate, so that variables on different scales contribute on equal terms.
#'
#' `joint_rqa()` computes the measures of [rqa()] for the joint recurrence
#' plot of several variables observed at the same time points. The result
#' provides these measures for each unit, together with the radius of each
#' variable for continuous data.
#'
#' For one radius applied to the distance across all variables, use
#' [md_rqa()]. For categorical data the two analyses coincide, because a
#' joint recurrence is then a repeat of the whole vector of states.
#'
#' @details
#' The variables are taken from one of four sources: two sequences given
#' as `data` and `y`, the members of each team, two or more `action`
#' columns, or a matrix or data frame with variables in columns and time
#' in rows. The variables of a unit are required to have the same length,
#' and they enter in full. Each variable is normalized, embedded and
#' rescaled separately.
#'
#' @inheritParams cross_rqa
#' @param data Variables observed at the same time points: a matrix or data
#'   frame with variables in columns and time in rows, a long log read with
#'   several `action` columns or with `team`, or the first of two sequences
#'   when `y` is given.
#' @param team Optional. Name of the column identifying teams. It is
#'   constant within an actor and requires `actor`. The members of a team
#'   are its variables.
#' @param y Optional. A second sequence of the same length as `data`. The
#'   two sequences form the two variables of the joint plot. `action`,
#'   `value` and `team` are then left as `NULL`.
#' @param group Optional. With several `action` columns, each sequence is
#'   divided into one sequence per group value, as in [rqa()]. With `team`,
#'   one column that is constant within a sequence, and teams are not
#'   divided.
#' @param radius For continuous data: one radius for every variable, or
#'   one per variable, recycled over the variables; numbers of 0 or more.
#' @param target_rr For continuous data, an alternative to `radius`: a
#'   recurrence rate in percent that the plot of each variable reaches
#'   separately, as Romano et al. (2004) fix the recurrence rate of each
#'   subsystem. The recurrence rate of the joint plot is at most that of
#'   any one variable.
#'
#' @return A `dynrqa` object. See [rqa()] for its methods. `summary()` has
#'   one row per unit, with the columns of [rqa()] and
#'   \describe{
#'     \item{`members`}{character: the variables of the unit, joined with
#'       commas.}
#'     \item{`n`}{integer: the number of points of the analysed series.}
#'     \item{`radii`}{character: the radius of each variable, to four
#'       significant digits, joined with commas. Present only for
#'       continuous data.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_not_multivariate`}{The input has a single variable.}
#'   \item{`dynrqa_unequal_lengths`}{The two sequences, or the members of
#'     a team, differ in length.}
#' }
#' The other conditions are those of [rqa()].
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004). Multivariate
#' recurrence plots. *Physics Letters A, 330*(3-4), 214-223.
#' \doi{10.1016/j.physleta.2004.07.066}
#'
#' @seealso [md_rqa()] for one radius across the variables. [cross_rqa()]
#'   for the cross-recurrence of two sequences. [rqa()] for the measures
#'   and the methods.
#'
#' @examples
#' # Four stock indices: each recurs within its own 5 percent of distances.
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
