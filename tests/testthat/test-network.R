test_that("a hand-drawn recurrence network has the expected measures", {
  # within 0.15: links 1-2, 2-3, 4-5; node 6 isolated
  x <- c(0, 0.1, 0.2, 1, 1.1, 5)
  g <- summary(recurrence_network(rqa(x, radius = 0.15)), digits = 15)
  expect_equal(g$links, 3L)
  expect_equal(g$density, 3 / 15)
  expect_equal(g$transitivity, 0)
  expect_equal(g$clustering, 0)
  # path lengths: 1-2, 2-3 = 1, 1-3 = 2 (both directions), 4-5 = 1
  expect_equal(g$path_length, (2 * (1 + 1 + 2) + 2 * 1) / 8)
  expect_equal(g$components, 3L)
  # degree pairs across links, both directions
  expect_equal(g$assortativity, cor(c(1, 2, 2, 1, 1, 1), c(2, 1, 1, 2, 1, 1)))
  nodes <- recurrence_nodes(recurrence_network(rqa(x, radius = 0.15)))
  expect_equal(nodes$degree, c(1L, 2L, 1L, 1L, 1L, 0L))
  expect_equal(nodes$local_clustering, c(NA, 0, NA, NA, NA, NA))
})

test_that("a complete triangle is fully clustered", {
  g <- summary(recurrence_network(rqa(c(0, 0.05, 0.1), radius = 0.15)),
    digits = 15
  )
  expect_equal(
    unlist(g[c(
      "density", "transitivity", "clustering",
      "path_length"
    )]),
    c(density = 1, transitivity = 1, clustering = 1, path_length = 1)
  )
})

test_that("links never include a point with itself", {
  set.seed(1)
  x <- rnorm(40)
  fit <- rqa(x, radius = 0.5)
  g <- summary(recurrence_network(fit), digits = 15)
  # density is RR without the line of identity, rescaled to N(N - 1) pairs
  rr <- summary(rqa(x, radius = 0.5, theiler = 1), digits = 15)$RR
  expect_equal(g$density, rr / 100 * 40 / 39)
})

test_that("recurrence networks need a continuous auto result", {
  expect_error(recurrence_network(rqa(c("a", "b", "a", "b"))),
    class = "dynrqa_bad_input"
  )
  expect_error(
    recurrence_network(cross_rqa(c(1, 2, 3),
      y = c(2, 1, 3),
      radius = 0.5
    )),
    class = "dynrqa_bad_input"
  )
})
