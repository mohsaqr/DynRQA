#' False nearest neighbours by embedding dimension
#'
#' @description
#' The false nearest neighbours test examines whether an embedding has
#' enough dimensions. In an embedding of too few dimensions, points lie
#' close together because the attractor is projected onto too small a
#' space. Kennel, Brown and Abarbanel (1992) identify such neighbours by
#' taking, for each point, the nearest neighbour in \eqn{d} dimensions and
#' asking whether the two remain close when the next delay coordinate is
#' added. The percentage of false neighbours decreases as \eqn{d} grows,
#' and the embedding dimension is read off where the percentage reaches
#' zero or nearly so.
#'
#' `false_neighbors()` applies the test to every continuous sequence at
#' the dimensions 1 to `dim_max`. The result provides the percentage of
#' false neighbours at each dimension, by each of the two criteria of the
#' test and by either.
#'
#' The function reports the percentages and leaves the choice of a
#' dimension to the analyst. To have a dimension chosen by Cao's method,
#' which was proposed to avoid the tolerance settings of this test, use
#' [estimate_embedding()].
#'
#' @details
#' The nearest neighbour is found by Euclidean distance. It is false when
#' either of two criteria is met:
#' - the added coordinate separates the two points by more than `rtol`
#'   times their distance in \eqn{d} dimensions (Kennel et al. 1992, Eq.
#'   4);
#' - their distance in \eqn{d + 1} dimensions exceeds `atol` times the
#'   standard deviation of the series (their Eq. 5).
#'
#' The position of a point is excluded from its own neighbours, as is a
#' point at distance zero, for which the first ratio is undefined. A point
#' with no other neighbour is not tested, and a dimension in which no
#' point can be tested has `NA` percentages.
#'
#' The standard deviation divides by \eqn{n}. This follows nolitsa and
#' DelayEmbeddings.jl, with which the function agrees when they use no
#' Theiler window. Both criteria are unchanged by rescaling the series,
#' and the series is standardized before the distances are computed.
#'
#' @inheritParams estimate_delay
#' @param delay Embedding delay, for example from [estimate_delay()]; a
#'   positive integer. Default 1.
#' @param dim_max Largest dimension evaluated; a positive integer. Default
#'   10.
#' @param rtol Tolerance of the first criterion; a positive number. Default
#'   10.
#' @param atol Tolerance of the second criterion; a positive number.
#'   Default 2.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per sequence and
#'   dimension, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the sequence. The columns
#'       `actor`, `session` and `group` follow where they apply.}
#'     \item{`dimension`}{integer: the dimension, from 1 to `dim_max`.}
#'     \item{`neighbors`}{integer: the number of points tested.}
#'     \item{`distance`}{numeric: the percentage of false neighbours by the
#'       first test.}
#'     \item{`size`}{numeric: the percentage by the second test.}
#'     \item{`fnn`}{numeric: the percentage by either test.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{The data are not continuous, or hold a
#'     missing or infinite value.}
#'   \item{`dynrqa_not_univariate`}{A sequence has several variables.}
#'   \item{`dynrqa_too_short`}{A sequence has too few points for
#'     `dim_max` at this delay.}
#'   \item{`dynrqa_constant_series`}{A sequence is constant.}
#' }
#' The conditions for reading the data are those of [rqa()].
#'
#' @references
#' Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
#' embedding dimension for phase-space reconstruction using a geometrical
#' construction. *Physical Review A, 45*(6), 3403-3411.
#' \doi{10.1103/PhysRevA.45.3403}
#'
#' @seealso [estimate_embedding()] to choose a dimension by Cao's method.
#'   [estimate_delay()] for the delay.
#'
#' @examples
#' false_neighbors(sunspot.year, delay = 3, dim_max = 6)
#' @export
false_neighbors <- function(data, actor = NULL, action = NULL, value = NULL,
                            time = NULL,
                            session = NULL, order = NULL, group = NULL,
                            time_threshold = 900, delay = 1L, dim_max = 10L,
                            rtol = 10, atol = 2, digits = 2L) {
  action <- .action_arg(action, value)
  .check(.is_count(delay), "`delay` must be a single integer >= 1.")
  .check(.is_count(dim_max), "`dim_max` must be a single integer >= 1.")
  delay <- as.integer(round(delay))
  dim_max <- as.integer(round(dim_max))
  .check(
    is.numeric(rtol) && length(rtol) == 1L && is.finite(rtol) && rtol > 0 &&
      is.numeric(atol) && length(atol) == 1L && is.finite(atol) && atol > 0,
    "`rtol` and `atol` must each be a single positive number."
  )
  input <- .resolve_sequences(data,
    actor = actor, action = action, time = time, session = session,
    order = order, group = group, time_threshold = time_threshold,
    split_group = TRUE
  )
  .check(.resolve_type(input$seqs, "auto") == "continuous",
    "false_neighbors() needs continuous data: it measures distances.",
    class = "dynrqa_bad_input"
  )
  .check(all(vapply(input$seqs, \(s) NCOL(s) == 1L, logical(1))),
    "false_neighbors() works on one variable at a time.",
    class = "dynrqa_not_univariate"
  )
  .check(length(input$seqs) >= 1L, "`data` holds no sequence.")
  dims <- seq_len(dim_max)
  rows <- lapply(seq_along(input$seqs), \(u) {
    v <- as.numeric(input$seqs[[u]])
    .check(all(is.finite(v)),
      "false_neighbors() needs sequences of finite values without NA.",
      class = "dynrqa_bad_input"
    )
    # in double precision: the product can exceed the integer range
    .check(length(v) > as.numeric(dim_max) * delay + 1,
      sprintf(
        "Sequence %s has %d points: too few for dim_max = %d at delay %d.",
        sQuote(input$units$unit[u], FALSE), length(v), dim_max, delay
      ),
      class = "dynrqa_too_short"
    )
    # scaled by the largest deviation first, so tiny values do not square
    # to zero
    centred <- v - mean(v)
    largest <- max(abs(centred))
    sigma <- if (largest > 0) {
      largest * sqrt(mean((centred / largest)^2))
    } else {
      0
    }
    .check(sigma > 0,
      "A constant sequence has no neighbours to test.",
      class = "dynrqa_constant_series"
    )
    z <- centred / sigma
    st <- vapply(dims, \(m) .fnn_fractions(z, m, delay, rtol, atol), numeric(4))
    cbind(
      input$units[u, , drop = FALSE],
      data.frame(
        dimension = dims, neighbors = as.integer(st[1L, ]),
        distance = 100 * st[2L, ], size = 100 * st[3L, ], fnn = 100 * st[4L, ]
      ),
      row.names = NULL
    )
  })
  .tidy_table(do.call(rbind, rows), digits)
}

