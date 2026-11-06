#' Recurrence Quantification Analysis of Sequences
#'
#' `rqa()` runs auto-recurrence quantification analysis on every sequence in
#' `data`: each sequence is compared with itself at every pair of time
#' points, and the recurrence plot is summarised by the standard RQA
#' measures. Categorical sequences recur on exact matches; continuous
#' sequences recur when two (embedded) points lie within `radius`.
#'
#' Sequences are read with the same grammar as the transition network
#' packages: a long event log with `action` (plus `actor`, `session`, `time`,
#' `order`, `group`), a wide table (one row per sequence), a list of
#' sequences, a single vector or time series, or a `tna`, `group_tna`,
#' `netobject`, `nestimate_data` or `stslist` object. With `time` and no
#' `session`, a gap longer than `time_threshold` seconds starts a new
#' sequence. Trailing `NA` cells of wide data are padding and are dropped.
#' Any other `NA` stays in place as a position that recurs with nothing.
#'
#' The measures follow Marwan et al. (2007) and the `crqa` package (Coco et
#' al. 2021): `RR` the percentage of recurrent points; `DET` the percentage
#' of recurrent points on diagonal lines of at least `min_diag` points;
#' `NRLINE`, `maxL` and `L` the number, longest and mean length of those
#' lines; `ENTR` the Shannon entropy (natural log) of their lengths and
#' `rENTR` that entropy divided by the log of the number of distinct
#' lengths, as in `crqa`; `LAM` the percentage of recurrent points on
#' vertical lines of at least `min_vert` points; `TT` and `maxV` the mean
#' and longest vertical line. A measure that has nothing to summarise (no
#' recurrent point, no line) is `NA`.
#'
#' The default `theiler = 0` keeps every cell of the plot, including the line
#' of identity, where each point trivially recurs with itself. A Theiler
#' window `theiler = w` leaves out every pair closer than `w` steps in time.
#'
#' @param data Sequence data: a long event log (with `action`), a wide
#'   data frame or matrix (one row per sequence), a list of sequences, a
#'   vector or time series, or a `tna`, `group_tna`, `netobject`,
#'   `netobject_group`, `nestimate_data` or `stslist` object.
#' @param actor,session Column names that identify sequences in a long log.
#'   In wide data, `actor` names an id column that labels the rows.
#' @param action Column name of the states (categorical) or values
#'   (continuous) in a long log.
#' @param time Column name of event times (POSIXct, Date, numeric seconds,
#'   or text readable as a date-time). Orders events and, without
#'   `session`, splits sequences at gaps longer than `time_threshold`.
#' @param order Column name of an explicit ordering key.
#' @param group Column name of a grouping variable that is constant within a
#'   sequence (e.g. a condition); carried into the results.
#' @param time_threshold Gap in seconds that starts a new sequence (default
#'   900).
#' @param type `"auto"` (numeric input is continuous, anything else
#'   categorical), `"categorical"` or `"continuous"`. For the `plot()`
#'   method: the view, `"recurrence"` (the recurrence plot of one unit),
#'   `"lines"` (line-length distribution) or `"metrics"` (one measure across
#'   units, by group when the data have one).
#' @param radius Recurrence threshold for continuous data: two points recur
#'   when their distance is at most `radius`. Leave `NULL` for categorical
#'   data.
#' @param target_rr Continuous data, instead of `radius`: a recurrence rate
#'   in percent. Each unit gets the smallest radius that reaches it (see
#'   [choose_radius()]); the radius used is reported in a `radius` column.
#' @param embed,delay Embedding dimension and delay of the time-delay
#'   embedding. With `embed > 1`, a categorical point is the run of `embed`
#'   states spaced `delay` apart.
#' @param normalize Continuous only: `"none"`, `"unit"` (rescale each
#'   variable to the unit interval) or `"zscore"`.
#' @param rescale Continuous only: divide distances by their `"mean"` or
#'   `"max"` before comparing with `radius` (default `"none"`).
#' @param metric Distance for continuous data: `"euclidean"`, `"maximum"`
#'   or `"manhattan"`.
#' @param min_diag,min_vert Minimum number of points in a diagonal or a
#'   vertical line.
#' @param theiler Theiler window. `0` (default) keeps every cell.
#' @param x,object A `dynrqa` result. For the `print()` method of a
#'   `dynrqa_table`: a table returned by `summary()` or a verb.
#' @param digits Decimals shown (default 2). Exact zeros print as `0`;
#'   p-values are never rounded.
#' @param unit For `plot()`: the unit (a label from the `unit` column of
#'   `summary()`, or its row number) to draw. Default: the first.
#' @param measure For `plot(type = "metrics")`: the measure to show.
#' @param style For `plot(type = "recurrence")`: `"clean"` (default; one
#'   colour, square cells), `"sequence"` (adds the sequence along both axes:
#'   state tiles named by their first letters up to 40 positions, or the
#'   series as a line) or `"states"` (as `"sequence"`, with each recurrent
#'   cell coloured by the state that recurs there; categorical data).
#' @param ... Ignored.
#'
#' @return `rqa()`, [cross_rqa()] and [md_rqa()] return an object of class
#'   `dynrqa`, a list holding the per-unit measures, the line-length
#'   distribution, the prepared sequences and the settings.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per unit: the unit columns (`unit`, and `actor`, `session`, `group`,
#'     `team`, `x`, `y`, `members` where they apply), the series length (`n`,
#'     or `n_x` and `n_y`), and `RR`, `DET`, `NRLINE`, `maxL`, `L`, `ENTR`,
#'     `rENTR`, `LAM`, `TT`, `maxV`.
#'   - `print()` returns `x` invisibly; `plot()` returns `NULL` invisibly.
#'   - `print.dynrqa_table()` returns its table invisibly.
#'
#' @references
#' Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
#' physiological systems and states using recurrence plot strategies.
#' *Journal of Applied Physiology, 76*(2), 965-973.
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329.
#'
#' Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence
#' quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
#'
#' @seealso [cross_rqa()], [md_rqa()], [line_lengths()],
#'   [diagonal_profile()], [sync_network()]
#'
#' @examples
#' # One auto-RQA per student in the first 20 teams
#' students <- subset(group_regulation_long, Group <= 20)
#' fit <- rqa(students,
#'   actor = "Actor", action = "Action", time = "Time",
#'   group = "Achiever"
#' )
#' fit
#' plot(fit, type = "metrics", measure = "DET")
#'
#' # A continuous series: yearly sunspot numbers, embedded in 2 dimensions
#' sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
#' summary(sun)
#' plot(sun)
#' @export
rqa <- function(data, actor = NULL, action = NULL, time = NULL, session = NULL,
                order = NULL, group = NULL, time_threshold = 900,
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
  input <- .resolve_sequences(data,
    actor = actor, action = action,
    time = time, session = session, order = order,
    group = group, time_threshold = time_threshold
  )
  settings <- .rqa_settings(
    .resolve_type(input$seqs, type), radius, embed,
    delay, normalize, rescale, metric, min_diag,
    min_vert, theiler, target_rr
  )
  raw <- Map(
    \(s, lab) list(x = s, y = NULL, labels = lab),
    input$seqs, input$units$unit
  )
  .new_dynrqa(raw, input$units, settings, kind = "auto", call = match.call())
}

