#' Anisotropy: Horizontal Against Vertical Line Structures
#'
#' `anisotropy()` compares the horizontal and the vertical lines of each
#' cross-recurrence plot. A vertical line is a run of consecutive positions
#' of `y` that all recur with one position of `x`: `y` stays in a state that
#' `x` only visits. A horizontal line is the same with the two sequences
#' exchanged. When one sequence lingers in the shared states more than the
#' other, the two line structures differ and the plot is anisotropic (Cox et
#' al. 2016).
#'
#' Each measure is the ratio
#' \deqn{\frac{H - V}{H + V},}
#' where \eqn{V} is a measure of the vertical lines of the plot of `x`
#' against `y` (the `LAM`, `TT`, `maxV` and `VENTR` of [cross_rqa()]) and
#' \eqn{H} the same measure of the horizontal lines, which are the vertical
#' lines of the plot with `x` and `y` exchanged. The ratio runs from -1 to
#' 1: it is 0 when the two structures are equal, positive when the
#' horizontal lines dominate (`x` stays while `y` passes) and negative when
#' the vertical lines dominate (`y` stays while `x` passes). Lines are
#' counted from the `min_vert` of the analysis on both sides.
#'
#' The five ratios are those of `casnet::rp_measures(anisotropyHV = TRUE)`.
#' As there, a side without a line counts as 0, so the ratio is then 1 or
#' -1; a ratio is `NA` when neither side has a line. `casnet` lays the plot
#' out the other way round (its first series runs down the rows), so
#' `anisotropy(cross_rqa(x, y = y))` equals `casnet`'s ratios for
#' `rp(y1 = y, y2 = x)` and has the opposite sign of those for
#' `rp(y1 = x, y2 = y)`.
#'
#' The plot of one sequence against itself is symmetric: its horizontal and
#' vertical lines are the same and every ratio is 0. Such results are
#' refused.
#'
#' @param x A result of [cross_rqa()].
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per pair: the
#'   unit columns, then the anisotropy ratio of
#'   - `points_anisotropy`: the number of recurrent points on lines
#'     (`casnet`: `Nlines_ani`),
#'   - `LAM_anisotropy`: laminarity (`LAM_ani`),
#'   - `TT_anisotropy`: the mean line length (`MEAN_ani`),
#'   - `maxV_anisotropy`: the longest line (`MAX_ani`),
#'   - `VENTR_anisotropy`: the entropy of the line lengths (`ENT_ani`).
#'
#'   Raises a `dynrqa_bad_input` error when `x` is not a [cross_rqa()]
#'   result.
#'
#' @references
#' Cox, R. F. A., van der Steen, S., Guevara, M., de Jonge-Hoekstra, L., &
#' van Dijk, M. (2016). Chromatic and anisotropic cross-recurrence
#' quantification analysis of interpersonal behavior. In C. L. Webber, C.
#' Ioana, & N. Marwan (Eds.), *Recurrence plots and their quantifications:
#' Expanding horizons* (pp. 209-225). Springer.
#'
#' @seealso [cross_rqa()], [white_lines()], [line_lengths()]
#'
#' @examples
#' x <- c("a", "a", "a", "b", "c", "a", "a", "b", "b", "c")
#' y <- c("a", "b", "c", "c", "c", "a", "b", "c", "c", "a")
#' anisotropy(cross_rqa(x, y = y))
#' @export
anisotropy <- function(x, digits = 2L) {
  .check(
    inherits(x, "dynrqa") && identical(x$kind, "cross"),
    paste(
      "`x` must be a result of cross_rqa(): the plot of one sequence",
      "against itself is symmetric, so its anisotropy is 0."
    )
  )
  rows <- lapply(seq_along(x$pairs), \(u) {
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    px <- x$pairs[[u]]$px
    py <- x$pairs[[u]]$py
    v <- .vertical_structure(px, py, s)
    h <- .vertical_structure(py, px, s)
    as.data.frame(as.list(.anisotropy_ratio(h, v)))
  })
  .tidy_table(cbind(x$units, do.call(rbind, rows)), digits)
}

# Vertical line measures of one plot, with "no line" as 0 (casnet): the
# recurrent points on counted lines, then LAM, TT, maxV and VENTR.
.vertical_structure <- function(px, py, settings) {
  core <- .rqa_core(px, py, settings)
  lines <- core$lines
  counted <- lines$type == "vertical" & lines$counted
  m <- core$metrics[c("LAM", "TT", "maxV", "VENTR")]
  m[is.na(m)] <- 0
  c(points = sum(lines$length[counted] * lines$count[counted]), m)
}

# (H - V) / (H + V) per measure; NA where neither side has a line.
.anisotropy_ratio <- function(h, v) {
  total <- h + v
  ratio <- (h - v) / total
  ratio[total <= 0] <- NA_real_
  names(ratio) <- paste0(names(h), "_anisotropy")
  ratio
}
