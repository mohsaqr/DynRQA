# Plots of the tidy tables. A table verb marks its table with one more class,
# so that plot() draws it; the table itself stays a plain data frame. What a
# plot needs beyond the columns (the states of the fit, the runs behind a
# summary) travels as attributes, which a row subset drops: the plots then
# say to draw the whole table and to pick the unit with `unit =`.

# One colour per state: the nine Okabe-Ito values, blue first.
.state_colors <- c(
  "#0072B2", "#D55E00", "#009E73", "#E69F00", "#CC79A7", "#56B4E9",
  "#F0E442", "#999999", "#000000"
)

# Named colours of a set of states. The states are ordered from the most to
# the least frequent in `states` (ties in alphabetical order), so the most
# frequent states take the strongest colours. Given every position of a whole
# fit, each unit and each plot of the fit shows a state in the same colour.
.state_palette <- function(states) {
  counts <- table(as.character(states[!is.na(states)]))
  if (length(counts) == 0L) {
    return(stats::setNames(character(0), character(0)))
  }
  all <- names(counts)[order(-as.integer(counts), names(counts))]
  stats::setNames(rep(.state_colors, length.out = length(all)), all)
}

# The state at every position of every sequence of a fit.
.fit_states <- function(x) {
  unlist(lapply(x$pairs, \(pp) {
    c(
      as.character(pp$px$states)[pp$px$id],
      as.character(pp$py$states)[pp$py$id]
    )
  }), use.names = FALSE)
}

.tag_table <- function(tab, class, ...) {
  extra <- list(...)
  attributes(tab)[names(extra)] <- extra
  class(tab) <- c(class, class(tab))
  tab
}

# The label of one unit of a table: the one asked for, or the first.
.table_unit <- function(tab, unit) {
  units <- unique(tab$unit)
  .check(length(units) > 0L, "The table has no rows to draw.",
    class = "dynrqa_nothing_to_plot"
  )
  units[.match_unit(units, unit)]
}

# What a plot needs beyond the columns of its table.
.table_extra <- function(tab, name, verb) {
  extra <- attr(tab, name, exact = TRUE)
  .check(!is.null(extra),
    sprintf(
      paste(
        "This plot needs the table as %s() returned it: a subset drops",
        "what the plot draws. Plot the whole table and pick the unit with",
        "`unit =`."
      ),
      verb
    ),
    class = "dynrqa_bad_input"
  )
  extra
}

.table_states <- function(tab) {
  attr(tab, "states", exact = TRUE) %||% .state_palette(tab$state)
}

.check_table_measure <- function(measure, choices) {
  .check(
    is.character(measure) && length(measure) == 1L && measure %in% choices,
    sprintf("`measure` must be one of %s.", paste(choices, collapse = ", "))
  )
}

# The left margin, in lines, that holds the longest label.
.label_margin <- function(labels, cex = 0.85) {
  width <- max(graphics::strwidth(labels, units = "inches", cex = cex))
  width / graphics::par("csi") + 1.8
}

# Horizontal bars, one per row, the value written at the end of each.
.plot_bars <- function(labels, value, cols, xlab, main, subtitle, digits) {
  n <- length(labels)
  y <- rev(seq_len(n))
  old <- graphics::par(mar = c(4.5, .label_margin(labels), 3.6, 4))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(c(0, max(value, 0) * 1.03), c(0.5, n + 0.5),
    type = "n", yaxt = "n", ylab = "", xlab = xlab, main = "", las = 1,
    xaxs = "i"
  )
  .plot_title(main, subtitle)
  graphics::rect(0, y - 0.36, value, y + 0.36, col = cols, border = NA)
  graphics::axis(2, at = y, labels = labels, las = 1, cex.axis = 0.85,
                 tick = FALSE)
  graphics::mtext(.fmt_num(value, digits), side = 4, at = y, las = 1,
                  line = 0.5, cex = 0.75)
  invisible(NULL)
}