#' Cross-Recurrence Quantification Analysis of Pairs
#'
#' `cross_rqa()` compares two sequences with each other: position `j` of the
#' first sequence (`x`) against position `i` of the second (`y`) for every
#' pair of positions. The cross-recurrence plot has `y` in its rows and `x`
#' in its columns, so the vertical measures (`LAM`, `TT`, `maxV`) describe
#' runs of `y` that repeat one state of `x`. `RR` and `DET` do not depend on
#' the order of the pair.
#'
#' Pass two sequences as `data` and `y`, or a long log with `actor`: every
#' pair of sequences is analysed, within each `team` when `team` is given.
#' Position `i` of each sequence is treated as the same step; sequences of
#' unequal length give a rectangular plot and nothing is cut.
#'
#' @inheritParams rqa
#' @param y A second sequence, when `data` is a single sequence.
#' @param team Column name of a team identifier (constant within an actor).
#'   Pairs are formed within teams.
#'
#' @return A `dynrqa` object; see [rqa()] for its methods. `summary()` has one
#'   row per pair, with `team` (when given), `x` and `y` (the two sequences),
#'   `n_x` and `n_y`.
#'
#' @references
#' Zbilut, J. P., Giuliani, A., & Webber, C. L. (1998). Detecting
#' deterministic signals in exceptionally noisy environments using
#' cross-recurrence quantification. *Physics Letters A, 246*(1-2), 122-128.
#'
#' Coco, M. I., Monster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence
#' quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
#'
#' @examples
#' # Every pair of students within two teams
#' teams <- subset(group_regulation_long, Group <= 2)
#' pairs <- cross_rqa(teams,
#'   actor = "Actor", action = "Action",
#'   time = "Time", team = "Group"
#' )
#' pairs
#' plot(pairs, unit = "1 | 1 ~ 2")
#'
#' # Two sequences given directly
#' cross_rqa(c("a", "b", "a", "c", "a", "b"),
#'   y = c("b", "a", "b", "a", "c", "a")
#' )
#' @export
cross_rqa <- function(data, y = NULL, actor = NULL, action = NULL, time = NULL,
                      session = NULL, order = NULL, group = NULL, team = NULL,
                      time_threshold = 900,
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
  set <- .pair_set(
    data, y, actor, action, time, session, order, group, team,
    time_threshold
  )
  settings <- .rqa_settings(
    .resolve_type(set$seqs, type), radius, embed,
    delay, normalize, rescale, metric, min_diag,
    min_vert, theiler, target_rr
  )
  raw <- lapply(seq_len(nrow(set$pairs$units)), \(r) {
    ij <- c(set$pairs$i[r], set$pairs$j[r])
    list(
      x = set$seqs[[ij[1L]]], y = set$seqs[[ij[2L]]],
      labels = set$labels[ij]
    )
  })
  .new_dynrqa(raw, set$pairs$units, settings,
    kind = "cross",
    call = match.call()
  )
}

