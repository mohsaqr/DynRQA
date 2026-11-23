# Recurrence engine. A recurrence plot is never materialised: each diagonal
# (and each column, for vertical lines) is computed as a vector and reduced
# straight away to its recurrent-point count and run lengths.
#
# Layout follows crqa (Coco et al. 2021): RP[i, j] compares y[i] with x[j]
# (rows = y, columns = x). Diagonal k holds the pairs (x[j], y[j + k]).
# Vertical lines are runs down a column: runs of y matching a fixed x[j].
# A Theiler window `theiler` blanks every cell with |i - j| < theiler; the
# default 0 keeps every cell, including the line of identity.

# ---- series preparation ------------------------------------------------------

.resolve_type <- function(values, type) {
  if (type != "auto") {
    return(type)
  }
  numeric_input <- vapply(
    values, \(v) is.numeric(v) && !is.factor(v),
    logical(1)
  )
  if (all(numeric_input)) "continuous" else "categorical"
}

# Coerce one sequence to a matrix (rows = time, columns = variables).
.as_series_matrix <- function(v) {
  if (is.matrix(v)) {
    return(v)
  }
  if (is.data.frame(v)) {
    return(as.matrix(v))
  }
  matrix(v, ncol = 1L)
}

# Time-delay embedding (crqa / Takens): row r holds
# (v[r], v[r + delay], ..., v[r + (embed - 1) * delay]) for every column.
.embed_rows <- function(m, embed, delay, label) {
  # as a double first: the product can exceed the integer range
  span <- (as.numeric(embed) - 1) * as.numeric(delay)
  n_out <- if (span < nrow(m)) nrow(m) - as.integer(span) else 0L
  .check(n_out >= 1L,
    sprintf(
      "Sequence %s has %d positions: too short for embed = %d, delay = %d.",
      sQuote(label, FALSE), nrow(m), embed, delay
    ),
    class = "dynrqa_too_short"
  )
  if (embed == 1L) {
    return(m)
  }
  blocks <- lapply(
    seq_len(embed) - 1L,
    \(s) m[s * delay + seq_len(n_out), , drop = FALSE]
  )
  do.call(cbind, blocks)
}

.normalize_columns <- function(m, normalize, label) {
  if (normalize == "none") {
    return(m)
  }
  # Missing positions are not observations: summaries use the observed values.
  cols <- lapply(seq_len(ncol(m)), \(k) {
    v <- m[, k]
    spread <- if (normalize == "unit") {
      diff(range(v, na.rm = TRUE))
    } else {
      stats::sd(v, na.rm = TRUE)
    }
    if (is.finite(spread) && spread > 0) {
      return(if (normalize == "unit") {
        (v - min(v, na.rm = TRUE)) / spread
      } else {
        (v - mean(v, na.rm = TRUE)) / spread
      })
    }
    .normalize_extreme(v, normalize, label)
  })
  matrix(unlist(cols), nrow = nrow(m))
}

# Normalisation of a column whose spread over- or underflows in the direct
# formula: the range of opposite-signed extremes (-1e308, 1e308) is Inf,
# and the variance of tiny values (0, 1e-200) is 0. Both normalisations are
# invariant to the scale of the data, so the column is divided by its
# largest absolute value first. A column with one observed value is
# constant and stays an error.
.normalize_extreme <- function(v, normalize, label) {
  observed <- v[!is.na(v)]
  .check(length(unique(observed)) > 1L,
    sprintf(
      "Sequence %s is constant, so normalize = \"%s\" is undefined.",
      sQuote(label, FALSE), normalize
    ),
    class = "dynrqa_constant_series"
  )
  scaled <- v / max(abs(observed))
  spread <- if (normalize == "unit") {
    diff(range(scaled, na.rm = TRUE))
  } else {
    stats::sd(scaled, na.rm = TRUE)
  }
  .check(is.finite(spread) && spread > 0,
    sprintf(
      "Sequence %s has infinite values, so normalize = \"%s\" is undefined.",
      sQuote(label, FALSE), normalize
    )
  )
  if (normalize == "unit") {
    (scaled - min(scaled, na.rm = TRUE)) / spread
  } else {
    (scaled - mean(scaled, na.rm = TRUE)) / spread
  }
}

