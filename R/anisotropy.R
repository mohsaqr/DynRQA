#' Anisotropy: horizontal against vertical line structures
#'
#' @description
#' Anisotropy describes an asymmetry between the two sequences of a
#' cross-recurrence plot. A vertical line is a run of consecutive
#' positions of `y` that all recur with one position of `x`, which
#' indicates that `y` stays in a state that `x` passes through. A
#' horizontal line represents the reverse. When one sequence dwells in the
#' shared states longer than the other, the horizontal and vertical line
#' structures differ, and the plot is anisotropic (Cox et al. 2016).
#'
#' `anisotropy()` compares the two line structures of every pair of a
#' [cross()] result. The result provides five ratios, each contrasting
#' a measure of the horizontal lines with the same measure of the vertical
#' lines.
#'
#' @details
#' Each ratio is
#' \deqn{\frac{H - V}{H + V},}
#' where \eqn{V} is a measure of the vertical lines of the plot of `x`
#' against `y`, and \eqn{H} is the same measure of the horizontal lines.
#' The vertical measures are the `LAM`, `TT`, `maxV` and `VENTR` of
#' [cross()], together with the number of recurrent points on vertical
#' lines. The horizontal lines are the vertical lines of the plot with `x`
#' and `y` exchanged. Lines are counted from the `min_vert` of the
#' analysis on both sides.
#'
#' A ratio ranges from -1 to 1. It is 0 when the two structures are equal.
#' It is positive when the horizontal lines dominate, which indicates that
#' `x` stays while `y` passes. It is negative when the vertical lines
#' dominate, which indicates that `y` stays while `x` passes.
#'
#' The plot of one sequence against itself is symmetric, so that its
#' horizontal and vertical lines coincide and every ratio is 0. Such
#' results are refused.
#'
#' @section Undefined ratios:
#' A side on which a measure is undefined enters as 0, as in casnet. A
#' ratio is `NA` when \eqn{H + V} is 0. For the first four ratios this
#' occurs when neither side has a line, and these ratios are 1 or -1 when
#' one side alone has a line. The entropy ratio is `NA` more often. The
#' entropy is also 0 on a side whose lines all have one length, so that
#' the ratio is `NA` whenever both sides have zero entropy, with or
#' without lines.
#'
#' @section Agreement with casnet:
#' The five ratios are those that the `rp_measures()` function of the
#' casnet package returns with `anisotropyHV = TRUE`. casnet arranges the
#' plot the other way round, with its first series along the rows. For a
#' result with the sequences `x` and `y`, the ratios equal those of casnet
#' for `rp(y1 = y, y2 = x)`. They have the opposite sign of those for
#' `rp(y1 = x, y2 = y)`.
#'
#' @param x A result of [cross()].
#'   For `plot()`: the table that `anisotropy()` returned.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per pair, with
#'   the unit columns of the result and five ratios. The name that casnet
#'   gives each ratio is added in parentheses.
#'   \describe{
#'     \item{`points_anisotropy`}{numeric: the ratio of the number of
#'       recurrent points on lines (`Nlines_ani`).}
#'     \item{`LAM_anisotropy`}{numeric: the ratio of laminarity
#'       (`LAM_ani`).}
#'     \item{`TT_anisotropy`}{numeric: the ratio of the mean line length
#'       (`MEAN_ani`).}
#'     \item{`maxV_anisotropy`}{numeric: the ratio of the longest line
#'       (`MAX_ani`).}
#'     \item{`VENTR_anisotropy`}{numeric: the ratio of the entropy of the
#'       line lengths (`ENT_ani`).}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is not a result of [cross()].}
#' }
#'
#' @references
#' Cox, R. F. A., van der Steen, S., Guevara, M., de Jonge-Hoekstra, L., &
#' van Dijk, M. (2016). Chromatic and anisotropic cross-recurrence
#' quantification analysis of interpersonal behavior. In C. L. Webber, C.
#' Ioana, & N. Marwan (Eds.), *Recurrence plots and their quantifications:
#' Expanding horizons* (pp. 209-225). Springer.
#' \doi{10.1007/978-3-319-29922-8_11}
#'
#' @seealso [diagonal_profile()] for lead and lag within a pair.
#'   [cross()] for the vertical measures of each pair.
#'
#' @examples
#' x <- c("a", "a", "a", "b", "c", "a", "a", "b", "b", "c")
#' y <- c("a", "b", "c", "c", "c", "a", "b", "c", "c", "a")
#' pair <- cross(x, y = y)
#' anisotropy(pair)
#' @export
anisotropy <- function(x, digits = 2L) {
  .check(
    inherits(x, "dynrqa") && identical(x$kind, "cross"),
    paste(
      "`x` must be a result of cross(): the plot of one sequence",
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
  .tag_table(
    .tidy_table(cbind(x$units, do.call(rbind, rows)), digits),
    "dynrqa_anisotropy"
  )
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