#' Multidimensional Recurrence Quantification Analysis
#'
#' `md_rqa()` treats several variables observed at the same time points as
#' one multidimensional sequence. A time point recurs when the whole vector
#' recurs: for categorical data, when every variable repeats its state; for
#' continuous data, when the distance between the two vectors is at most
#' `radius` (Wallot, Roepstorff & Mønster 2016).
#'
#' The variables come from one of three sources:
#' - `team`: the members of each team are the variables, aligned by
#'   position. Members must have sequences of equal length; nothing is cut.
#' - `action` with two or more columns: the variables of each sequence.
#' - a matrix or data frame without `action`: one multivariate sequence with
#'   variables in columns and time in rows.
#'
#' @inheritParams cross_rqa
#'
#' @return A `dynrqa` object; see [rqa()] for its methods. `summary()` has one
#'   row per unit (team or sequence) with `members` (the variables) and `n`.
#'
#' @references
#' Wallot, S., Roepstorff, A., & Mønster, D. (2016). Multidimensional
#' recurrence quantification analysis (MdRQA) for the analysis of
#' multidimensional time-series. *Frontiers in Psychology, 7*, 1835.
#'
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA) - a tutorial in R. *Frontiers in Psychology, 9*, 2232.
#'
#' @examples
#' # Four European stock indices as one 4-dimensional series
#' stocks <- md_rqa(EuStockMarkets, radius = 0.1, normalize = "zscore")
#' summary(stocks)
#' plot(stocks)
#' @export
md_rqa <- function(data, actor = NULL, action = NULL, time = NULL,
                   session = NULL, order = NULL, group = NULL, team = NULL,
                   time_threshold = 900,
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
  multi_action <- length(action) >= 2L
  .check(!is.null(team) || multi_action || is.null(action),
    paste0(
      "md_rqa() needs several variables: `team =`, two or more ",
      "`action` columns, or a matrix with variables in columns."
    ),
    class = "dynrqa_not_multivariate"
  )
  input <- .resolve_sequences(data,
    actor = actor, action = action,
    time = time, session = session, order = order,
    group = group, team = team,
    time_threshold = time_threshold,
    wide_as = "variables"
  )
  set <- if (!is.null(team)) {
    .team_matrices(input)
  } else {
    .variable_matrices(input, action)
  }
  settings <- .rqa_settings(
    .resolve_type(set$seqs, type), radius, embed,
    delay, normalize, rescale, metric, min_diag,
    min_vert, theiler, target_rr
  )
  raw <- Map(
    \(s, lab) list(x = s, y = NULL, labels = lab),
    set$seqs, set$units$unit
  )
  .new_dynrqa(raw, set$units, settings, kind = "md", call = match.call())
}

# ---- unit sets for cross_rqa() / md_rqa() ------------------------------------

