# Base-graphics drawing helpers. Okabe-Ito colours; every distinction is also
# carried by shape or line type plus a direct label, never by colour alone.

# Line colours: Okabe-Ito without yellow, blue first.
.line_colors <- c(
  "#0072B2", "#D55E00", "#009E73", "#E69F00", "#CC79A7", "#56B4E9",
  "#999999", "#000000"
)

# Title and subtitle of every plot. The subtitle says what the marks are:
# what is circled, dashed, pooled or averaged.
.plot_title <- function(main, subtitle = NULL) {
  graphics::title(main = main, line = 2.1)
  if (!is.null(subtitle)) {
    graphics::mtext(subtitle, side = 3, line = 0.4, cex = 0.8, col = "grey30")
  }
  invisible(NULL)
}

# Recurrence plot; z[j, i] is the recurrence of x[j] (columns, horizontal)
# and y[i] (rows, vertical). Styles:
# - "clean" (default): one colour, square, cells fill the frame, white gaps
#   between cells for short series, measures under the title;
# - "sequence": the sequences along both axes (state tiles named by their
#   first letters up to 40 positions, or the series as a line);
# - "states": "sequence" with each recurrent cell coloured by the state that
#   recurs there, named in the axis tiles.
# `point_size` is the width of one recurrence mark in cells. At 1 the marks
# are the cells themselves; above 1 each recurrence is a square centred on its
# cell and wider than it, so marks of a long series stay visible (neighbouring
# marks then overlap).
.plot_recurrence <- function(z, px, py, style, main, subtitle, xlab, ylab,
                             point_size = 1, state_cols = NULL) {
  n_x <- nrow(z)
  n_y <- ncol(z)
  categorical <- px$kind == "categorical"
  strips <- style != "clean"
  key <- strips && categorical
  # a state has one colour in every unit of the fit; without the colours of
  # the fit, those of the states drawn here
  all_cols <- if (categorical) {
    state_cols %||% .state_palette(c(px$states, py$states))
  }
  pal <- if (categorical) unname(all_cols[as.character(px$states)]) else NA
  k <- length(pal)
  # cells take one colour, unless they take the colour of their state
  ink <- if (key && style != "states") "#4D4D4D" else "#0072B2"
  shown <- if (key) {
    intersect(names(all_cols), c(px$states[px$id], py$states[py$id]))
  }
  right <- if (key) {
    max(graphics::strwidth(c(shown, "state"), units = "inches", cex = 0.8)) /
      graphics::par("csi") + 4
  } else {
    1
  }
  side <- if (strips) 5.4 else 4
  old <- graphics::par(
    mar = c(side, side, 3.6, right), pty = "s", mgp = c(2.2, 0.6, 0)
  )
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  raster <- max(n_x, n_y) > 80
  if (point_size > 1) {
    hit <- which(z, arr.ind = TRUE)
    half <- point_size / 2
    graphics::plot.new()
    graphics::plot.window(
      xlim = c(0.5, n_x + 0.5), ylim = c(0.5, n_y + 0.5),
      xaxs = "i", yaxs = "i"
    )
    graphics::rect(
      hit[, 1L] - half, hit[, 2L] - half, hit[, 1L] + half, hit[, 2L] + half,
      col = if (style == "states") pal[px$id[hit[, 1L]]] else ink,
      border = NA
    )
  } else if (style == "states") {
    cells <- matrix(NA_integer_, n_x, n_y)
    hit <- which(z)
    cells[hit] <- px$id[row(z)[hit]]
    graphics::image(seq_len(n_x), seq_len(n_y), cells,
      col = pal, zlim = c(1, k), axes = FALSE, xlab = "", ylab = "",
      xaxs = "i", yaxs = "i", useRaster = raster
    )
  } else {
    graphics::image(seq_len(n_x), seq_len(n_y), z * 1L,
                    col = c("white", ink), zlim = c(0, 1), axes = FALSE,
                    xlab = "", ylab = "", xaxs = "i", yaxs = "i",
                    useRaster = raster)
  }
  if (max(n_x, n_y) <= 60 && point_size <= 1) {
    graphics::abline(v = 0.5 + 0:n_x, h = 0.5 + 0:n_y, col = "white", lwd = 1.2)
  }
  graphics::box(col = "grey40")
  .plot_title(main, subtitle)
  if (!strips) {
    graphics::axis(1, col = "grey40", tck = -0.015)
    graphics::axis(2, las = 1, col = "grey40", tck = -0.015)
    graphics::mtext(xlab, side = 1, line = 2.4, cex = 0.85)
    graphics::mtext(ylab, side = 2, line = 2.4, cex = 0.85)
    return(invisible(NULL))
  }
  # The sequences lie in the margins of the same panel, so they stay in line
  # with the cells; the axes come after them.
  .rp_strip(px, n_x, n_y, vertical = FALSE, cols = all_cols)
  .rp_strip(py, n_y, n_x, vertical = TRUE, cols = all_cols)
  graphics::axis(1, line = 2.1, col = NA, col.ticks = "grey40", tck = -0.012)
  graphics::axis(2, line = 2.1, col = NA, col.ticks = "grey40", tck = -0.012,
                 las = 1)
  graphics::mtext(xlab, side = 1, line = 4.2, cex = 0.85)
  graphics::mtext(ylab, side = 2, line = 4.3, cex = 0.85)
  if (key) {
    graphics::legend(n_x + 0.5 + 0.03 * n_x, n_y + 0.5,
      legend = shown, fill = all_cols[shown], border = NA, bty = "n",
      xpd = NA, cex = 0.8, title = "state", title.adj = 0
    )
  }
  invisible(NULL)
}

