# Base-graphics drawing helpers. Okabe-Ito colours; every distinction is also
# carried by shape or line type plus a direct label, never by colour alone.

# Recurrence plot: black recurrent points on white, x along columns.
.plot_recurrence <- function(z, main, xlab, ylab, caption) {
  old <- graphics::par(mar = c(5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::image(
    x = seq_len(nrow(z)), y = seq_len(ncol(z)), z = z * 1L,
    col = c("white", "black"), zlim = c(0, 1), asp = 1,
    useRaster = TRUE, xlab = xlab, ylab = ylab, main = main,
    axes = FALSE
  )
  graphics::axis(1)
  graphics::axis(2, las = 1)
  graphics::box()
  graphics::mtext(caption, side = 1, line = 3.8, cex = 0.85)
}

# Line-length distribution: diagonal (solid, circles) and vertical (dashed,
# triangles), each labelled at its last point; the minimum lengths dotted.
.plot_line_lengths <- function(lines, min_diag, min_vert, main) {
  pooled <- stats::aggregate(count ~ type + length, data = lines, FUN = sum)
  .check(nrow(pooled) > 0L, "There are no lines to draw.",
    class = "dynrqa_nothing_to_plot"
  )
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
  lim <- max(abs(w), na.rm = TRUE)
  lim <- if (lim > 0) lim else 1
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
  null <- null[!is.na(null)]
  .check(length(null) > 0L, "No surrogate defines this measure.",
    class = "dynrqa_nothing_to_plot"
  )
  old <- graphics::par(mar = c(4.5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  span <- range(c(null, observed), na.rm = TRUE)
  breaks <- if (diff(span) > 0) {
    seq(span[1L], span[2L], length.out = 31L)
  } else {
    10L
  }
  graphics::hist(null,
    breaks = breaks, col = "#56B4E9", border = "white",
    main = main, xlab = xlab, las = 1, xlim = span
  )
  graphics::abline(v = observed, col = "#D55E00", lwd = 2, lty = 2)
  graphics::mtext(
    sprintf(
      "observed %s, p = %s", .fmt_num(observed, digits),
      format(p)
    ),
    side = 3, line = 0.2, cex = 0.85, col = "#D55E00"
  )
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
  old <- graphics::par(mar = c(4.5, 4.5, 3, 1))
  on.exit(graphics::par(old), add = TRUE, after = FALSE)
  graphics::plot(at, value, type = "b", pch = 16, col = .okabe_ito[5],
                 xlab = xlab, ylab = ylab, main = main, las = 1)
  if (!is.na(mark)) {
    y <- value[match(mark, at)]
    graphics::points(mark, y, pch = 1, cex = 2.2, col = .okabe_ito[6], lwd = 2)
    graphics::text(mark, y, pos = 3, col = .okabe_ito[6], cex = 0.85,
                   labels = sprintf("%s %d (%s)", mark_label, mark,
                                    .fmt_num(y, digits)))
  }
  invisible(NULL)
}
