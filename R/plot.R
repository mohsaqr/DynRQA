# Base-graphics drawing helpers. Okabe-Ito colours; every distinction is also
# carried by shape or line type plus a direct label, never by colour alone.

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
                             point_size = 1) {
  n_x <- nrow(z)
  n_y <- ncol(z)
  k <- if (px$kind == "categorical") length(px$states) else 1L
  pal <- .rp_palette(k)
  strips <- style != "clean"
  if (strips) {
    # layout() replaces the caller's panels; put them back afterwards
    panels <- graphics::par("mfrow")
    graphics::layout(matrix(c(2, 1, 0, 3), 2, byrow = TRUE),
                     widths = c(0.09, 1), heights = c(1, 0.09))
    on.exit(graphics::par(mfrow = panels), add = TRUE)
  }
  old <- graphics::par(
    mar = if (strips) c(0.4, 0.4, 3.4, 1) else c(4, 4, 3.4, 1),
    pty = "s", mgp = c(2.2, 0.6, 0)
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
      col = if (style == "states") pal[px$id[hit[, 1L]]] else "#0072B2",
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
                    col = c("white", "#0072B2"), zlim = c(0, 1), axes = FALSE,
                    xlab = "", ylab = "", xaxs = "i", yaxs = "i",
                    useRaster = raster)
  }
  if (max(n_x, n_y) <= 60 && point_size <= 1) {
    graphics::abline(v = 0.5 + 0:n_x, h = 0.5 + 0:n_y, col = "white", lwd = 1.2)
  }
  graphics::box(col = "grey40")
  if (!strips) {
    graphics::axis(1, col = "grey40", tck = -0.015)
    graphics::axis(2, las = 1, col = "grey40", tck = -0.015)
    graphics::mtext(xlab, side = 1, line = 2.4, cex = 0.85)
    graphics::mtext(ylab, side = 2, line = 2.4, cex = 0.85)
  }
  graphics::title(main = main, line = 1.9, cex.main = 1.05, font.main = 1)
  graphics::mtext(subtitle, side = 3, line = 0.6, cex = 0.8, col = "grey30")
  if (strips) {
    .rp_strip(py, n_y, vertical = TRUE, pal = pal, k = k)
    .rp_strip(px, n_x, vertical = FALSE, pal = pal, k = k)
  }
  invisible(NULL)
}

# Okabe-Ito colours for states, blue first.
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
  old <- graphics::par(mar = c(4, 4, 3.4, 7), pty = "s", mgp = c(2.2, 0.6, 0))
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
  graphics::title(main = main, line = 1.9, cex.main = 1.05, font.main = 1)
  graphics::mtext(subtitle, side = 3, line = 0.6, cex = 0.8, col = "grey30")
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

.rp_palette <- function(k) {
  rep(.okabe_ito[c(5, 6, 3, 1, 7, 2, 4, 8)], length.out = k)
}

# Black text on light fills, white on dark.
.ink_for <- function(fill) {
  rgb <- grDevices::col2rgb(fill) / 255
  luminance <- 0.299 * rgb[1L, ] + 0.587 * rgb[2L, ] + 0.114 * rgb[3L, ]
  ifelse(luminance > 0.6, "black", "white")
}

