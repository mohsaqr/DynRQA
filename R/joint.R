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
#' `joint()` computes the measures of [rqa()] for the joint recurrence
#' plot of several variables observed at the same time points. The result
#' provides these measures for each unit, together with the radius of each
#' variable for continuous data.
#'
#' For one radius applied to the distance across all variables, use
#' [md()]. For categorical data the two analyses coincide, because a
#' joint recurrence is then a repeat of the whole vector of states.
#'
#' `joint_rqa()` is the same function under its full name.
#'
#' @details
#' The variables are taken from one of four sources: two sequences given
#' as `data` and `y`, the members of each team, two or more `action`
#' columns, or a matrix or data frame with variables in columns and time
#' in rows. The variables of a unit are required to have the same length,
#' and they enter in full. Each variable is normalized, embedded and
#' rescaled separately.
#'
#' With `y`, each of `data` and `y` is read as [cross()] reads it: a
#' vector is one variable, and a matrix or data frame with several rows
#' has its variables in columns and time in rows. Every column of both
#' sides is a variable of the joint plot. A side with one variable is
#' labelled `x` or `y`; the columns of a side with several are labelled
#' `x_<name>` or `y_<name>`, with the column name or else the column
#' number. [joint_radii()] lists the radius of each variable.
#'
#' @inheritParams cross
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
#'   one per variable in the order of the columns; numbers of 0 or more.
#'   A vector of any other length is an error, in every unit. For
#'   categorical data recurrence is exact matching: `NULL` or a single 0.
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
#'   \item{`dynrqa_bad_radius_length`}{`radius` has neither one value nor
#'     one per variable of a unit.}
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
#' @seealso [joint_radii()] for the radius of each variable.
#'   [md()] for one radius across the variables. [cross()]
#'   for the cross-recurrence of two sequences. [rqa()] for the measures
#'   and the methods.
#'
#' @examples
#' # Four stock indices: each recurs within its own 5 percent of distances.
#' markets <- joint(EuStockMarkets, target_rr = 5, normalize = "zscore")
#' summary(markets)
#' plot(markets)
#' @export
joint <- function(data, y = NULL, actor = NULL, action = NULL, value = NULL,
                      time = NULL, session = NULL, order = NULL, group = NULL,
                      team = NULL, time_threshold = 900,
                      type = c("auto", "categorical", "continuous"),
                      radius = NULL, target_rr = NULL, embed = 1L, delay = 1L,
                      normalize = c("none", "unit", "zscore"),
                      rescale = c("none", "mean", "max"),
                      metric = c("euclidean", "maximum", "manhattan"),
                      min_diag = 2L, min_vert = 2L, theiler = 0L,
                      non_recurrent = NULL) {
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
  set$seqs <- .non_recurrent(set$seqs, non_recurrent, type, whole = FALSE)
  if (type == "continuous" && !is.null(radius)) {
    .check(
      is.numeric(radius) && length(radius) >= 1L &&
        all(is.finite(radius)) && all(radius >= 0),
      "`radius` must be one number >= 0 or one per variable."
    )
  }
  # categorical radius: the scalar contract of an ordinary categorical fit
  settings <- .rqa_settings(
    type, if (is.null(radius) || type == "categorical") radius else radius[1L],
    embed, delay, normalize, rescale, metric, min_diag, min_vert, theiler,
    target_rr
  )
  if (type == "continuous" && !is.null(radius)) {
    Map(.check_joint_radius, set$seqs, set$units$unit,
      MoreArgs = list(radius = radius)
    )
  }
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

#' @rdname joint
#' @export
joint_rqa <- joint

# Variables of each unit as one matrix (time in rows), like md().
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
    # the reader of cross(): a table with several rows is one series,
    # variables in columns and time in rows
    sx <- .one_series(data)
    sy <- .one_series(y)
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
    mx <- .as_series_matrix(sx[[1L]])
    my <- .as_series_matrix(sy[[1L]])
    m <- cbind(mx, my)
    colnames(m) <- c(.side_labels(mx, "x"), .side_labels(my, "y"))
    return(list(seqs = list(m), units = data.frame(
      unit = "x & y", members = paste(colnames(m), collapse = ", "),
      stringsAsFactors = FALSE
    )))
  }
  .check(!is.null(team) || length(action) >= 2L || is.null(action),
    paste0(
      "joint() needs several variables: `y`, `team`, two or more ",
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

# Labels of the variables of one side of a `y` pair: the side's name for
# one column, else the side's name with the column name or number.
.side_labels <- function(m, side) {
  if (ncol(m) == 1L) {
    return(side)
  }
  cn <- colnames(m)
  suffix <- if (is.null(cn)) {
    as.character(seq_len(ncol(m)))
  } else {
    ifelse(is.na(cn) | cn == "", as.character(seq_len(ncol(m))), cn)
  }
  paste(side, suffix, sep = "_")
}

# Stable labels of the variables of a joint series: the column names, else
# the column numbers (the labels `members` shows).
.joint_variables <- function(m) {
  cn <- colnames(m)
  idx <- as.character(seq_len(ncol(m)))
  if (is.null(cn)) {
    return(idx)
  }
  ifelse(is.na(cn) | cn == "", idx, cn)
}

# A radius vector has one value or one per variable: never recycled.
.check_joint_radius <- function(m, label, radius) {
  k <- NCOL(m)
  .check(length(radius) == 1L || length(radius) == k,
    sprintf(
      paste0(
        "`radius` has %d values, but unit %s has %d variables: give one ",
        "radius or one per variable."
      ),
      length(radius), sQuote(label, FALSE), k
    ),
    class = "dynrqa_bad_radius_length"
  )
  invisible(TRUE)
}

# A joint series: each variable prepared on its own, with its own distance
# scale and radius (fixed, or chosen for the target recurrence rate).
.prepare_joint <- function(m, label, settings) {
  m <- .as_series_matrix(m)
  k <- ncol(m)
  radii <- if (is.null(settings$joint_radius)) {
    rep(NA_real_, k)
  } else {
    # every path that refits (varied()) is held to the same rule
    .check_joint_radius(m, label, settings$joint_radius)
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
      .radius_for_rr(d, as.numeric(p$n) * p$n, settings$joint_target)
    }
    p
  })
  list(
    kind = "joint", parts = parts, n = parts[[1L]]$n,
    variables = .joint_variables(m),
    radii = vapply(parts, `[[`, numeric(1), "radius"),
    scales = vapply(parts, `[[`, numeric(1), "scale")
  )
}