# Unthresholded plots of one continuous unit; m[j, i] belongs to x[j]
# (horizontal) and y[i] (vertical). Every cell is coloured in distinct steps,
# so no radius is involved in the picture.
# - "distance": the distance between the two time points, darkest where they
#   are closest;
# - "difference": x[j] - y[i], white where the two are nearly equal, blue
#   where the horizontal time point is higher, red where it is lower.
# `scale` places the steps: "rank" at shares of all cells (`breaks` in
# percent; the share of cells below a distance is the recurrence rate that
# distance would give as a radius), "linear" at values (`breaks` in the units
# of the plot). The difference plot steps on the size of the difference, the
# same on both sides. Cells with a missing value are grey.
.default_breaks <- c(5, 10, 25, 50, 75, 90)
.distance_colors <- c("#0072B2", "#56B4E9", "#FFFFFF")
.difference_colors <- c("#D33F6A", "#FFFFFF", "#4A6FE3")

.plot_unthresholded <- function(m, style, scale, breaks, colors, digits,
                                main, subtitle, xlab, ylab) {
  n_x <- nrow(m)
  n_y <- ncol(m)
  size <- abs(m)
  cuts <- .step_cuts(size, scale, breaks, digits)
  # findInterval() returns a plain vector: keep the layout of the plot
  # a cell at a cut belongs to the step below it, as a distance equal to
  # the radius is recurrent
  # the same rounding margin as the recurrence test and the key
  step <- array(
    findInterval(size, cuts$at * (1 + .tie_margin), left.open = TRUE), dim(m)
  )
  n_steps <- length(cuts$at)
  if (style == "distance") {
    cells <- step + 1L
    pal <- grDevices::colorRampPalette(
      colors %||% .distance_colors,
      space = "Lab"
    )(n_steps + 1L)
    key_labels <- cuts$labels
    key_title <- cuts$title
  } else {
    cells <- sign(m) * step + n_steps + 1L
    pal <- grDevices::colorRampPalette(
      colors %||% .difference_colors,
      space = "Lab"
    )(2L * n_steps + 1L)
    key_title <- "value"
    key_labels <- c(
      paste0("-", rev(.fmt_num(cuts$at, digits))), .fmt_num(cuts$at, digits)
    )
  }
  storage.mode(cells) <- "integer"
  old <- graphics::par(mar = c(4, 4, 3.6, 7), pty = "s", mgp = c(2.2, 0.6, 0))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot.new()
  graphics::plot.window(
    xlim = c(0.5, n_x + 0.5), ylim = c(0.5, n_y + 0.5),
    xaxs = "i", yaxs = "i"
  )
  graphics::rect(0.5, 0.5, n_x + 0.5, n_y + 0.5, col = "grey85", border = NA)
  graphics::image(seq_len(n_x), seq_len(n_y), cells,
    col = pal, zlim = c(1, length(pal)), add = TRUE,
    useRaster = max(n_x, n_y) > 80
  )
  # A plot small enough to read cell by cell shows its numbers.
  if (max(n_x, n_y) <= 20L) {
    graphics::text(row(m), col(m), labels = .fmt_num(m, digits), cex = 0.6)
  }
  graphics::box(col = "grey40")
  graphics::axis(1, col = "grey40", tck = -0.015)
  graphics::axis(2, las = 1, col = "grey40", tck = -0.015)
  graphics::mtext(xlab, side = 1, line = 2.4, cex = 0.85)
  graphics::mtext(ylab, side = 2, line = 2.4, cex = 0.85)
  .plot_title(main, subtitle)
  .colour_key(pal, key_labels, key_title, n_x, n_y)
  invisible(NULL)
}