# Two sequences given directly, or every pair (within team) of a log.
.pair_set <- function(data, y, actor, action, time, session, order, group,
                      team, time_threshold) {
  if (!is.null(y)) {
    .check(
      is.null(action) && is.null(team),
      paste(
        "With `y`, `data` and `y` are the two sequences:",
        "drop `action` and `team`."
      )
    )
    sx <- .resolve_sequences(data)$seqs
    sy <- .resolve_sequences(y)$seqs
    .check(
      length(sx) == 1L && length(sy) == 1L,
      "With `y`, `data` and `y` must each be one sequence."
    )
    units <- data.frame(
      unit = "x ~ y", x = "x", y = "y",
      stringsAsFactors = FALSE
    )
    return(list(
      seqs = c(sx, sy), labels = c("x", "y"),
      pairs = list(i = 1L, j = 2L, units = units)
    ))
  }
  input <- .resolve_sequences(data,
    actor = actor, action = action,
    time = time, session = session, order = order,
    group = group, team = team,
    time_threshold = time_threshold
  )
  list(
    seqs = input$seqs, labels = input$units$unit,
    pairs = .pairs_within(input$units)
  )
}

# All unordered pairs of units, within team when a team column exists.
.pairs_within <- function(units) {
  team_key <- if ("team" %in% names(units)) units$team else rep("", nrow(units))
  by_team <- split(
    seq_len(nrow(units)),
    factor(team_key, levels = unique(team_key))
  )
  ij <- do.call(rbind, lapply(by_team, \(ix) {
    if (length(ix) < 2L) {
      return(NULL)
    }
    t(utils::combn(ix, 2L))
  }))
  .check(!is.null(ij),
    "Fewer than two sequences in every team: no pair to analyse.",
    class = "dynrqa_no_pairs"
  )
  i <- ij[, 1L]
  j <- ij[, 2L]
  label <- paste(units$unit[i], units$unit[j], sep = " ~ ")
  out <- data.frame(unit = label, stringsAsFactors = FALSE)
  if ("team" %in% names(units)) {
    out$unit <- paste(units$team[i], label, sep = " | ")
    out$team <- units$team[i]
  }
  out$x <- units$unit[i]
  out$y <- units$unit[j]
  if ("group" %in% names(units)) {
    out$group <- ifelse(units$group[i] == units$group[j], units$group[i],
      NA_character_
    )
  }
  list(i = i, j = j, units = out)
}

# Team members as the variables of one multidimensional sequence.
.team_matrices <- function(input) {
  units <- input$units
  .check("team" %in% names(units), "`team` was not resolved from the data.")
  team_f <- factor(units$team, levels = unique(units$team))
  by_team <- split(seq_len(nrow(units)), team_f)
  seqs <- lapply(by_team, \(ix) {
    lens <- vapply(input$seqs[ix], NROW, integer(1))
    .check(length(unique(lens)) == 1L,
      sprintf(
        paste0(
          "Team %s: member sequences have unequal lengths (%s). ",
          "Multidimensional RQA needs one value per member at ",
          "every position."
        ),
        sQuote(units$team[ix[1L]], FALSE),
        paste(sprintf("%s = %d", units$unit[ix], lens), collapse = ", ")
      ),
      class = "dynrqa_unequal_lengths"
    )
    m <- do.call(cbind, input$seqs[ix])
    colnames(m) <- units$unit[ix]
    m
  })
  team_units <- data.frame(
    unit = names(by_team), team = names(by_team),
    members = vapply(by_team, \(ix) {
      paste(units$unit[ix], collapse = ", ")
    }, character(1)),
    stringsAsFactors = FALSE
  )
  if ("group" %in% names(units)) {
    team_units$group <- vapply(by_team, \(ix) {
      g <- unique(units$group[ix])
      if (length(g) == 1L) g else NA_character_
    }, character(1))
  }
  rownames(team_units) <- NULL
  list(seqs = unname(seqs), units = team_units)
}

# Several variables per sequence (multi-column `action`, or a matrix).
.variable_matrices <- function(input, action) {
  members <- if (length(action) >= 2L) {
    paste(action, collapse = ", ")
  } else {
    paste(
      colnames(input$seqs[[1L]]) %||%
        as.character(seq_len(NCOL(input$seqs[[1L]]))),
      collapse = ", "
    )
  }
  .check(all(vapply(input$seqs, \(s) NCOL(s) >= 2L, logical(1))),
    "md_rqa() needs at least two variables.",
    class = "dynrqa_not_multivariate"
  )
  units <- input$units
  units$members <- members
  list(seqs = lapply(input$seqs, .as_series_matrix), units = units)
}

# ---- result object -----------------------------------------------------------