# Kennel et al. (1992) at dimension m: number of points tested and the
# fractions failing test 1, test 2 and either. Points are the delay vectors
# that also exist in m + 1 dimensions. `v` is standardised (mean 0, sd 1
# dividing by n), which leaves both tests unchanged and keeps the squared
# distances finite. Without a testable point the fractions are NA.
.fnn_fractions <- function(v, m, delay, rtol, atol) {
  n_pts <- length(v) - m * delay
  cols <- vapply(
    seq_len(m) - 1L, \(k) v[seq_len(n_pts) + k * delay], numeric(n_pts)
  )
  low <- matrix(cols, nrow = n_pts)
  added <- v[seq_len(n_pts) + m * delay]
  nn <- vapply(seq_len(n_pts), \(i) {
    d <- sqrt(rowSums((low - low[rep.int(i, n_pts), , drop = FALSE])^2))
    d[i] <- Inf
    # exactly zero: an identical delay vector, for which test 1 has no ratio
    d[d == 0] <- Inf
    j <- which.min(d)
    c(j, d[j])
  }, numeric(2))
  ok <- is.finite(nn[2L, ])
  j <- nn[1L, ok]
  near <- nn[2L, ok]
  if (!any(ok)) {
    return(c(0, NA_real_, NA_real_, NA_real_))
  }
  gap <- abs(added[ok] - added[j])
  test1 <- gap / near > rtol
  test2 <- sqrt(near^2 + gap^2) > atol
  c(sum(ok), mean(test1), mean(test2), mean(test1 | test2))
}