# Point estimates with intervals, one per row.
.plot_intervals <- function(labels, estimate, lower, upper, xlab, main,
                            subtitle, digits, cols = "#0072B2",
                            shapes = 16) {
  n <- length(labels)
  y <- rev(seq_len(n))
  old <- graphics::par(mar = c(4.5, .label_margin(labels), 3.6, 4))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(range(c(estimate, lower, upper), na.rm = TRUE),
    c(0.5, n + 0.5),
    type = "n", yaxt = "n", ylab = "", xlab = xlab, main = "", las = 1
  )
  .plot_title(main, subtitle)
  graphics::abline(h = y, col = "grey92")
  graphics::segments(lower, y, upper, y, col = cols, lwd = 2)
  graphics::points(estimate, y, pch = shapes, col = cols, cex = 1.2)
  graphics::axis(2, at = y, labels = labels, las = 1, cex.axis = 0.85,
                 tick = FALSE)
  graphics::mtext(.fmt_num(estimate, digits), side = 4, at = y, las = 1,
                  line = 0.5, cex = 0.75)
  invisible(NULL)
}

# White to blue in nine steps, for the cells of a grid of magnitudes.
.sequential_colors <- function(n) {
  grDevices::colorRampPalette(c("#FFFFFF", "#56B4E9", "#0072B2"),
                              space = "Lab")(n)
}

# Grid of magnitudes with the number in every cell; m[i, j] is drawn at
# column i (horizontal) and row j (vertical).
.plot_grid <- function(m, main, subtitle, xlab, ylab, digits, outline = NULL) {
  n_x <- nrow(m)
  n_y <- ncol(m)
  pal <- .sequential_colors(9L)
  .check(any(is.finite(m)), "No cell of the grid is defined: nothing to draw.",
    class = "dynrqa_nothing_to_plot"
  )
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::image(seq_len(n_x), seq_len(n_y), m,
    col = pal, axes = FALSE, xlab = xlab, ylab = ylab
  )
  .plot_title(main, subtitle)
  graphics::axis(1, at = seq_len(n_x), labels = rownames(m), tick = FALSE,
                 line = -0.5, cex.axis = 0.8)
  graphics::axis(2, at = seq_len(n_y), labels = colnames(m), tick = FALSE,
                 las = 1, line = -0.5)
  limits <- range(m, na.rm = TRUE)
  step <- if (diff(limits) > 0) {
    1L + floor(8 * (m - limits[1L]) / diff(limits))
  } else {
    1L
  }
  graphics::text(row(m), col(m),
    labels = ifelse(is.na(m), "", .fmt_num(m, digits)), cex = 0.8,
    col = .ink_for(pal[pmin(step, 9L)])
  )
  if (!is.null(outline)) {
    graphics::rect(outline$x - 0.5, outline$y - 0.5, outline$x + 0.5,
      outline$y + 0.5,
      lwd = 2
    )
  }
  graphics::box(col = "grey40")
  invisible(NULL)
}

#' @rdname state_measures
#' @param unit For `plot()`: the label of the unit to draw. `NULL` (default)
#'   draws the first unit of the table.
#' @param measure For `plot()`: the column to draw, one of `"share"`
#'   (default), `"points"`, `"occurrences"`, `"DET"`, `"LAM"` and `"TT"`.
#' @param ... Not used.
#' @return `plot()` draws one bar per state of one unit, in the colour the
#'   state has in the recurrence plot of the same fit, and returns `NULL`
#'   invisibly.
#' @export
plot.dynrqa_states <- function(x, unit = NULL, measure = "share",
                               digits = 2L, ...) {
  .check_table_measure(
    measure, c("share", "points", "occurrences", "DET", "LAM", "TT")
  )
  digits <- .check_digits(digits)
  label <- .table_unit(x, unit)
  cols <- .table_states(x)
  d <- x[x$unit == label & is.finite(x[[measure]]), , drop = FALSE]
  .check(nrow(d) > 0L,
    sprintf("%s is not defined for any state of %s.", measure, label),
    class = "dynrqa_nothing_to_plot"
  )
  d <- d[order(-d[[measure]]), , drop = FALSE]
  .plot_bars(d$state, d[[measure]], cols[d$state],
    xlab = switch(measure,
      share = "share of the recurrent points (%)",
      points = "recurrent points",
      occurrences = "occurrences",
      DET = "points of the state on diagonal lines (%)",
      LAM = "points of the state on vertical lines (%)",
      TT = "mean length of the vertical lines of the state"
    ),
    main = sprintf("Recurrence by state: %s", label),
    subtitle = sprintf("%d states, each in its colour of the recurrence plot",
                       nrow(d)),
    digits = digits
  )
  invisible(NULL)
}