# Where the colour steps fall on the sizes `v`, with the labels of the key.
# Rank steps are quantiles of all cells; equal quantiles (tied values)
# collapse into one step. Each is labelled with the share of all cells at
# or below it, which with ties can differ from the percentage asked for.
.step_cuts <- function(v, scale, breaks, digits) {
  cells <- length(v)
  v <- v[is.finite(v)]
  .check(length(v) > 0L, "Every pair has a missing value: nothing to colour.",
    class = "dynrqa_constant_series"
  )
  if (scale == "rank") {
    pct <- breaks %||% .default_breaks
    .check(
      is.numeric(pct) && length(pct) >= 1L && !anyNA(pct) &&
        all(pct > 0 & pct < 100) && !is.unsorted(pct, strictly = TRUE),
      paste(
        "With scale = \"rank\", `breaks` are increasing percentages",
        "between 0 and 100."
      )
    )
    at <- as.numeric(stats::quantile(v, pct / 100, names = FALSE))
    at <- at[!duplicated(at) & at > 0]
    .check(length(at) > 0L,
      paste(
        "Too many pairs share one value to place rank steps:",
        "use scale = \"linear\" with `breaks`."
      ),
      class = "dynrqa_constant_series"
    )
    # the share of all cells at or below the cut: the recurrence rate that
    # cut would give as a radius
    below <- vapply(
      at, \(a) 100 * sum(.within_radius(v, a)) / cells, numeric(1)
    )
    return(list(
      at = at,
      labels = sprintf(
        "%s%%  %s", format(round(below, 1), trim = TRUE),
        .fmt_num(at, digits)
      ),
      title = "share  value"
    ))
  }
  top <- max(v)
  .check(!is.null(breaks) || top > 0,
    "Every pair has the same value: give `breaks` to colour it.",
    class = "dynrqa_constant_series"
  )
  at <- breaks %||% (top * seq_len(6L) / 7)
  .check(
    is.numeric(at) && length(at) >= 1L && all(is.finite(at)) &&
      all(at > 0) && !is.unsorted(at, strictly = TRUE),
    "With scale = \"linear\", `breaks` are increasing finite positive values."
  )
  list(at = at, labels = .fmt_num(at, digits), title = "value")
}

# TRUE when every element names a colour R can draw.
.are_colours <- function(x) {
  all(vapply(x, \(col) {
    # col2rgb() stops on an unknown name: that stop is the answer here
    tryCatch(is.matrix(grDevices::col2rgb(col)), error = \(e) FALSE)
  }, logical(1)))
}

# Stepped colour key in the right margin of the current plot: one box per
# colour, the boundaries between boxes labelled.
.colour_key <- function(pal, labels, title, n_x, n_y) {
  left <- n_x + 0.5 + 0.04 * n_x
  right <- left + 0.04 * n_x
  low <- 0.5 + 0.15 * n_y
  high <- 0.5 + 0.85 * n_y
  edges <- seq(low, high, length.out = length(pal) + 1L)
  graphics::rect(left, edges[-length(edges)], right, edges[-1L],
    col = pal, border = "grey40", lwd = 0.5, xpd = NA
  )
  inner <- edges[-c(1L, length(edges))]
  graphics::text(right, inner, labels = labels, pos = 4, cex = 0.7, xpd = NA)
  graphics::text(left, high + 0.03 * n_y,
    labels = title, adj = c(0, 0), cex = 0.7, xpd = NA, col = "grey30"
  )
  invisible(NULL)
}

# Black text on light fills, white on dark.
.ink_for <- function(fill) {
  rgb <- grDevices::col2rgb(fill) / 255
  luminance <- 0.299 * rgb[1L, ] + 0.587 * rgb[2L, ] + 0.114 * rgb[3L, ]
  ifelse(luminance > 0.6, "black", "white")
}

