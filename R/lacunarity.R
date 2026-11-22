#' Recurrence Lacunarity
#'
#' `recurrence_lacunarity()` measures how unevenly the recurrent points of
#' each recurrence plot fill boxes of a given size (Braun et al. 2021).
#' Lacunarity describes the gaps of a pattern (Allain & Cloitre 1991;
#' Plotnick et al. 1996): a plot whose points are spread evenly has the
#' same number of points in every box and a low lacunarity, a plot with
#' dense blocks and wide empty regions has a high one. Read over several
#' box sizes it describes the heterogeneity of the recurrences at each time
#' scale, without a minimum line length.
#'
#' The plot is cut into non-overlapping `box` x `box` boxes that start at
#' its first cell; rows and columns left over at the end, fewer than `box`,
#' are not covered. With `c` the number of recurrent points in each box,
#' lacunarity is `mean(c^2) / mean(c)^2 = 1 + var(c) / mean(c)^2` with the
#' population variance (Braun et al. 2021, Eq. 3). The normalised
#' lacunarity (their Eq. 4) also uses the complement of the plot, where
#' recurrent and non-recurrent cells are exchanged: `2 - (1 / lacunarity +
#' 1 / lacunarity of the complement)`. It runs from 0 (every box holds the
#' same number of points) towards 1. This is the static box counting of the
#' Python package `RECLAC` 1.0.0, which this function reproduces.
#'
#' The plot is the one the analysis in `x` describes: its radius,
#' embedding and Theiler window apply, and a Theiler window makes the
#' excluded cells non-recurrent. The line of identity is part of the plot
#' unless a Theiler window removes it. A cross-recurrence plot of two
#' sequences of unequal length is covered by boxes along each side
#' separately.
#'
#' @param x A result of [rqa()], [cross_rqa()], [md_rqa()] or [joint_rqa()].
#' @param box Box sizes in cells: integers of 1 or more, each once. `NULL`
#'   (default) uses, for each unit, the powers of two from 2 up to one fifth
#'   of the shorter side of its plot (so that every size has at least 25
#'   boxes), and 2 alone for a plot with a side below 20.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per unit and
#'   box size: the unit columns, `box` (the box size), `boxes` (the number
#'   of boxes that fit the plot), `lacunarity` and `normalized` (the
#'   normalised lacunarity). `lacunarity` is `NA` when no box fits (`box`
#'   larger than the plot, `boxes` 0) and when the covered part of the plot
#'   has no recurrent point. `normalized` is `NA` in those cases and when
#'   every covered cell is recurrent.
#'
#' @references
#' Braun, T., Unni, V. R., Sujith, R. I., Kurths, J., & Marwan, N. (2021).
#' Detection of dynamical regime transitions with lacunarity as a
#' multiscale recurrence quantification measure. *Nonlinear Dynamics,
#' 104*(4), 3955-3973. \doi{10.1007/s11071-021-06457-5}
#'
#' Allain, C., & Cloitre, M. (1991). Characterizing the lacunarity of
#' random and deterministic fractal sets. *Physical Review A, 44*(6),
#' 3552-3558. \doi{10.1103/PhysRevA.44.3552}
#'
#' Plotnick, R. E., Gardner, R. H., Hargrove, W. W., Prestegaard, K., &
#' Perlmutter, M. (1996). Lacunarity analysis: A general technique for the
#' analysis of spatial patterns. *Physical Review E, 53*(5), 5461-5468.
#' \doi{10.1103/PhysRevE.53.5461}
#'
#' @seealso [rqa()], [white_lines()], [line_lengths()]
#'
#' @examples
#' sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
#' recurrence_lacunarity(sun)
#' recurrence_lacunarity(sun, box = c(5, 10, 20))
#' @export
recurrence_lacunarity <- function(x, box = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross_rqa(), md_rqa() or joint_rqa()."
  )
  .check(
    is.null(box) || (is.numeric(box) && length(box) > 0L &&
      all(vapply(box, .is_count, logical(1))) && !anyDuplicated(box)),
    "`box` must be NULL or integers >= 1, each given once."
  )
  rows <- lapply(seq_along(x$pairs), \(u) {
    pp <- x$pairs[[u]]
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    sizes <- as.integer(box %||% .default_boxes(min(pp$px$n, pp$py$n)))
    rp <- .rp_matrix(pp$px, pp$py, s)
    tab <- do.call(rbind, lapply(sizes, \(k) .box_lacunarity(rp, k)))
    cbind(x$units[rep.int(u, nrow(tab)), , drop = FALSE], tab,
      row.names = NULL
    )
  })
  .tidy_table(do.call(rbind, rows), digits)
}

# Powers of two from 2 up to a fifth of the plot side (at least 2).
.default_boxes <- function(side) {
  2L^seq_len(max(1L, floor(log2(max(2, side %/% 5L)))))
}

# Recurrent points in every k x k box of a logical plot: boxes start at the
# first cell and the rows and columns that do not fill a box are left out.
.box_counts <- function(rp, k) {
  n_rows <- nrow(rp) %/% k
  n_cols <- ncol(rp) %/% k
  covered <- rp[seq_len(n_rows * k), seq_len(n_cols * k), drop = FALSE] * 1
  by_row <- rowsum(covered, rep(seq_len(n_rows), each = k), reorder = FALSE)
  t(rowsum(t(by_row), rep(seq_len(n_cols), each = k), reorder = FALSE))
}

# Second moment over squared first moment of box counts; NA without a point.
.lacunarity <- function(counts) {
  centre <- mean(counts)
  # counts are whole numbers, so a zero mean is exact
  if (centre > 0) mean((counts - centre)^2) / centre^2 + 1 else NA_real_
}

.box_lacunarity <- function(rp, k) {
  n_boxes <- (nrow(rp) %/% k) * (ncol(rp) %/% k)
  if (n_boxes == 0L) {
    return(data.frame(
      box = k, boxes = 0L, lacunarity = NA_real_, normalized = NA_real_
    ))
  }
  counts <- .box_counts(rp, k)
  filled <- .lacunarity(counts)
  empty <- .lacunarity(k^2 - counts)
  data.frame(
    box = k, boxes = n_boxes, lacunarity = filled,
    normalized = 2 - (1 / filled + 1 / empty)
  )
}