#' @rdname recurrence_times
#' @param unit For `plot()`: the label of the unit to draw. `NULL` (default)
#'   draws the first unit of the table.
#' @param ... Not used.
#' @return `plot()` draws, for each state of one unit, the range from the
#'   shortest to the longest recurrence time with the median marked, and
#'   returns `NULL` invisibly.
#' @export
plot.dynrqa_times <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  label <- .table_unit(x, unit)
  cols <- .table_states(x)
  d <- x[x$unit == label, , drop = FALSE]
  d <- d[order(-d$occurrences), , drop = FALSE]
  n <- nrow(d)
  y <- rev(seq_len(n))
  has <- d$returns > 0L
  .check(any(has), sprintf("No state of %s returns.", label),
    class = "dynrqa_nothing_to_plot"
  )
  old <- graphics::par(mar = c(4.5, .label_margin(d$state), 3.6, 5))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(c(0, max(d$max, na.rm = TRUE)), c(0.5, n + 0.5),
    type = "n", yaxt = "n", ylab = "", main = "", las = 1,
    xlab = "positions until the state returns"
  )
  .plot_title(
    sprintf("Recurrence times by state: %s", label),
    sprintf(
      "bar: shortest to longest   circle: median   %d of %d states return",
      sum(has), n
    )
  )
  graphics::abline(h = y, col = "grey92")
  graphics::segments(d$min[has], y[has], d$max[has], y[has],
    col = cols[d$state[has]], lwd = 6, lend = 1
  )
  graphics::points(d$median[has], y[has], pch = 21, bg = "white",
                   col = "#222222", cex = 1.3)
  graphics::axis(2, at = y, labels = d$state, las = 1, cex.axis = 0.85,
                 tick = FALSE)
  graphics::mtext(d$returns, side = 4, at = y, las = 1, line = 0.6,
                  cex = 0.75)
  graphics::mtext("returns", side = 4, at = n + 0.75, las = 1, line = 0.6,
                  cex = 0.75, font = 2)
  invisible(NULL)
}

#' @rdname heterogeneous
#' @param unit For `plot()`: the label of the unit to draw. `NULL` (default)
#'   draws the first unit of the table.
#' @param ... Not used.
#' @return `plot()` draws the address of every position of one unit, in the
#'   colour of the state at that position, and returns `NULL` invisibly. The
#'   states stand on a circle in their coding order, and each position is
#'   drawn toward its own state, so positions that were reached through the
#'   same recent states fall together.
#' @export
plot.dynrqa_hetero <- function(x, unit = NULL, ...) {
  label <- .table_unit(x, unit)
  address <- .table_extra(x, "addresses", "heterogeneous")[[label]]
  alphabet <- attr(x, "alphabet", exact = TRUE)
  .check(!is.null(address) && nrow(address) > 0L,
    sprintf("%s has no addresses: its sequence has missing values.", label),
    class = "dynrqa_nothing_to_plot"
  )
  k <- length(alphabet)
  cols <- .table_states(x)
  reach <- 1 / (1 - attr(x, "contraction", exact = TRUE))
  theta <- 2 * pi * seq_len(k) / k
  old <- graphics::par(mar = c(1.2, 1.2, 3.6, 1.2), pty = "s")
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  lim <- c(-1, 1) * reach * 1.5
  graphics::plot(address$x, address$y,
    xlim = lim, ylim = lim, pch = 16, cex = 0.9,
    col = grDevices::adjustcolor(cols[address$state], 0.75), axes = FALSE,
    xlab = "", ylab = "", main = ""
  )
  .plot_title(
    sprintf("Addresses of the positions: %s", label),
    sprintf(
      "%d positions, each drawn toward its state   square: the state",
      nrow(address)
    )
  )
  graphics::box(col = "grey70")
  graphics::text(reach * 1.28 * cos(theta), reach * 1.28 * sin(theta),
                 alphabet, cex = 0.8, col = "#222222")
  graphics::points(reach * cos(theta), reach * sin(theta), pch = 22,
                   bg = cols[alphabet], col = "#222222", cex = 1.4)
  invisible(NULL)
}

