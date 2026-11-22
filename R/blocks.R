#' Block entropy of a categorical recurrence plot
#'
#' @description
#' Block entropy describes the variety of repeated patterns in a
#' categorical recurrence plot. When a state is repeated, the recurrent
#' points of such a plot form rectangular blocks, where a continuous plot
#' would show diagonal lines. The entropy of the line lengths is therefore
#' less informative for categorical data. Leonardi (2018) proposed the
#' Shannon entropy of the distribution of the areas of these blocks,
#' called `catH`. It is 0 when all blocks have the same area, and it
#' increases with the variety of block sizes.
#'
#' `block_entropy()` computes `catH`, with the natural logarithm, for
#' every unit of a categorical result. The result provides the entropy
#' together with the number of blocks on which it is based.
#'
#' @details
#' The definition is that of the crqa package (Coco et al. 2021), and this
#' function reproduces the `catH` that `crqa()` returns for categorical
#' data. The area of a block is its number of points. Blocks of a single
#' point are omitted, and `catH` is the entropy of the relative
#' frequencies of the areas that occur. crqa reports `catH` as `NA` when
#' the plot has no diagonal line, whereas `block_entropy()` reports the
#' value whenever a block exists.
#'
#' @section Blocks:
#' A block is built by reading the recurrent points position by position.
#' A point joins the block of the recurrent point just before it along the
#' second sequence. When there is no such point, it joins the block of the
#' recurrent point just before it along the first sequence. Otherwise it
#' starts a new block. In a plot without a Theiler window, the blocks are
#' the rectangles in which a run of one state in the first sequence meets
#' a run of the same state in the second.
#'
#' The blocks are those of the plot that the analysis used, so that an
#' embedding or a Theiler window set in the analysis applies here as well.
#' A Theiler window divides rectangles. Blocks are not merged afterwards,
#' and the parts are counted as the rule above leaves them.
#'
#' @param x A categorical result of [rqa()], [cross_rqa()], [md_rqa()] or
#'   [joint_rqa()].
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit, with
#'   the unit columns of the result and
#'   \describe{
#'     \item{`blocks`}{integer: the number of blocks counted, those with
#'       more than one point.}
#'     \item{`catH`}{numeric: the entropy of their areas. It is `NA` for
#'       a unit without such a block.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is a result for continuous data, or is
#'     not an RQA result.}
#' }
#'
#' @references
#' Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence
#' quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
#' \doi{10.32614/RJ-2021-062}
#'
#' Leonardi, G. (2018). A method for the computation of entropy in the
#' recurrence quantification analysis of categorical time series. *Physica
#' A: Statistical Mechanics and its Applications, 512*, 824-836.
#' \doi{10.1016/j.physa.2018.08.058}
#'
#' @seealso [rqa()], whose `ENTR` is the entropy of the line lengths.
#'   [state_recurrence()] for recurrence by state.
#'
#' @encoding UTF-8
#'
#' @examples
#' students <- subset(group_regulation_long, Group <= 2)
#' fit <- rqa(students, actor = "Actor", action = "Action", time = "Time")
#' block_entropy(fit)
#' @export
block_entropy <- function(x, digits = 2L) {
  .check_categorical(x)
  rows <- lapply(seq_along(x$pairs), \(u) {
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    areas <- .block_areas(.rp_matrix(x$pairs[[u]]$px, x$pairs[[u]]$py, s))
    counted <- areas[areas > 1L]
    p <- tabulate(counted)
    p <- p[p > 0L] / length(counted)
    data.frame(
      blocks = length(counted),
      catH = if (length(counted) > 0L) -sum(p * log(p)) else NA_real_
    )
  })
  .tidy_table(cbind(x$units, do.call(rbind, rows)), digits)
}

# Areas (numbers of points) of the blocks of one logical plot z[j, i]
# (x index j, y index i), as crqa:::findBlocks() and crqa:::catEnt() build
# them (crqa 2.1.0).
#
# crqa visits the recurrent points in the order x index, then y index, and
# gives each point a block label by the first rule that applies:
#   1. the last point visited with the same x index is at y index i - 1
#      (the cell (j, i - 1) is recurrent): take its label;
#   2. the last point visited with the same y index is at x index j - 1
#      (the cell (j - 1, i) is recurrent): take its label;
#   3. otherwise open a new block.
# Labels are never merged. Two runs of one rectangle that meet only through
# a later cell therefore stay separate blocks: in the plot
#     i = 1 2
#   j = 1  . #
#   j = 2  # #
# (1, 2) opens block A, (2, 1) opens block B, and (2, 2) joins B by rule 1
# although A is above it. The result depends on the visiting order, so for
# an arbitrary plot it is not symmetric in x and y. A categorical plot
# without a Theiler window is a union of full rectangles (run of a state in
# x by run of the same state in y), and there the rule returns exactly those
# rectangles; the order matters only once a Theiler window has cut them.
#
# Each point has at most one parent (rule 1, else rule 2), which is always
# visited before it, so the block of a point is the root of its parent
# chain. A chain moves one cell towards (1, 1) per step and is at most
# n_x + n_y - 2 steps long; replacing every parent by its own parent
# doubles the distance covered, so ceiling(log2(n_x + n_y)) rounds reach
# every root.
.block_areas <- function(z) {
  # which() on the transpose lists the points by x index, then y index
  by_x <- t(z)
  n_y <- nrow(by_x)
  cell <- which(by_x)
  if (length(cell) == 0L) {
    return(integer(0))
  }
  point <- integer(length(by_x))
  point[cell] <- seq_along(cell)
  i <- (cell - 1L) %% n_y + 1L
  # the point at (j, i - 1), then the point at (j - 1, i); 0 when white
  before_y <- ifelse(i > 1L, point[pmax(cell - 1L, 1L)], 0L)
  before_x <- ifelse(cell > n_y, point[pmax(cell - n_y, 1L)], 0L)
  parent <- ifelse(before_y > 0L, before_y,
    ifelse(before_x > 0L, before_x, seq_along(cell))
  )
  rounds <- ceiling(log2(max(2L, nrow(z) + ncol(z))))
  root <- Reduce(\(p, round) p[p], seq_len(rounds), parent)
  areas <- tabulate(root, length(cell))
  areas[areas > 0L]
}