# Prepare a set of sequences that will be compared with each other.
# Categorical: every embedded row becomes one state key; keys share one
# integer coding across the set, so equal keys are recurrent.
# Continuous: normalised, embedded numeric matrices.
.prepare_set <- function(seqs, labels, type, embed, delay, normalize) {
  if (type == "categorical") {
    embedded <- Map(\(v, lab) {
      m <- .as_series_matrix(v)
      m[] <- as.character(m)
      .embed_rows(m, embed, delay, lab)
    }, seqs, labels)
    # A row is keyed by the codes of its values in the pooled alphabet, so
    # no character inside a value can make two different rows look alike.
    alphabet <- unique(unlist(lapply(embedded, as.vector), use.names = FALSE))
    alphabet <- alphabet[!is.na(alphabet)]
    keys <- lapply(embedded, \(e) {
      codes <- matrix(match(e, alphabet), nrow = nrow(e))
      key <- do.call(paste, c(
        lapply(seq_len(ncol(codes)), \(k) codes[, k]), sep = "-"
      ))
      key[rowSums(is.na(e)) > 0L] <- NA_character_
      key
    })
    levels <- unique(stats::na.omit(unlist(keys, use.names = FALSE)))
    # The label of a tuple joins its values with " > ". A value that itself
    # contains " > " is written with " \\> " there, so that a label depends
    # only on the tuple and two tuples never share one.
    parts_of <- strsplit(levels, "-", fixed = TRUE)
    escaped <- if (all(lengths(parts_of) <= 1L)) {
      alphabet
    } else {
      gsub(" > ", " \\> ", alphabet, fixed = TRUE)
    }
    shown <- vapply(parts_of, \(parts) {
      paste(escaped[as.integer(parts)], collapse = " > ")
    }, character(1))
    return(lapply(keys, \(k) {
      list(
        kind = "categorical", id = match(k, levels), n = length(k),
        states = shown
      )
    }))
  }
  Map(\(v, lab) {
    m <- .as_series_matrix(v)
    .check(
      is.numeric(m),
      sprintf(
        "Sequence %s is not numeric; use type = \"categorical\".",
        sQuote(lab, FALSE)
      )
    )
    storage.mode(m) <- "double"
    e <- .embed_rows(.normalize_columns(m, normalize, lab), embed, delay, lab)
    list(kind = "continuous", v = e, n = nrow(e))
  }, seqs, labels)
}

# ---- comparisons -------------------------------------------------------------

# Distance between the rows of `a` and `b`. Squaring a difference below
# about 1e-154 underflows to 0 and one above about 1e154 overflows to Inf,
# so the plain Euclidean sum of squares would report 0 or Inf for values
# that are well apart and representable. Such rows are divided by their
# largest absolute difference before the sum and multiplied back after it
# (a scaled norm, as in LAPACK's dnrm2). Other rows use the plain formula,
# so ordinary data give the same bits as before. A difference that itself
# overflows (values too far apart to subtract) stays Inf; NA stays NA.
.norm_safe_low <- 1e-150
.norm_safe_high <- 1e150

.row_dist <- function(a, b, metric) {
  d <- a - b
  if (metric == "maximum") {
    return(.row_max_abs(d))
  }
  out <- if (metric == "euclidean") rowSums(d * d) else rowSums(abs(d))
  big <- .row_max_abs(d)
  rescue <- which(is.finite(big) & big > 0 & (
    big > .norm_safe_high | (metric == "euclidean" & big < .norm_safe_low)
  ))
  if (metric == "euclidean") out <- sqrt(out)
  if (length(rescue) > 0L) {
    s <- big[rescue]
    u <- d[rescue, , drop = FALSE] / s
    out[rescue] <- s * if (metric == "euclidean") {
      sqrt(rowSums(u * u))
    } else {
      rowSums(abs(u))
    }
  }
  out
}

.row_max_abs <- function(d) {
  do.call(pmax, lapply(seq_len(ncol(d)), \(k) abs(d[, k])))
}

# Recurrence of the index pairs (x[jx], y[iy]); NA compares as FALSE.
# A joint series recurs where every one of its variables recurs, each with
# its own radius and distance scale (Romano et al. 2004).
# A distance is within the radius when it is at most the radius, up to
# rounding error. Decimal values are not stored exactly (1.1 - 0.9 is
# 0.20000000000000007), so a pair that is exactly at the radius on paper
# could fall on either side of a literal `<=`, and the answer would change
# with the unit of the data. The margin is relative: sqrt of the machine
# epsilon (about 1.5e-8) times the radius. A radius of 0 stays exact.
.tie_margin <- sqrt(.Machine$double.eps)