# One sequence in the margin of the recurrence plot, 1.5 lines thick: state
# tiles (named up to 40 positions) or the series as a line. `n` positions run
# along the strip; `n_other` is the extent of the other axis.
.rp_strip <- function(p, n, n_other, vertical, cols) {
  across <- if (vertical) 1L else 2L
  line <- graphics::par("mai")[1L] / graphics::par("mar")[1L]
  per_line <- line * n_other / graphics::par("pin")[across]
  near <- 0.5 - 0.35 * per_line
  far <- 0.5 - 1.85 * per_line
  at <- seq_len(n)
  if (p$kind == "categorical") {
    fill <- unname(cols[as.character(p$states)])[p$id]
    if (vertical) {
      graphics::rect(far, at - 0.5, near, at + 0.5, col = fill, border = NA,
                     xpd = NA)
    } else {
      graphics::rect(at - 0.5, far, at + 0.5, near, col = fill, border = NA,
                     xpd = NA)
    }
    if (n <= 40) {
      lab <- substr(p$states[p$id], 1L, 3L)
      lab[is.na(lab)] <- ""
      ink <- .ink_for(ifelse(is.na(fill), "white", fill))
      middle <- (near + far) / 2
      if (vertical) {
        graphics::text(middle, at, lab, cex = 0.55, col = ink, font = 2,
                       xpd = NA)
      } else {
        graphics::text(at, middle, lab, cex = 0.55, col = ink, font = 2,
                       srt = 90, xpd = NA)
      }
    }
    return(invisible(NULL))
  }
  v <- p$v[, 1L]
  limits <- range(v, na.rm = TRUE)
  share <- if (diff(limits) > 0) (v - limits[1L]) / diff(limits) else 0.5
  height <- far + share * (near - far)
  if (vertical) {
    graphics::lines(height, at, col = "grey30", xpd = NA)
  } else {
    graphics::lines(at, height, col = "grey30", xpd = NA)
  }
  invisible(NULL)
}

# Line-length distribution: diagonal (solid, circles) and vertical (dashed,
# triangles), each labelled at its last point; the minimum lengths dotted.
.plot_line_lengths <- function(lines, min_diag, min_vert, main) {
  # checked before aggregate(), which fails on zero rows with a base error
  .check(!is.null(lines) && nrow(lines) > 0L, "There are no lines to draw.",
    class = "dynrqa_nothing_to_plot"
  )
  pooled <- stats::aggregate(count ~ type + length, data = lines, FUN = sum)
  types <- intersect(c("diagonal", "vertical"), unique(pooled$type))
  style <- list(
    diagonal = list(col = .okabe_ito[5], lty = 1, pch = 16),
    vertical = list(col = .okabe_ito[6], lty = 2, pch = 17)
  )
  old <- graphics::par(mar = c(4.5, 4.5, 3, 6))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(range(pooled$length), range(c(1, pooled$count)),
    type = "n",
    log = "y", xlab = "line length", ylab = "number of lines (log)",
    main = main, las = 1
  )
  graphics::abline(
    v = c(min_diag, min_vert) - 0.5, lty = 3, col = .okabe_ito[8]
  )
  lapply(types, \(tp) {
    d <- pooled[pooled$type == tp, , drop = FALSE]
    d <- d[order(d$length), , drop = FALSE]
    st <- style[[tp]]
    graphics::lines(d$length, d$count, col = st$col, lty = st$lty, lwd = 1.5)
    graphics::points(d$length, d$count, col = st$col, pch = st$pch)
    graphics::text(max(d$length), d$count[nrow(d)],
      labels = tp, pos = 4,
      col = st$col, xpd = TRUE, cex = 0.9
    )
  })
  invisible(NULL)
}

# One measure across units: points per group (colour and shape per group,
# blue first; the group and its size named on the axis), group median as a
# horizontal bar. Offsets are deterministic.
.plot_metric_strip <- function(values, group, measure, main) {
  .check(any(is.finite(values)),
    sprintf("%s is not defined for any unit: nothing to draw.", measure),
    class = "dynrqa_nothing_to_plot"
  )
  group <- if (is.null(group)) {
    rep("all units", length(values))
  } else {
    as.character(group)
  }
  group[is.na(group)] <- "(no group)"
  levels <- sort(unique(group))
  pos <- match(group, levels)
  rank_in_group <- stats::ave(seq_along(values), pos, FUN = seq_along)
  size <- stats::ave(seq_along(values), pos, FUN = length)
  offset <- ((rank_in_group - 0.5) / size - 0.5) * 0.6
  shapes <- rep(c(16, 17, 15, 18, 1, 2, 0, 5), length.out = length(levels))
  cols <- rep(.line_colors, length.out = length(levels))
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(pos + offset, values,
    pch = shapes[pos], cex = 1.2,
    col = grDevices::adjustcolor(cols[pos], alpha.f = 0.7),
    xlim = c(0.5, length(levels) + 0.5), xaxt = "n", xlab = "",
    ylab = measure, main = "", las = 1
  )
  .plot_title(main, "bar: median of the group")
  graphics::axis(1,
    at = seq_along(levels),
    labels = sprintf("%s (n = %d)", levels, tabulate(pos, length(levels)))
  )
  med <- vapply(
    seq_along(levels), \(g) stats::median(values[pos == g], na.rm = TRUE),
    numeric(1)
  )
  at <- seq_along(levels)
  graphics::segments(at - 0.35, med, at + 0.35, med, lwd = 3, col = "black")
  invisible(NULL)
}