#' @rdname recurrence_trend
#' @param unit For `plot()`: the label of the unit to draw. `NULL` (default)
#'   draws the first unit of the table.
#' @param ... Not used.
#' @return `plot()` draws the recurrence rate of each diagonal of one unit
#'   against its distance from the main diagonal, with the fitted line whose
#'   slope is `TREND`, and returns `NULL` invisibly. The diagonals left out
#'   by `border` are drawn as open circles.
#' @export
plot.dynrqa_trend <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  label <- .table_unit(x, unit)
  p <- .table_extra(x, "profiles", "recurrence_trend")[[label]]
  .check(!is.null(p) && any(is.finite(p$recurrence)),
    sprintf("%s has no diagonals to draw.", label),
    class = "dynrqa_nothing_to_plot"
  )
  used <- p[p$used, , drop = FALSE]
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(p$lag, p$recurrence,
    pch = ifelse(p$used, 16, 1), cex = 0.7,
    col = ifelse(p$used, "#0072B2", "grey55"), las = 1, main = "",
    xlab = "distance from the main diagonal (lag)",
    ylab = "recurrence rate of the diagonal (%)"
  )
  slope <- .ls_slope(used$lag, used$recurrence)
  .plot_title(
    sprintf("Recurrence by distance in time: %s", label),
    if (nrow(used) >= 2L) {
      sprintf(
        "TREND %s per 1000 diagonals   line: lags %d to %d   open: %d outer diagonals, left out",
        .fmt_num(1000 * slope, digits), min(used$lag), max(used$lag),
        sum(!p$used)
      )
    } else {
      "too few diagonals for a trend"
    }
  )
  if (nrow(used) >= 2L) {
    mid <- mean(used$recurrence) - slope * mean(used$lag)
    graphics::segments(min(used$lag), mid + slope * min(used$lag),
      max(used$lag), mid + slope * max(used$lag),
      col = "#D55E00", lwd = 2
    )
  }
  invisible(NULL)
}

#' @rdname white_lines
#' @param unit For `plot()`: the label of the unit to draw. `NULL` (default)
#'   draws the first unit of the table.
#' @param ... Not used.
#' @return `plot()` draws the number of white vertical lines of each length
#'   in one unit, on a logarithmic scale, with the mean length as a dashed
#'   line, and returns `NULL` invisibly.
#' @export
plot.dynrqa_white <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  label <- .table_unit(x, unit)
  w <- .table_extra(x, "runs", "white_lines")[[label]]
  .check(length(w) > 0L, sprintf("%s has no white lines to draw.", label),
    class = "dynrqa_nothing_to_plot"
  )
  count <- tabulate(w)
  len <- which(count > 0L)
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(len, count[len],
    type = "h", log = "y", lwd = 3, lend = 1, col = "#0072B2", las = 1,
    main = "", xlab = "length of the white line (positions without recurrence)",
    ylab = "number of lines (log)"
  )
  .plot_title(
    sprintf("White vertical lines: %s", label),
    sprintf(
      "%d lines   dashed: mean %s   longest %d   entropy %s",
      length(w), .fmt_num(mean(w), digits), max(w),
      .fmt_num(-sum((count[len] / length(w)) * log(count[len] / length(w))),
               digits)
    )
  )
  graphics::abline(v = mean(w), lty = 2, col = "#D55E00", lwd = 1.5)
  invisible(NULL)
}

#' @rdname lacunarity
#' @param unit For `plot()`: the labels of the units to draw. `NULL`
#'   (default) draws every unit of the table; with more than eight, the units
#'   are drawn in grey with their mean in black.
#' @param ... Not used.
#' @return `plot()` draws `lacunarity` against the box size, one line per
#'   unit, and returns `NULL` invisibly.
#' @export
plot.dynrqa_lacunarity <- function(x, unit = NULL, ...) {
  units <- unique(x$unit)
  shown <- if (is.null(unit)) {
    units
  } else {
    vapply(unit, \(u) units[.match_unit(units, u)], character(1),
           USE.NAMES = FALSE)
  }
  d <- x[x$unit %in% shown & is.finite(x$lacunarity), , drop = FALSE]
  .plot_trajectories(
    split(d[c("box", "lacunarity")], factor(d$unit, levels = shown)),
    measure = "lacunarity", xlab = "box size (positions)",
    main = "Lacunarity of the recurrence plot", points = TRUE,
    subtitle = "1: every box holds the same number of recurrent points",
    reference = 1
  )
  invisible(NULL)
}