.within_radius <- function(d, radius) {
  # an infinite distance (values too far apart to subtract) is never within
  # a radius, and the margin must not push a huge radius to infinity
  is.finite(d) & d <= pmin(radius * (1 + .tie_margin), .Machine$double.xmax)
}

.rec_idx <- function(px, py, jx, iy, settings) {
  if (px$kind == "joint") {
    return(Reduce(`&`, Map(\(a, b) {
      .rec_idx(a, b, jx, iy, list(
        metric = a$metric, scale = a$scale,
        radius = a$radius
      ))
    }, px$parts, py$parts)))
  }
  r <- if (px$kind == "categorical") {
    px$id[jx] == py$id[iy]
  } else {
    .within_radius(
      .row_dist(
        px$v[jx, , drop = FALSE], py$v[iy, , drop = FALSE],
        settings$metric
      ) / settings$scale,
      settings$radius
    )
  }
  r[is.na(r)] <- FALSE
  r
}

# Rows of index offsets for diagonal k: x index j, y index j + k.
.diag_index <- function(k, n_x, n_y) {
  lo <- max(1L, 1L - k)
  hi <- min(n_x, n_y - k)
  if (hi < lo) integer(0) else seq.int(lo, hi)
}

# Distance scale for `rescale` (crqa: the distance matrix divided by its mean
# or maximum). One pass over all diagonals; missing distances are skipped.
.distance_scale <- function(px, py, rescale, metric) {
  if (rescale == "none" || px$kind != "continuous") {
    return(1)
  }
  ks <- seq.int(-(px$n - 1L), py$n - 1L)
  # Per diagonal: the sum of the distances, their number, their maximum,
  # and their sum divided by that maximum. The last one rescues the mean
  # when the plain sum of finite distances overflows.
  parts <- vapply(ks, \(k) {
    j <- .diag_index(k, px$n, py$n)
    d <- .row_dist(px$v[j, , drop = FALSE], py$v[j + k, , drop = FALSE], metric)
    d <- d[!is.na(d)]
    top <- max(c(-Inf, d))
    rel <- if (is.finite(top) && top > 0) sum(d / top) else 0
    c(sum(d), length(d), top, rel)
  }, numeric(4))
  top <- max(parts[3L, ])
  n_obs <- sum(parts[2L, ])
  scale <- if (rescale == "max") {
    top
  } else if (is.finite(sum(parts[1L, ])) || !is.finite(top)) {
    sum(parts[1L, ]) / n_obs
  } else {
    # (top_k / top) * rel_k <= the number of cells on diagonal k, so the
    # sum stays finite; divide by the count before multiplying back
    keep <- parts[3L, ] > 0
    top * (sum(parts[3L, keep] / top * parts[4L, keep]) / n_obs)
  }
  # +Inf is overflow; -Inf (max of no distances) is the undefined case below
  .check(!(is.infinite(scale) && scale > 0),
    paste(
      "A distance is infinite (values too far apart to subtract),",
      "so `rescale` is undefined."
    )
  )
  .check(is.finite(scale) && scale > 0,
    "All distances are zero or missing, so `rescale` is undefined.",
    class = "dynrqa_constant_series"
  )
  scale
}

.runs_true <- function(r) {
  rl <- rle(r)
  rl$lengths[rl$values]
}

# ---- one recurrence plot -----------------------------------------------------

