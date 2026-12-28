#' Recurrence lacunarity
#'
#' @description
#' Lacunarity describes how unevenly a pattern fills space (Allain &
#' Cloitre 1991; Plotnick et al. 1996). A pattern whose points are spread
#' evenly has the same number of points in every box and a low lacunarity,
#' whereas a pattern with dense regions and wide gaps has a high one.
#' Applied to a recurrence plot over several box sizes, lacunarity
#' characterizes the heterogeneity of the recurrences at each time scale,
#' and it requires no minimum line length (Braun et al. 2021).
#'
#' `lacunarity()` computes the lacunarity of each recurrence
#' plot of a result for one or more box sizes. The result provides the
#' lacunarity and the normalized lacunarity at each box size, together
#' with the number of boxes on which they are based.
#'
#' `recurrence_lacunarity()` is the same function under its full name.
#'
#' @details
#' The plot is divided into square boxes with sides of `box` points, which
#' do not overlap and start at the first point of the plot. Rows and
#' columns that remain at the end are not covered. Let \eqn{c} be the
#' number of recurrent points in a box. Lacunarity is
#' \deqn{\Lambda = \frac{\overline{c^2}}{\bar{c}^2}
#'   = 1 + \frac{\mathrm{var}(c)}{\bar{c}^2}}{L = mean(c^2) / mean(c)^2
#'   = 1 + var(c) / mean(c)^2}
#' with means over the boxes and the population variance (Braun et al.
#' 2021, Eq. 3). The normalized lacunarity (their Eq. 4) also uses the
#' lacunarity \eqn{\Lambda_c}{Lc} of the complement of the plot, in which
#' recurrent and non-recurrent points are exchanged. It is
#' \deqn{2 - \left( \frac{1}{\Lambda} + \frac{1}{\Lambda_c} \right).}{2
#'   - (1 / L + 1 / Lc).}
#' The normalized lacunarity is 0 when every box holds the same number of
#' points, and it increases towards 1. This is the static box counting of
#' the Python package RECLAC 1.0.0, which this function reproduces.
#'
#' The plot is the one described by the analysis in `x`, so that its
#' radius, embedding and Theiler window apply. A Theiler window makes the
#' excluded points non-recurrent, and the line of identity belongs to the
#' plot unless a Theiler window excludes it. A cross-recurrence plot of
#' two sequences of unequal length is covered by boxes along each side
#' separately.
#'
#' @param x A result of [rqa()], [cross()], [md()] or
#'   [joint()].
#'   For `plot()`: the table that `lacunarity()` returned.
#' @param box Optional. Box sizes: positive integers, each given once. By
#'   default the powers of two from 2 up to one fifth of the shorter side
#'   of the plot of each unit, so that every size has at least 25 boxes. A
#'   plot with a side below 20 receives the size 2.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and box
#'   size, with the unit columns of the result and
#'   \describe{
#'     \item{`box`}{integer: the box size.}
#'     \item{`boxes`}{integer: the number of boxes that fit the plot.}
#'     \item{`lacunarity`}{numeric: the lacunarity. It is `NA` when the
#'       box is larger than the plot, so that no box fits. It is also `NA`
#'       when the covered part of the plot has no recurrent point.}
#'     \item{`normalized`}{numeric: the normalized lacunarity. It is `NA`
#'       in those cases and when every covered point is recurrent.}
#'   }
#'
#' @references
#' Allain, C., & Cloitre, M. (1991). Characterizing the lacunarity of
#' random and deterministic fractal sets. *Physical Review A, 44*(6),
#' 3552-3558. \doi{10.1103/PhysRevA.44.3552}
#'
#' Braun, T., Unni, V. R., Sujith, R. I., Kurths, J., & Marwan, N. (2021).
#' Detection of dynamical regime transitions with lacunarity as a
#' multiscale recurrence quantification measure. *Nonlinear Dynamics,
#' 104*(4), 3955-3973. \doi{10.1007/s11071-021-06457-5}
#'
#' Plotnick, R. E., Gardner, R. H., Hargrove, W. W., Prestegaard, K., &
#' Perlmutter, M. (1996). Lacunarity analysis: A general technique for the
#' analysis of spatial patterns. *Physical Review E, 53*(5), 5461-5468.
#' \doi{10.1103/PhysRevE.53.5461}
#'
#' @seealso [white_lines()] and [line_lengths()] for the line structures
#'   of the plot.
#'
#' @examples
#' sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore")
#' lacunarity(sun)
#' lacunarity(sun, box = c(5, 10, 20))
#' @export
lacunarity <- function(x, box = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross(), md() or joint()."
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
  .tag_table(.tidy_table(do.call(rbind, rows), digits), "dynrqa_lacunarity")
}

#' @rdname lacunarity
#' @export
recurrence_lacunarity <- lacunarity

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