#' @rdname anisotropy
#' @param measure For `plot()`: the measure whose anisotropy is drawn, one
#'   of `"LAM"` (default), `"points"`, `"TT"`, `"maxV"` and `"VENTR"`.
#' @param top For `plot()`: the number of pairs to draw, those with the
#'   largest absolute anisotropy. Default 20.
#' @param ... Not used.
#' @return `plot()` draws the anisotropy of one measure for each pair, from
#'   -1 to 1, and returns `NULL` invisibly.
#' @export
plot.dynrqa_anisotropy <- function(x, measure = "LAM", top = 20L,
                                   digits = 2L, ...) {
  choices <- sub("_anisotropy$", "", grep("_anisotropy$", names(x),
                                           value = TRUE))
  .check_table_measure(measure, choices)
  .check(.is_count(top), "`top` must be a single integer >= 1.")
  digits <- .check_digits(digits)
  column <- paste0(measure, "_anisotropy")
  ok <- is.finite(x[[column]])
  .check(any(ok),
    sprintf("%s anisotropy is not defined for any pair.", measure),
    class = "dynrqa_nothing_to_plot"
  )
  d <- x[ok, , drop = FALSE]
  d <- utils::head(d[order(-abs(d[[column]])), , drop = FALSE], top)
  d <- d[order(d[[column]]), , drop = FALSE]
  n <- nrow(d)
  old <- graphics::par(mar = c(4.5, .label_margin(d$unit, 0.75), 3.6, 3))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(c(-1, 1), c(0.5, n + 0.5),
    type = "n", yaxt = "n", ylab = "", main = "", las = 1,
    xlab = sprintf(
      "%s anisotropy: (horizontal - vertical) / (horizontal + vertical)",
      measure
    )
  )
  .plot_title(
    sprintf("Anisotropy of %s by pair", measure),
    sprintf(
      "above 0: horizontal lines hold more   below 0: vertical lines   %s",
      if (sum(ok) > n) {
        sprintf("the %d largest of %d pairs", n, sum(ok))
      } else {
        sprintf("%d pairs", n)
      }
    )
  )
  graphics::abline(v = 0, lty = 3, col = "grey40")
  graphics::segments(0, seq_len(n), d[[column]], seq_len(n),
    col = ifelse(d[[column]] < 0, "#D33F6A", "#4A6FE3"), lwd = 4, lend = 1
  )
  graphics::axis(2, at = seq_len(n), labels = d$unit, las = 1,
                 cex.axis = 0.75, tick = FALSE)
  graphics::mtext(.fmt_num(d[[column]], digits), side = 4, at = seq_len(n),
                  las = 1, line = 0.4, cex = 0.7)
  invisible(NULL)
}

#' @rdname bootstrapped
#' @param measure For `plot()`: the measure to draw. `NULL` (default) draws
#'   the first measure of the table.
#' @param ... Not used.
#' @return `plot()` draws the observed value of one measure with its
#'   interval, one row per unit, and returns `NULL` invisibly.
#' @export
plot.dynrqa_bootstrap <- function(x, measure = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  measure <- measure %||% x$measure[1L]
  .check_table_measure(measure, unique(x$measure))
  d <- x[x$measure == measure, , drop = FALSE]
  groups <- if ("group" %in% names(d)) unique(d$group) else character(0)
  member <- if (length(groups)) match(d$group, groups) else 1L
  .plot_intervals(d$unit, d$observed, d$lower, d$upper,
    xlab = measure,
    main = sprintf("%s with bootstrap intervals", measure),
    subtitle = paste0(
      "point: observed   bar: interval from resampled lines",
      if (length(groups) > 1L) {
        paste0("   ", paste(sprintf(
          "%s: %s", c("circle", "triangle", "square", "diamond")[
            (seq_along(groups) - 1L) %% 4L + 1L
          ], groups
        ), collapse = "   "))
      } else {
        ""
      }
    ),
    digits = digits,
    cols = .line_colors[(member - 1L) %% length(.line_colors) + 1L],
    shapes = c(16, 17, 15, 18)[(member - 1L) %% 4L + 1L]
  )
  invisible(NULL)
}