# Returns the metrics and the tabulated run lengths of one (cross-)plot.
.rqa_core <- function(px, py, settings) {
  n_x <- px$n
  n_y <- py$n
  theiler <- settings$theiler
  ks <- seq.int(-(n_x - 1L), n_y - 1L)
  ks <- ks[abs(ks) >= theiler]
  diag_parts <- lapply(ks, \(k) {
    j <- .diag_index(k, n_x, n_y)
    r <- .rec_idx(px, py, j, j + k, settings)
    list(n = as.numeric(sum(r)), runs = .runs_true(r))
  })
  # a double: the number of recurrent cells can exceed the integer range
  n_rec <- sum(vapply(diag_parts, `[[`, numeric(1), "n"))
  diag_runs <- unlist(lapply(diag_parts, `[[`, "runs"), use.names = FALSE)

  rows_y <- seq_len(n_y)
  vert_runs <- unlist(lapply(seq_len(n_x), \(j) {
    r <- .rec_idx(px, py, rep.int(j, n_y), rows_y, settings)
    if (theiler > 0L) r[abs(rows_y - j) < theiler] <- FALSE
    .runs_true(r)
  }), use.names = FALSE)

  list(
    metrics = .rqa_metrics(n_rec, n_x, n_y, diag_runs, vert_runs, settings),
    lines = rbind(
      .tab_runs(diag_runs, "diagonal", settings$min_diag),
      .tab_runs(vert_runs, "vertical", settings$min_vert)
    )
  )
}

.tab_runs <- function(runs, type, min_len) {
  if (length(runs) == 0L) {
    return(data.frame(
      type = character(0), length = integer(0),
      count = integer(0), counted = logical(0)
    ))
  }
  counts <- tabulate(runs)
  len <- which(counts > 0L)
  data.frame(
    type = type, length = len, count = counts[len],
    counted = len >= min_len, stringsAsFactors = FALSE
  )
}

# Metric definitions follow crqa (Coco et al. 2021) and Marwan et al. (2007).
# RR uses all n_x * n_y cells. With no recurrent point the ratios are NA;
# with no line the line statistics are NA (never a pseudo-count).
.rqa_metrics <- function(n_rec, n_x, n_y, diag_runs, vert_runs, settings) {
  # a Theiler window as wide as the plot leaves no diagonal and no run
  diag_runs <- as.integer(diag_runs)
  vert_runs <- as.integer(vert_runs)
  dl <- diag_runs[diag_runs >= settings$min_diag]
  vl <- vert_runs[vert_runs >= settings$min_vert]
  has_rec <- n_rec > 0L
  p <- tabulate(dl)
  p <- p[p > 0L] / length(dl)
  entr <- if (length(dl) > 0L) -sum(p * log(p)) else NA_real_
  pv <- tabulate(vl)
  pv <- pv[pv > 0L] / length(vl)
  # as doubles: the number of cells can exceed the integer range
  rr <- 100 * n_rec / (as.numeric(n_x) * as.numeric(n_y))
  det <- if (has_rec) 100 * sum(as.numeric(dl)) / n_rec else NA_real_
  c(
    RR = rr,
    DET = det,
    NRLINE = length(dl),
    maxL = if (length(dl) > 0L) max(dl) else NA_real_,
    L = if (length(dl) > 0L) mean(dl) else NA_real_,
    ENTR = entr,
    rENTR = if (length(p) > 1L) entr / log(length(p)) else NA_real_,
    LAM = if (has_rec) 100 * sum(as.numeric(vl)) / n_rec else NA_real_,
    TT = if (length(vl) > 0L) mean(vl) else NA_real_,
    maxV = if (length(vl) > 0L) max(vl) else NA_real_,
    # Webber & Zbilut (1994): DET / RR, both as percentages.
    RATIO = if (has_rec) det / rr else NA_real_,
    # Divergence: the inverse of the longest diagonal line.
    DIV = if (length(dl) > 0L) 1 / max(dl) else NA_real_,
    # Shannon entropy (natural log) of the vertical line lengths.
    VENTR = if (length(vl) > 0L) -sum(pv * log(pv)) else NA_real_
  )
}

# Full logical plot for drawing one unit: z[j, i] = recurrence of x[j], y[i]
# (graphics::image() puts z[j, i] at x = j, y = i).
.rp_matrix <- function(px, py, settings) {
  rows_y <- seq_len(py$n)
  cols <- lapply(seq_len(px$n), \(j) {
    r <- .rec_idx(px, py, rep.int(j, py$n), rows_y, settings)
    if (settings$theiler > 0L) r[abs(rows_y - j) < settings$theiler] <- FALSE
    r
  })
  matrix(unlist(cols), nrow = px$n, byrow = TRUE)
}