#' Radius of each variable of a joint recurrence analysis
#'
#' @description
#' In joint recurrence quantification analysis each variable has its own
#' recurrence plot and its own radius (Romano et al. 2004). The radius is
#' given by the user or chosen so that the plot of the variable reaches a
#' target recurrence rate. `joint_radii()` lists these radii for the units
#' of a result of [joint()], with full precision.
#'
#' @param x A result of [joint()] on continuous data.
#' @param unit Optional. Unit labels from the `unit` column of `summary()`,
#'   or row numbers. Default `NULL`, every unit.
#' @param digits The number of decimals shown when the table is printed.
#'   The values are stored unrounded. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and
#'   variable, in the order of the units and of the variables, with the
#'   columns
#'   \describe{
#'     \item{`unit`}{character: the label of the unit.}
#'     \item{`variable`}{character: the label of the variable, its column
#'       name or else its column number, as in the `members` column of
#'       `summary()`.}
#'     \item{`radius`}{numeric: the radius of the variable, in the
#'       distances after `rescale`.}
#'     \item{`scale`}{numeric: the number the distances of the variable
#'       were divided by (`rescale`); 1 without rescaling.}
#'     \item{`target_rr`}{numeric: the recurrence rate in percent the
#'       radius was chosen to reach. Present only when the fit used
#'       `target_rr`.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_not_joint`}{`x` is not a result of [joint()], or
#'     its data are categorical, so that recurrence is exact matching and
#'     has no radius.}
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#' }
#'
#' @references
#' Romano, M. C., Thiel, M., Kurths, J., & von Bloh, W. (2004). Multivariate
#' recurrence plots. *Physics Letters A, 330*(3-4), 214-223.
#' \doi{10.1016/j.physleta.2004.07.066}
#'
#' @seealso [joint()] for the analysis.
#'
#' @examples
#' markets <- joint(EuStockMarkets, target_rr = 5, normalize = "zscore")
#' joint_radii(markets)
#'
#' fixed <- joint(EuStockMarkets, radius = c(50, 40, 30, 20))
#' joint_radii(fixed, digits = 0)
#' @export
joint_radii <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa") && identical(x$kind, "joint"),
    "`x` must be a result of joint().",
    class = "dynrqa_not_joint"
  )
  .check(
    identical(x$settings$type, "continuous"),
    paste(
      "Categorical joint recurrence is exact matching of every variable:",
      "it has no radius."
    ),
    class = "dynrqa_not_joint"
  )
  digits <- .check_digits(digits)
  idx <- if (is.null(unit)) {
    seq_along(x$pairs)
  } else {
    vapply(unit, \(u) .match_unit(x$metrics$unit, u), integer(1))
  }
  target <- x$settings$joint_target
  rows <- lapply(idx, \(i) {
    p <- x$pairs[[i]]$px
    out <- data.frame(
      unit = x$metrics$unit[i], variable = p$variables,
      radius = unname(p$radii), scale = unname(p$scales),
      stringsAsFactors = FALSE
    )
    if (!is.null(target)) out$target_rr <- target
    out
  })
  empty <- data.frame(
    unit = character(0), variable = character(0), radius = numeric(0),
    scale = numeric(0), stringsAsFactors = FALSE
  )
  if (!is.null(target)) empty$target_rr <- numeric(0)
  tab <- if (length(rows) > 0L) do.call(rbind, rows) else empty
  rownames(tab) <- NULL
  attr(tab, "digits") <- digits
  class(tab) <- c("dynrqa_table", "data.frame")
  tab
}