# raw: one list(x, y, labels) per unit; y = NULL for auto and md analyses.
.prepare_pairs <- function(raw, settings) {
  if (isTRUE(settings$joint)) {
    return(lapply(raw, \(r) {
      p <- .prepare_joint(r$x, r$labels, settings)
      list(px = p, py = p)
    }))
  }
  lapply(raw, \(r) {
    seqs <- if (is.null(r$y)) list(r$x) else list(r$x, r$y)
    p <- .prepare_set(
      seqs, r$labels, settings$type, settings$embed,
      settings$delay, settings$normalize
    )
    list(px = p[[1L]], py = p[[length(p)]])
  })
}

.new_dynrqa <- function(raw, units, settings, kind, call) {
  pairs <- .prepare_pairs(raw, settings)
  res <- .rqa_batch(pairs, units, settings)
  sizes <- if (kind == "cross") {
    data.frame(
      n_x = vapply(pairs, \(p) p$px$n, integer(1)),
      n_y = vapply(pairs, \(p) p$py$n, integer(1))
    )
  } else {
    data.frame(n = vapply(pairs, \(p) p$px$n, integer(1)))
  }
  metrics <- cbind(units, sizes, res$metrics)
  if (!is.null(settings$target_rr)) {
    metrics <- cbind(units, sizes, radius = res$radii, res$metrics)
  }
  rownames(metrics) <- NULL
  settings$scales <- res$scales
  settings$radii <- res$radii
  structure(
    list(
      metrics = metrics, lines = res$lines, pairs = pairs, raw = raw,
      units = units, settings = settings, kind = kind, call = call
    ),
    class = "dynrqa"
  )
}

.kind_label <- function(kind) {
  switch(kind,
    joint = "Joint RQA",
    auto = "Auto-RQA",
    cross = "Cross-RQA",
    md = "Multidimensional RQA"
  )
}

.settings_line <- function(s) {
  rad <- if (s$type == "categorical") {
    "exact match"
  } else if (isTRUE(s$joint)) {
    sprintf(
      "%s (%s%s%s)",
      if (!is.null(s$joint_target)) {
        sprintf("radius per variable for RR %s%%", format(s$joint_target))
      } else {
        paste(
          "radius per variable",
          paste(format(s$joint_radius), collapse = ", ")
        )
      },
      s$metric,
      if (s$normalize != "none") paste(", normalize", s$normalize) else "",
      if (s$rescale != "none") paste(", rescale", s$rescale) else ""
    )
  } else {
    sprintf(
      "%s (%s%s%s)",
      if (!is.null(s$target_rr)) {
        sprintf("radius per unit for RR %s%%", format(s$target_rr))
      } else {
        paste("radius", format(s$radius))
      },
      s$metric,
      if (s$normalize != "none") paste(", normalize", s$normalize) else "",
      if (s$rescale != "none") paste(", rescale", s$rescale) else ""
    )
  }
  sprintf(
    "%s | embed %d, delay %d | min lines %d diagonal, %d vertical | theiler %d",
    rad, s$embed, s$delay, s$min_diag, s$min_vert, s$theiler
  )
}

#' @rdname rqa
#' @export
print.dynrqa <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  n <- nrow(x$metrics)
  what <- switch(x$kind,
    cross = "pair",
    md = "unit",
    joint = "unit",
    "sequence"
  )
  cat(sprintf(
    "%s, %s: %d %s%s\n", .kind_label(x$kind), x$settings$type, n,
    what, if (n == 1L) "" else "s"
  ))
  cat(.settings_line(x$settings), "\n", sep = "")
  .print_preview(.tidy_table(x$metrics, digits), digits, "summary()")
  invisible(x)
}

#' @rdname rqa
#' @export
summary.dynrqa <- function(object, digits = 2L, ...) {
  .tidy_table(object$metrics, digits)
}

# Resolve `unit` (label or row number) to one row index.
.match_unit <- function(units, unit) {
  if (is.null(unit)) {
    return(1L)
  }
  idx <- if (is.numeric(unit)) {
    as.integer(unit)
  } else {
    match(as.character(unit), units)
  }
  .check(length(idx) == 1L && !is.na(idx) && idx >= 1L && idx <= length(units),
    sprintf(
      "Unknown `unit` %s. Use a label from the `unit` column of summary().",
      sQuote(paste(unit, collapse = ", "), FALSE)
    ),
    class = "dynrqa_unknown_unit"
  )
  idx
}