# Unthresholded plot for drawing one continuous unit, laid out like
# .rp_matrix(): d[j, i] is the distance between x[j] and y[i] in the units of
# the radius (after normalisation, embedding and rescaling).
.distance_matrix <- function(px, py, settings) {
  rows_y <- seq_len(py$n)
  cols <- lapply(seq_len(px$n), \(j) {
    .row_dist(
      px$v[rep.int(j, py$n), , drop = FALSE], py$v, settings$metric
    ) / settings$scale
  })
  matrix(unlist(cols), nrow = px$n, byrow = TRUE)
}

# Signed difference of one variable: d[j, i] = x[j] - y[i], in normalised
# units. Positive where the time point on the horizontal axis is higher.
.difference_matrix <- function(px, py) {
  outer(px$v[, 1L], py$v[, 1L], `-`)
}

# ---- settings shared by every verb ------------------------------------------

.rqa_settings <- function(type, radius, embed, delay, normalize, rescale,
                          metric, min_diag, min_vert, theiler,
                          target_rr = NULL) {
  .check(.is_count(embed), "`embed` must be a single integer >= 1.")
  .check(.is_count(delay), "`delay` must be a single integer >= 1.")
  .check(.is_count(min_diag), "`min_diag` must be a single integer >= 1.")
  .check(.is_count(min_vert), "`min_vert` must be a single integer >= 1.")
  .check(
    .is_count(theiler, min = 0),
    "`theiler` must be a single integer >= 0."
  )
  if (type == "categorical") {
    .check(
      is.null(radius) || isTRUE(radius == 0),
      "Categorical recurrence is exact matching: leave `radius` NULL."
    )
    .check(
      normalize == "none" && rescale == "none",
      "`normalize` and `rescale` apply to continuous data only."
    )
    .check(
      is.null(target_rr),
      "`target_rr` applies to continuous data only."
    )
  } else {
    .check(
      xor(is.null(radius), is.null(target_rr)),
      paste(
        "Continuous data need either a `radius` (the distance within which",
        "two points recur) or a `target_rr` (a recurrence rate to reach)."
      ),
      class = "dynrqa_missing_radius"
    )
    if (!is.null(radius)) {
      .check(
        is.numeric(radius) && length(radius) == 1L && is.finite(radius) &&
          radius >= 0,
        "`radius` must be a single number >= 0."
      )
    } else {
      .check_target(target_rr)
    }
  }
  list(
    type = type, radius = radius %||% 0, target_rr = target_rr,
    embed = as.integer(embed),
    delay = as.integer(delay), normalize = normalize, rescale = rescale,
    metric = metric, min_diag = as.integer(min_diag),
    min_vert = as.integer(min_vert), theiler = as.integer(theiler),
    scale = 1
  )
}

# Settings for one pair: its distance scale and, with `target_rr`, the
# radius that reaches that recurrence rate in this pair's plot.
.pair_settings <- function(px, py, settings) {
  s <- settings
  s$scale <- .distance_scale(px, py, settings$rescale, settings$metric)
  if (!is.null(settings$target_rr) && px$kind == "continuous") {
    s$radius <- .radius_for_rr(
      .all_distances(px, py, s), as.numeric(px$n) * py$n,
      settings$target_rr
    )
  }
  s
}

# Run the engine over a list of (px, py) pairs; bind tidy outputs.
.rqa_batch <- function(pairs, units, settings) {
  out <- lapply(pairs, \(pp) {
    s <- .pair_settings(pp$px, pp$py, settings)
    res <- .rqa_core(pp$px, pp$py, s)
    res$scale <- s$scale
    res$radius <- s$radius
    res
  })
  metric_rows <- do.call(rbind, lapply(out, \(o) {
    as.data.frame(as.list(o$metrics))
  }))
  int_cols <- c("NRLINE", "maxL", "maxV")
  metric_rows[int_cols] <- lapply(metric_rows[int_cols], as.integer)
  lines <- do.call(rbind, Map(\(o, u) {
    if (nrow(o$lines) == 0L) {
      return(NULL)
    }
    cbind(data.frame(unit = u, stringsAsFactors = FALSE), o$lines)
  }, out, units$unit))
  if (is.null(lines)) {
    lines <- data.frame(
      unit = character(0), type = character(0),
      length = integer(0), count = integer(0),
      counted = logical(0)
    )
  }
  rownames(lines) <- NULL
  list(
    metrics = metric_rows, lines = lines,
    scales = vapply(out, `[[`, numeric(1), "scale"),
    radii = vapply(out, `[[`, numeric(1), "radius")
  )
}