#' @rdname group_measures
#' @param measure For `plot()`: the measure to draw. `NULL` (default) draws
#'   the first measure of the table.
#' @param ... Not used.
#' @return `plot()` draws the mean of one measure in each group with its
#'   interval and returns `NULL` invisibly.
#' @export
plot.dynrqa_groups <- function(x, measure = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  measure <- measure %||% x$measure[1L]
  .check_table_measure(measure, unique(x$measure))
  d <- x[x$measure == measure, , drop = FALSE]
  member <- seq_len(nrow(d))
  .plot_intervals(sprintf("%s (n = %d)", d[[1L]], d$n), d$mean, d$lower,
    d$upper,
    xlab = measure, main = sprintf("%s by group", measure),
    subtitle = "point: mean of the group   bar: bootstrap interval of the mean",
    digits = digits,
    cols = .line_colors[(member - 1L) %% length(.line_colors) + 1L],
    shapes = c(16, 17, 15, 18)[(member - 1L) %% 4L + 1L]
  )
  invisible(NULL)
}

#' @rdname false_neighbors
#' @param x For `plot()`: the table that `false_neighbors()` returned.
#' @param unit For `plot()`: the label of the unit to draw. `NULL` (default)
#'   draws the first unit of the table.
#' @param ... Not used.
#' @return `plot()` draws the percentage of false nearest neighbours of one
#'   unit against the dimension and returns `NULL` invisibly.
#' @export
plot.dynrqa_fnn <- function(x, unit = NULL, ...) {
  label <- .table_unit(x, unit)
  d <- x[x$unit == label, , drop = FALSE]
  .plot_curve_with_mark(d$dimension, d$fnn, NULL,
    xlab = "embedding dimension", ylab = "false nearest neighbours (%)",
    main = sprintf("False nearest neighbours: %s", label),
    subtitle = "neighbours that separate when one more dimension is added"
  )
  invisible(NULL)
}

#' @rdname order_patterns
#' @param x For `plot()`: the table that `order_patterns()` returned.
#' @param unit For `plot()`: the label of the unit to draw. `NULL` (default)
#'   draws the first unit of the table.
#' @param digits For `plot()`: number of decimals of the shares. Default 2.
#' @param ... Not used.
#' @return `plot()` draws the share of each order pattern in one unit and
#'   returns `NULL` invisibly.
#' @export
plot.dynrqa_patterns <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  label <- .table_unit(x, unit)
  p <- x$pattern[x$unit == label]
  p <- p[!is.na(p)]
  .check(length(p) > 0L, sprintf("%s has no patterns to draw.", label),
    class = "dynrqa_nothing_to_plot"
  )
  share <- sort(table(p) / length(p), decreasing = TRUE)
  .plot_bars(names(share), 100 * as.numeric(share), "#0072B2",
    xlab = "share of the windows (%)",
    main = sprintf("Order patterns: %s", label),
    subtitle = sprintf(
      "%d windows, %d patterns occur   permutation entropy %s nats",
      length(p), length(share), .fmt_num(-sum(share * log(share)), digits)
    ),
    digits = digits
  )
  invisible(NULL)
}

#' @rdname window_profile
#' @param x For `plot()`: the table that `window_profile()` returned.
#' @param unit For `plot()`: the label of the pair to draw. `NULL` (default)
#'   draws the first pair of the table.
#' @param ... Not used.
#' @return `plot()` draws the recurrence of one pair in every window and lag
#'   as a grid, with the lag of the highest recurrence of each window
#'   outlined, and returns `NULL` invisibly.
#' @export
plot.dynrqa_window_profile <- function(x, unit = NULL, digits = 2L, ...) {
  digits <- .check_digits(digits)
  label <- .table_unit(x, unit)
  d <- x[x$unit == label, , drop = FALSE]
  m <- tapply(d$recurrence, list(d$window, d$lag), mean)
  span <- unique(d[c("window", "start", "end")])
  rownames(m) <- sprintf("%d-%d", span$start, span$end)[
    match(rownames(m), span$window)
  ]
  peak <- apply(m, 1L, \(v) if (all(is.na(v))) NA_integer_ else which.max(v))
  .plot_grid(m,
    main = sprintf("Diagonal recurrence profile in windows: %s", label),
    subtitle = "recurrence (%) at each lag   outlined: the highest of each window",
    xlab = "window (positions)", ylab = "lag", digits = digits,
    outline = list(x = which(!is.na(peak)), y = peak[!is.na(peak)])
  )
  invisible(NULL)
}