#' @rdname rqa
#' @export
plot.dynrqa <- function(x, type = c("recurrence", "lines", "metrics"),
                        unit = NULL, measure = "DET",
                        style = c("clean", "sequence", "states"),
                        digits = 2L, ...) {
  type <- match.arg(type)
  style <- match.arg(style)
  digits <- .check_digits(digits)
  switch(type,
    recurrence = {
      idx <- .match_unit(x$metrics$unit, unit)
      pp <- x$pairs[[idx]]
      s <- x$settings
      s$scale <- s$scales[idx]
      s$radius <- s$radii[idx]
      row <- x$metrics[idx, , drop = FALSE]
      labels <- .axis_labels(x, idx)
      .check(style != "states" || pp$px$kind == "categorical",
        "style = \"states\" colours cells by state: it needs categorical data.",
        class = "dynrqa_bad_input"
      )
      .check(
        style != "sequence" || pp$px$kind == "categorical" ||
          (pp$px$kind == "continuous" && x$kind %in% c("auto", "cross")),
        paste(
          "style = \"sequence\" draws one sequence per axis;",
          "use \"clean\" for several variables."
        ),
        class = "dynrqa_bad_input"
      )
      .plot_recurrence(.rp_matrix(pp$px, pp$py, s), pp$px, pp$py, style,
        main = sprintf(
          "Recurrence plot (%s): %s", .kind_label(x$kind), row$unit
        ),
        subtitle = sprintf(
          "RR %s%%   DET %s%%   LAM %s%%",
          .fmt_num(row$RR, digits),
          .fmt_num(row$DET, digits),
          .fmt_num(row$LAM, digits)
        ),
        xlab = labels[1L], ylab = labels[2L]
      )
    },
    lines = {
      lines <- if (is.null(unit)) {
        x$lines
      } else {
        line_lengths(x, unit = unit)
      }
      .plot_line_lengths(lines, x$settings$min_diag, x$settings$min_vert,
        main = sprintf(
          "%s: line lengths%s", .kind_label(x$kind),
          if (is.null(unit)) "" else paste0(" (", unit, ")")
        )
      )
    },
    metrics = {
      .check(
        measure %in% c(
          "RR", "DET", "NRLINE", "maxL", "L", "ENTR",
          "rENTR", "LAM", "TT", "maxV"
        ),
        sprintf("Unknown measure %s.", sQuote(measure, FALSE))
      )
      grp <- if ("group" %in% names(x$metrics)) x$metrics$group else NULL
      .plot_metric_strip(x$metrics[[measure]], grp, measure,
        main = sprintf(
          "%s: %s per %s", .kind_label(x$kind),
          measure,
          if (x$kind == "cross") "pair" else "unit"
        )
      )
    }
  )
  invisible(NULL)
}

.axis_labels <- function(x, idx) {
  if (x$kind == "cross") {
    row <- x$metrics[idx, , drop = FALSE]
    c(
      sprintf("x: %s (time point)", row$x),
      sprintf("y: %s (time point)", row$y)
    )
  } else {
    c("time point", "time point")
  }
}

#' Line-Length Distribution of an RQA Result
#'
#' Returns every diagonal and vertical line of the recurrence plots in a
#' [rqa()], [cross_rqa()] or [md_rqa()] result, tabulated by length. Runs
#' shorter than the minimum line length are included and marked
#' `counted = FALSE`, so the table shows the full distribution behind `DET`,
#' `L`, `ENTR`, `LAM` and `TT`.
#'
#' @param x A `dynrqa` result.
#' @param unit `NULL` (all units), or unit labels (from the `unit` column of
#'   `summary()`) or row numbers.
#' @param type `"all"`, `"diagonal"` or `"vertical"`.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit, line type
#'   and length: `unit`, `type` (`"diagonal"` or `"vertical"`), `length`,
#'   `count` (number of lines of that length) and `counted` (`TRUE` when the
#'   length reaches `min_diag` or `min_vert`).
#'
#' @examples
#' fit <- rqa(c("a", "b", "a", "b", "a", "c", "a", "b"))
#' line_lengths(fit)
#' line_lengths(fit, type = "diagonal")
#' @export
line_lengths <- function(x, unit = NULL,
                         type = c("all", "diagonal", "vertical")) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa() or md_rqa()."
  )
  type <- match.arg(type)
  lines <- x$lines
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$metrics$unit, u), integer(1))
    lines <- lines[lines$unit %in% x$metrics$unit[idx], , drop = FALSE]
  }
  if (type != "all") lines <- lines[lines$type == type, , drop = FALSE]
  .tidy_table(lines)
}