# Heatmap with the value printed in every cell (diverging scale, white at 0).
.plot_heatmap <- function(w, main, xlab, ylab, digits) {
  n <- nrow(w)
  # Undefined edges (NA weights) are left blank; an all-undefined team gets
  # a unit scale instead of max() of an empty set.
  finite_w <- abs(w[is.finite(w)])
  lim <- if (length(finite_w) && max(finite_w) > 0) max(finite_w) else 1
  ramp <- grDevices::colorRampPalette(c("#D33F6A", "white", "#4A6FE3"))(101)
  # The margins follow the longest label, so the axis titles clear the names.
  label_lines <- function(labels) {
    max(graphics::strwidth(labels, units = "inches")) / graphics::par("csi")
  }
  below <- label_lines(colnames(w)) + 1.5
  beside <- label_lines(rownames(w)) + 1.5
  old <- graphics::par(mar = c(below + 1.8, beside + 1.8, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::image(
    x = seq_len(n), y = seq_len(n), z = t(w)[, rev(seq_len(n)), drop = FALSE],
    col = ramp, zlim = c(-lim, lim), axes = FALSE, xlab = "",
    ylab = "", main = main
  )
  graphics::axis(1, at = seq_len(n), labels = colnames(w), las = 2)
  graphics::axis(2, at = seq_len(n), labels = rev(rownames(w)), las = 1)
  graphics::mtext(xlab, side = 1, line = below)
  graphics::mtext(ylab, side = 2, line = beside)
  cells <- expand.grid(col = seq_len(n), row = seq_len(n))
  graphics::text(cells$col, n + 1 - cells$row,
    labels = .fmt_num(w[cbind(cells$row, cells$col)], digits), cex = 0.75
  )
  graphics::box()
  invisible(NULL)
}

# Diagonal recurrence profile: recurrence by lag, chance as a dashed line,
# the peak marked and labelled.
.plot_profile <- function(lag, recurrence, chance, peak_lag, main, xlab,
                          digits) {
  old <- graphics::par(mar = c(4.5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  yr <- range(c(recurrence, chance), na.rm = TRUE)
  graphics::plot(lag, recurrence,
    type = "b", pch = 16, col = .okabe_ito[5],
    ylim = yr + c(0, 0.08) * diff(yr), xlab = xlab,
    ylab = "recurrence (% of diagonal)", main = main, las = 1
  )
  graphics::abline(h = chance, lty = 2, col = .okabe_ito[8])
  graphics::text(min(lag), chance,
    labels = "chance", pos = 3, cex = 0.8,
    col = .okabe_ito[8]
  )
  graphics::abline(v = 0, lty = 3, col = .okabe_ito[8])
  peak_y <- recurrence[match(peak_lag, lag)]
  graphics::points(peak_lag, peak_y, pch = 1, cex = 2, col = .okabe_ito[6])
  graphics::text(peak_lag, peak_y,
    pos = 3, col = .okabe_ito[6], cex = 0.85,
    labels = sprintf("peak lag %d (%s)", peak_lag, .fmt_num(peak_y, digits))
  )
  invisible(NULL)
}

# Lines over a shared axis. `series`: named list of two-column data frames
# (x, y). `ids`: the position of each series among all units of the result,
# so a unit keeps its colour when others are left out. Up to eight series:
# colour + line type (+ shape), named in ink at the line ends, in the right
# margin. More: thin grey lines plus their labelled mean. `band` (x, lower,
# upper) is a shaded interval, `reference` a dashed horizontal line, `mark`
# (x, y) a circled point; the subtitle says what each is.
.plot_trajectories <- function(series, measure, xlab, main, points = FALSE,
                               subtitle = NULL, ids = seq_along(series),
                               band = NULL, reference = NULL, mark = NULL) {
  series <- Filter(\(d) nrow(d) > 0L, series)
  .check(length(series) > 0L, "There is nothing to draw.",
    class = "dynrqa_nothing_to_plot"
  )
  all_x <- unlist(lapply(series, `[[`, 1L))
  all_y <- unlist(lapply(series, `[[`, 2L))
  .check(any(is.finite(all_y)),
    sprintf("%s is not defined anywhere: nothing to draw.", measure),
    class = "dynrqa_nothing_to_plot"
  )
  all_y <- c(all_y, band$lower, band$upper, reference)
  many <- length(series) > length(.line_colors)
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, if (length(series) > 1L) 6 else 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(range(all_x, na.rm = TRUE), range(all_y, na.rm = TRUE),
    type = "n", xlab = xlab, ylab = measure, las = 1, main = ""
  )
  note <- if (many) {
    sprintf("%d units in grey, their mean in black", length(series))
  }
  .plot_title(main, if (!is.null(c(subtitle, note))) {
    paste(c(subtitle, note), collapse = "   ")
  })
  if (!is.null(band)) {
    ok <- is.finite(band$lower) & is.finite(band$upper)
    graphics::polygon(
      c(band$x[ok], rev(band$x[ok])), c(band$lower[ok], rev(band$upper[ok])),
      col = grDevices::adjustcolor("#56B4E9", alpha.f = 0.3), border = NA
    )
  }
  if (!is.null(reference)) {
    graphics::abline(h = reference, lty = 2, col = "grey40")
  }
  # names at the line ends, moved apart when two lines end close together
  end_labels <- \(ds, labels) {
    at <- vapply(ds, \(d) {
      v <- d[[2L]][!is.na(d[[2L]])]
      if (length(v)) v[length(v)] else NA_real_
    }, numeric(1))
    ok <- !is.na(at)
    graphics::text(graphics::par("usr")[2L],
      .spread_apart(at[ok], 0.95 * graphics::par("cxy")[2L]),
      labels = paste0(" ", labels[ok]), adj = c(0, 0.5), col = "#222222",
      cex = 0.8, xpd = NA
    )
  }
  if (many) {
    lapply(series, \(d) graphics::lines(d[[1L]], d[[2L]], col = "grey80"))
    pooled <- do.call(rbind, lapply(series, \(d) {
      stats::setNames(d, c("x", "y"))
    }))
    m <- stats::aggregate(y ~ x, data = pooled, FUN = mean)
    graphics::lines(m$x, m$y, lwd = 2.5, col = "black")
    end_labels(list(m), "mean")
    return(invisible(NULL))
  }
  shapes <- c(16, 17, 15, 18, 1, 2, 0, 5)
  Map(\(d, i) {
    col <- .line_colors[(i - 1L) %% length(.line_colors) + 1L]
    graphics::lines(d[[1L]], d[[2L]],
      col = col, lty = (i - 1L) %% 6L + 1L, lwd = 1.8
    )
    if (points) {
      graphics::points(d[[1L]], d[[2L]],
        col = col, pch = shapes[(i - 1L) %% 8L + 1L]
      )
    }
  }, series, ids)
  if (length(series) > 1L) end_labels(series, names(series))
  if (!is.null(mark)) {
    graphics::points(mark$x, mark$y, pch = 1, cex = 2.4, lwd = 2,
                     col = "#222222")
  }
  invisible(NULL)
}

# Positions at least `gap` apart, in the same order, centred where they were.
.spread_apart <- function(y, gap) {
  o <- order(y)
  moved <- Reduce(\(prev, cur) max(cur, prev + gap), y[o], accumulate = TRUE)
  y[o] <- moved - (mean(moved) - mean(y[o]))
  y
}

# Null distribution with the observed value marked. Few distinct values (a
# short series, a count measure) get one bar per value, so that no bin hides
# a gap; otherwise 30 bins. The subtitle names the mark, p and the count.
.plot_null <- function(null, observed, main, xlab, p, digits) {
  null <- null[is.finite(null)]
  .check(length(null) > 0L, "No surrogate defines this measure.",
    class = "dynrqa_nothing_to_plot"
  )
  # An undefined observed value still leaves a null worth seeing: draw it
  # without the mark and say so.
  marked <- length(observed) == 1L && is.finite(observed)
  span <- range(c(null, if (marked) observed))
  distinct <- sort(unique(null))
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  if (length(distinct) <= 30L) {
    counts <- tabulate(match(null, distinct))
    width <- if (length(distinct) > 1L) 0.7 * min(diff(distinct)) else 1
    graphics::plot(span + c(-1, 1) * width, c(0, max(counts)),
      type = "n", xlab = xlab, ylab = "number of surrogates", las = 1,
      main = ""
    )
    graphics::rect(distinct - width / 2, 0, distinct + width / 2, counts,
      col = "#56B4E9", border = "white"
    )
    how <- sprintf("%d distinct values", length(distinct))
  } else {
    # at floating-point extremes the 31 breaks can collapse into fewer
    breaks <- unique(seq(span[1L], span[2L], length.out = 31L))
    if (length(breaks) < 2L) breaks <- 10L
    graphics::hist(null,
      breaks = breaks, col = "#56B4E9", border = "white", main = "",
      xlab = xlab, ylab = "number of surrogates", las = 1, xlim = span
    )
    graphics::box()
    how <- "30 bins"
  }
  if (marked) {
    graphics::abline(v = observed, col = "#D55E00", lwd = 2, lty = 2)
  }
  .plot_title(main, if (marked) {
    sprintf(
      "dashed: observed %s   p = %s   %d surrogates, %s",
      .fmt_num(observed, digits), format(p), length(null), how
    )
  } else {
    "observed value undefined: no mark, no test"
  })
  invisible(NULL)
}

# Every measure of one unit against its null: the observed value in standard
# deviations of the surrogates, the band of 1.96 SD shaded, a filled point
# when p < .05, p in a right-hand column. `tests`: the unit's rows of the
# tests table; `null`: its surrogates x measures matrix; `adjusted`: use the
# p-values adjusted over the units (a result with several units).
.plot_null_measures <- function(tests, null, main, adjusted) {
  draws <- null[, tests$measure, drop = FALSE]
  z <- (tests$observed - colMeans(draws, na.rm = TRUE)) /
    apply(draws, 2L, stats::sd, na.rm = TRUE)
  ok <- is.finite(z)
  .check(any(ok), "No measure has a defined null to draw.",
    class = "dynrqa_nothing_to_plot"
  )
  n <- nrow(tests)
  y <- rev(seq_len(n))
  lim <- max(3, abs(z[ok])) * 1.08
  p <- if (adjusted) tests$p_adjusted else tests$p
  sig <- !is.na(p) & p < 0.05
  old <- graphics::par(mar = c(4.5, 6, 3.6, 6))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(c(-lim, lim), c(0.5, n + 0.5),
    type = "n", yaxt = "n", ylab = "", main = "", las = 1,
    xlab = "observed value, in standard deviations of the surrogates"
  )
  .plot_title(main, sprintf(
    "band: within 1.96 SD   filled: p < .05%s   %d of %d measures defined",
    if (adjusted) " (adjusted over the units)" else "", sum(ok), n
  ))
  graphics::rect(-1.96, 0.5, 1.96, n + 0.5,
    col = grDevices::adjustcolor("#56B4E9", alpha.f = 0.25), border = NA
  )
  graphics::abline(v = 0, lty = 3, col = "grey40")
  graphics::segments(0, y[ok], z[ok], y[ok], col = "#0072B2", lwd = 1.5)
  graphics::points(z[ok], y[ok],
    pch = ifelse(sig[ok], 16, 21), col = "#0072B2", bg = "white", cex = 1.4
  )
  graphics::axis(2, at = y, labels = tests$measure, las = 1, cex.axis = 0.85)
  # each p-value as it is: never rounded, no zeros added
  graphics::mtext(ifelse(is.na(p), "NA", vapply(p, format, character(1))),
    side = 4, at = y, las = 1, line = 0.5, cex = 0.7
  )
  graphics::mtext(if (adjusted) "p (adjusted)" else "p",
    side = 4, at = n + 0.9, las = 1, line = 0.5, cex = 0.7, font = 2
  )
  graphics::box()
  invisible(NULL)
}

# Forest of estimates with intervals: the interval as a bar, a filled marker
# when significant, the estimate and p in right-hand columns. The subtitle
# says what the bar and the filled marker are.
.plot_forest <- function(labels, estimate, lower, upper, significant, p,
                         digits, xlab, main, subtitle, estimate_label) {
  n <- length(labels)
  y <- rev(seq_len(n))
  lim <- range(c(0, lower, upper, estimate), na.rm = TRUE)
  old <- graphics::par(
    mar = c(4.5, max(6, max(nchar(labels)) * 0.55), 3.6, 9)
  )
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(lim, c(0.5, n + 0.5),
    type = "n", yaxt = "n", xlab = xlab, ylab = "", main = "", las = 1
  )
  .plot_title(main, subtitle)
  graphics::abline(v = 0, lty = 3, col = "grey40")
  graphics::segments(lower, y, upper, y, lwd = 2, col = "#0072B2")
  sig <- !is.na(significant) & significant
  graphics::points(estimate, y,
    pch = ifelse(sig, 16, 21), col = "#0072B2", bg = "white", cex = 1.4
  )
  graphics::axis(2, at = y, labels = labels, las = 1, cex.axis = 0.85)
  graphics::mtext(.fmt_num(estimate, digits),
    side = 4, at = y, las = 1, line = 0.5, cex = 0.7
  )
  graphics::mtext(estimate_label,
    side = 4, at = n + 0.9, las = 1, line = 0.5, cex = 0.7, font = 2
  )
  # each p-value as it is: never rounded, no zeros added
  graphics::mtext(ifelse(is.na(p), "NA", vapply(p, format, character(1))),
    side = 4, at = y, las = 1, line = 3.2, cex = 0.7
  )
  graphics::mtext("p (BH)",
    side = 4, at = n + 0.9, las = 1, line = 3.2, cex = 0.7, font = 2
  )
  invisible(NULL)
}

# A curve against an integer axis with one circled point (the chosen delay
# or dimension). The subtitle names the circled point and its value.
.plot_curve_with_mark <- function(at, value, mark, xlab, ylab, main,
                                  subtitle) {
  keep <- is.finite(at) & is.finite(value)
  .check(any(keep),
    sprintf("%s is not defined anywhere: nothing to draw.", ylab),
    class = "dynrqa_nothing_to_plot"
  )
  old <- graphics::par(mar = c(4.5, 4.5, 3.6, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(at[keep], value[keep],
    type = "b", pch = 16, col = "#0072B2", lwd = 1.5,
    xlab = xlab, ylab = ylab, las = 1, main = ""
  )
  .plot_title(main, subtitle)
  y <- if (isTRUE(is.finite(mark))) value[match(mark, at)] else NA_real_
  if (isTRUE(is.finite(y))) {
    graphics::points(mark, y, pch = 1, cex = 2.4, col = "#D55E00", lwd = 2)
  }
  invisible(NULL)
}

# Recurrence plot coloured by the structure each recurrent point belongs to:
# a diagonal line of at least `min_diag`, a vertical line of at least
# `min_vert`, both, or neither (isolated). These are the points that DET and
# LAM count. z[j, i]: x[j] horizontal, y[i] vertical.
.structure_colors <- c(
  "diagonal line" = "#0072B2", "vertical line" = "#D55E00",
  "both" = "#CC79A7", "isolated" = "#999999"
)

.long_runs <- function(v, min_len) {
  r <- rle(v)
  rep(r$values & r$lengths >= min_len, r$lengths)
}

.plot_structure <- function(z, min_diag, min_vert, main, subtitle, xlab,
                            ylab, point_size = 1) {
  n_x <- nrow(z)
  n_y <- ncol(z)
  f <- col(z) - row(z)
  in_diag <- unsplit(lapply(split(z, f), .long_runs, min_len = min_diag), f)
  dim(in_diag) <- dim(z)
  in_vert <- t(apply(z, 1L, .long_runs, min_len = min_vert))
  cells <- matrix(NA_integer_, n_x, n_y)
  cells[z] <- 4L
  cells[z & in_vert] <- 2L
  cells[z & in_diag] <- 1L
  cells[z & in_diag & in_vert] <- 3L
  pal <- unname(.structure_colors)
  old <- graphics::par(mar = c(4, 4, 3.6, 9), pty = "s", mgp = c(2.2, 0.6, 0))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  if (point_size > 1) {
    # isolated points first, so that the lines stay on top
    hit <- which(!is.na(cells), arr.ind = TRUE)
    code <- cells[hit]
    back <- order(code, decreasing = TRUE)
    half <- point_size / 2
    graphics::plot.new()
    graphics::plot.window(
      xlim = c(0.5, n_x + 0.5), ylim = c(0.5, n_y + 0.5),
      xaxs = "i", yaxs = "i"
    )
    graphics::rect(
      hit[back, 1L] - half, hit[back, 2L] - half,
      hit[back, 1L] + half, hit[back, 2L] + half,
      col = pal[code[back]], border = NA
    )
  } else {
    graphics::image(seq_len(n_x), seq_len(n_y), cells,
      col = pal, zlim = c(1, length(pal)), axes = FALSE, xlab = "",
      ylab = "", xaxs = "i", yaxs = "i", useRaster = max(n_x, n_y) > 80
    )
  }
  if (max(n_x, n_y) <= 60 && point_size <= 1) {
    graphics::abline(v = 0.5 + 0:n_x, h = 0.5 + 0:n_y, col = "white", lwd = 1.2)
  }
  graphics::box(col = "grey40")
  graphics::axis(1, col = "grey40", tck = -0.015)
  graphics::axis(2, las = 1, col = "grey40", tck = -0.015)
  graphics::mtext(xlab, side = 1, line = 2.4, cex = 0.85)
  graphics::mtext(ylab, side = 2, line = 2.4, cex = 0.85)
  .plot_title(main, subtitle)
  share <- 100 * tabulate(cells[!is.na(cells)], 4L) / sum(!is.na(cells))
  graphics::legend(n_x + 0.5 + 0.04 * n_x, n_y + 0.5,
    legend = sprintf("%s  %s%%", names(.structure_colors), .fmt_num(share, 1L)),
    fill = pal, border = "grey40", bty = "n", xpd = NA, cex = 0.8,
    title = "point is part of", title.adj = 0
  )
  invisible(NULL)
}
