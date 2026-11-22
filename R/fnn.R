#' False Nearest Neighbours by Embedding Dimension
#'
#' `false_neighbors()` applies the false nearest neighbours test of Kennel,
#' Brown and Abarbanel (1992) to every continuous sequence. In an embedding
#' that is too small, points lie close together only because the attractor
#' is projected onto too few dimensions. For each point the test takes its
#' nearest neighbour in `d` dimensions (Euclidean distance) and adds the
#' next delay coordinate. The neighbour is false when either
#' - the added coordinate separates the two by more than `rtol` times their
#'   distance in `d` dimensions (their eq. 4), or
#' - their distance in `d + 1` dimensions exceeds `atol` times the standard
#'   deviation of the series (their eq. 5).
#'
#' The percentage of false neighbours falls as `d` grows; the embedding
#' dimension is read off where it reaches (nearly) zero. No dimension is
#' chosen here: [estimate_embedding()] chooses one by Cao's method, which
#' was proposed to avoid the tolerance settings of this test.
#'
#' A point's own position is never its neighbour, and neither is a point at
#' distance zero, for which the first ratio is undefined; a point with no
#' other neighbour is not tested, and a dimension in which no point can be
#' tested has `NA` percentages. The standard deviation divides by n, as in
#' the implementations this function agrees with (`nolitsa` and
#' `DelayEmbeddings.jl`, with no Theiler window). Both tests are unchanged
#' by rescaling the series, and the series is standardised before the
#' distances are computed.
#'
#' @inheritParams estimate_delay
#' @param delay Embedding delay (e.g. from [estimate_delay()]; default 1).
#' @param dim_max Largest dimension evaluated (default 10).
#' @param rtol Tolerance of the first test (default 10).
#' @param atol Tolerance of the second test (default 2).
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table` with one row per sequence
#'   and dimension: the unit columns, `dimension`, `neighbors` (points
#'   tested), and the percentages of false neighbours by the first test
#'   (`distance`), by the second (`size`) and by either (`fnn`).
#'
#' @references
#' Kennel, M. B., Brown, R., & Abarbanel, H. D. I. (1992). Determining
#' embedding dimension for phase-space reconstruction using a geometrical
#' construction. *Physical Review A, 45*(6), 3403-3411.
#'
#' @seealso [estimate_embedding()], [estimate_delay()], [rqa()]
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