# One axis strip: state tiles (named up to 40 positions) or the series.
.rp_strip <- function(p, n, vertical, pal, k) {
  margins <- if (vertical) c(0.4, 0.4, 3.4, 0.4) else c(0.4, 0.4, 0.4, 1)
  graphics::par(mar = margins, pty = "m")
  at <- seq_len(n)
  if (p$kind == "categorical") {
    ids <- p$id
    if (vertical) {
      graphics::image(1, at, t(ids), col = pal, zlim = c(1, k), axes = FALSE,
                      xlab = "", ylab = "", yaxs = "i")
    } else {
      graphics::image(at, 1, matrix(ids), col = pal, zlim = c(1, k),
                      axes = FALSE, xlab = "", ylab = "", xaxs = "i")
    }
    if (n <= 40) {
      lab <- substr(p$states[ids], 1L, 3L)
      lab[is.na(lab)] <- ""
      ink <- .ink_for(ifelse(is.na(ids), "white", pal[ids]))
      if (vertical) {
        graphics::text(1, at, lab, cex = 0.55, col = ink, font = 2)
      } else {
        graphics::text(at, 1, lab, cex = 0.55, col = ink, font = 2, srt = 90)
      }
    }
    return(invisible(NULL))
  }
  v <- p$v[, 1L]
  if (vertical) {
    graphics::plot(v, at, type = "l", axes = FALSE, xlab = "", ylab = "",
                   yaxs = "i", col = "grey30")
  } else {
    graphics::plot(at, v, type = "l", axes = FALSE, xlab = "", ylab = "",
                   xaxs = "i", col = "grey30")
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

# One measure across units: points per group (shape per group, group named
# on the axis), group median as a horizontal bar. Offsets are deterministic.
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
  cols <- rep(.okabe_ito, length.out = length(levels))
  old <- graphics::par(mar = c(4.5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(pos + offset, values,
    pch = shapes[pos],
    col = grDevices::adjustcolor(cols[pos], alpha.f = 0.6),
    xlim = c(0.5, length(levels) + 0.5), xaxt = "n", xlab = "",
    ylab = measure, main = main, las = 1
  )
  graphics::axis(1, at = seq_along(levels), labels = levels)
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
  old <- graphics::par(mar = c(5, 6, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::image(
    x = seq_len(n), y = seq_len(n), z = t(w)[, rev(seq_len(n)), drop = FALSE],
    col = ramp, zlim = c(-lim, lim), axes = FALSE, xlab = xlab,
    ylab = "", main = main
  )
  graphics::axis(1, at = seq_len(n), labels = colnames(w), las = 2)
  graphics::axis(2, at = seq_len(n), labels = rev(rownames(w)), las = 1)
  graphics::mtext(ylab, side = 2, line = 4.5)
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
# (x, y). Up to eight series: colour + line type (+ shape) + a direct label
# at each line's end. More: thin grey lines plus their labelled mean.
.plot_trajectories <- function(series, measure, xlab, main, points = FALSE) {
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
  old <- graphics::par(mar = c(4.5, 4.5, 3, 7))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(range(all_x, na.rm = TRUE), range(all_y, na.rm = TRUE),
    type = "n", xlab = xlab, ylab = measure, main = main, las = 1
  )
  label_end <- \(d, label, col) {
    last <- max(which(!is.na(d[[2L]])), 0L)
    if (last > 0L) {
      graphics::text(d[[1L]][last], d[[2L]][last],
        labels = label, pos = 4,
        col = col, cex = 0.8, xpd = TRUE
      )
    }
  }
  if (length(series) <= 8L) {
    Map(\(d, i, label) {
      col <- .okabe_ito[i]
      graphics::lines(d[[1L]], d[[2L]], col = col, lty = i, lwd = 1.6)
      if (points) graphics::points(d[[1L]], d[[2L]], col = col, pch = 14 + i)
      label_end(d, label, col)
    }, series, seq_along(series), names(series))
  } else {
    lapply(series, \(d) graphics::lines(d[[1L]], d[[2L]], col = "grey80"))
    pooled <- do.call(rbind, lapply(series, \(d) {
      stats::setNames(d, c("x", "y"))
    }))
    m <- stats::aggregate(y ~ x, data = pooled, FUN = mean)
    graphics::lines(m$x, m$y, lwd = 2.5, col = "black")
    label_end(m, "mean", "black")
  }
  invisible(NULL)
}

# Null distribution with the observed value marked and labelled.
.plot_null <- function(null, observed, main, xlab, p, digits) {
  null <- null[is.finite(null)]
  .check(length(null) > 0L, "No surrogate defines this measure.",
    class = "dynrqa_nothing_to_plot"
  )
  # An undefined observed value still leaves a null worth seeing: draw it
  # without the mark and say so.
  marked <- length(observed) == 1L && is.finite(observed)
  old <- graphics::par(mar = c(4.5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  span <- range(c(null, if (marked) observed))
  # at floating-point extremes the 31 breaks can collapse into fewer
  breaks <- unique(seq(span[1L], span[2L], length.out = 31L))
  if (length(breaks) < 2L) breaks <- 10L
  graphics::hist(null,
    breaks = breaks, col = "#56B4E9", border = "white",
    main = main, xlab = xlab, las = 1, xlim = span
  )
  if (marked) {
    graphics::abline(v = observed, col = "#D55E00", lwd = 2, lty = 2)
  }
  label <- if (marked) {
    sprintf("observed %s, p = %s", .fmt_num(observed, digits), format(p))
  } else {
    "observed value undefined: no mark, no test"
  }
  graphics::mtext(label, side = 3, line = 0.2, cex = 0.85, col = "#D55E00")
  invisible(NULL)
}

# Forest of estimates with intervals: a bar from zero, the interval as a
# whisker, a filled marker when significant, p in a right-hand column.
.plot_forest <- function(labels, estimate, lower, upper, significant, p,
                         digits, xlab, main) {
  n <- length(labels)
  y <- rev(seq_len(n))
  lim <- range(c(0, lower, upper, estimate), na.rm = TRUE)
  old <- graphics::par(mar = c(4.5, max(8, max(nchar(labels)) * 0.55), 3, 6))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(lim, c(0.5, n + 0.5),
    type = "n", yaxt = "n", xlab = xlab,
    ylab = "", main = main, las = 1
  )
  graphics::abline(v = 0, lty = 3, col = "grey40")
  graphics::segments(0, y, estimate, y, lwd = 6, col = "#56B4E920", lend = 1)
  graphics::segments(lower, y, upper, y, lwd = 1.5, col = "#0072B2")
  sig <- !is.na(significant) & significant
  graphics::points(estimate, y,
    pch = ifelse(sig, 16, 1), col = "#0072B2",
    cex = 1.2
  )
  graphics::axis(2, at = y, labels = labels, las = 1, cex.axis = 0.8)
  graphics::mtext(ifelse(is.na(p), "NA", format(p)),
    side = 4,
    at = y, las = 1, line = 0.5, cex = 0.7
  )
  graphics::mtext("p (BH)",
    side = 4, at = n + 0.9, las = 1, line = 0.5,
    cex = 0.7, font = 2
  )
  invisible(NULL)
}

# A curve against an integer axis with one marked point (e.g. the chosen
# delay or embedding dimension), labelled directly.
.plot_curve_with_mark <- function(at, value, mark, xlab, ylab, main,
                                  mark_label, digits) {
  keep <- is.finite(at) & is.finite(value)
  .check(any(keep),
    sprintf("%s is not defined anywhere: nothing to draw.", ylab),
    class = "dynrqa_nothing_to_plot"
  )
  at <- at[keep]
  value <- value[keep]
  old <- graphics::par(mar = c(4.5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(at, value, type = "b", pch = 16, col = .okabe_ito[5],
                 xlab = xlab, ylab = ylab, main = main, las = 1)
  y <- if (isTRUE(is.finite(mark))) value[match(mark, at)] else NA_real_
  if (isTRUE(is.finite(y))) {
    graphics::points(mark, y, pch = 1, cex = 2.2, col = .okabe_ito[6], lwd = 2)
    graphics::text(mark, y, pos = 3, col = .okabe_ito[6], cex = 0.85,
                   labels = sprintf("%s %d (%s)", mark_label, mark,
                                    .fmt_num(y, digits)))
  }
  invisible(NULL)
}
