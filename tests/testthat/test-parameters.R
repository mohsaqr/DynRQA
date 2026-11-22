test_that("AMI of a b a b a b matches the hand-computed values", {
  fit <- estimate_delay(c("a", "b", "a", "b", "a", "b"), lag_max = 2)
  ami <- mutual_information(fit, digits = 15)
  # lag 0: entropy ln 2; lag 1: pairs ab x3, ba x2 -> H(3/5)
  expect_equal(ami$ami, c(log(2), -(0.6 * log(0.6) + 0.4 * log(0.4)), log(2)))
})

test_that("the delay is the first lag where AMI stops falling", {
  expect_equal(DynRQA:::.first_minimum(c(5, 3, 2, 2.5, 1)), 2L)
  expect_equal(DynRQA:::.first_minimum(c(5, 3, 3, 4)), 1L) # flat then rising
  expect_true(is.na(DynRQA:::.first_minimum(c(5, 4, 3, 2))))
  expect_warning(estimate_delay(cumsum(c(1, 2, 3, 4, 5, 6)), lag_max = 3),
    class = "dynrqa_no_minimum"
  )
})

test_that("continuous AMI uses equal-width bins and is scale invariant", {
  x <- c(0.1, 0.5, 0.2, 0.9, 0.4, 0.45, 0.8, 0.3, 0.7, 0.05)
  a <- mutual_information(estimate_delay(x, lag_max = 3, bins = 4), digits = 15)
  b <- mutual_information(estimate_delay(10 * x + 3, lag_max = 3, bins = 4),
    digits = 15
  )
  expect_equal(a$ami, b$ami)
})

test_that("Cao's E(1) and E*(1) match the hand-computed values", {
  # x = 0 1 3 7 15: every point's nearest neighbour is one step back or
  # forward in 1-D, and its 2-D separation is twice (maximum norm) or
  # sqrt(5) times (Euclidean) that distance
  x <- c(0, 1, 3, 7, 15)
  for_metric <- function(metric) {
    e <- estimate_embedding(x, dim_max = 3, metric = metric)
    cao_statistics(e, digits = 15)
  }
  expect_equal(for_metric("maximum")$E[1], 2)
  # with Euclidean distance E1 does not level off on five points, and the
  # call says so
  expect_warning(
    euclidean <- for_metric("euclidean"),
    class = "dynrqa_no_dimension"
  )
  expect_equal(euclidean$E[1], sqrt(5))
  # E*: next-value gaps 2, 2, 4, 8 on the z-scored series
  expect_equal(for_metric("maximum")$E_star[1], 4 / sd(x))
})

test_that("for random data E2 stays near 1 (Cao 1997)", {
  set.seed(11)
  st <- cao_statistics(suppressWarnings(
    estimate_embedding(rnorm(600), dim_max = 6)
  ), digits = 15)
  e2 <- st$E2[!is.na(st$E2)]
  expect_true(all(abs(e2 - 1) < 0.15))
})

test_that("embedding needs continuous, complete data", {
  expect_error(estimate_embedding(c("a", "b", "a", "c", "b")),
    class = "dynrqa_bad_input"
  )
  expect_error(estimate_embedding(c(1.2, NA, 0.4, 0.9, 1.1, 0.3)),
    class = "dynrqa_bad_input"
  )
})

test_that("the radius is the smallest distance reaching the target RR", {
  x <- c(0, 0.3, 1, 1.2, 2.5, 2.6, 4)
  r <- summary(choose_radius(x, target = 40), digits = 15)
  d <- abs(outer(x, x, "-"))
  # all 49 cells count; 40% needs ceiling(19.6) = 20 cells
  expect_equal(r$radius, sort(as.vector(d))[20])
  expect_gte(r$RR, 40)
  below <- max(d[d < r$radius])
  expect_lt(100 * sum(d <= below) / 49, 40)
})

test_that("target_rr gives the same result as passing that radius", {
  # the exact radius: in an auto plot every distance is tied with its mirror
  # (d_ij = d_ji), so any rounding of the radius drops both cells
  set.seed(8)
  x <- rnorm(15)
  r <- choose_radius(x, target = 20)$radii$radius
  a <- summary(rqa(x, target_rr = 20), digits = 15)
  b <- summary(rqa(x, radius = r), digits = 15)
  expect_equal(a$radius, r)
  keep <- c("RR", "DET", "LAM")
  expect_equal(unlist(a[keep]), unlist(b[keep]))
})

test_that("radius and target_rr are exclusive and checked", {
  expect_error(rqa(c(0.1, 0.4, 0.2), radius = 0.1, target_rr = 5),
    class = "dynrqa_missing_radius"
  )
  expect_error(rqa(c("a", "b", "a"), target_rr = 5), class = "dynrqa_bad_input")
  expect_error(choose_radius(c(0.1, 0.4, 0.2), target = 0),
    class = "dynrqa_bad_input"
  )
  expect_error(choose_radius(c(0.1, 0.4, 0.2, 0.3), target = 90, theiler = 3),
    class = "dynrqa_target_unreachable"
  )
})

test_that("the acf delay is the first lag at or below the crossing", {
  # 1 2 3 4 5: mean 3, deviations -2 -1 0 1 2, sum of squares 10.
  # acf(1) = (2 + 0 + 0 + 2) / 10 = 0.4; acf(2) = (0 - 1 + 0) / 10 = -0.1.
  d <- estimate_delay(c(1, 2, 3, 4, 5), method = "acf", lag_max = 3)
  expect_equal(autocorrelation(d, digits = 10)$acf, c(1, 0.4, -0.1, -0.4))
  expect_identical(summary(d)$delay, 2L)
  expect_equal(summary(d, digits = 10)$acf, -0.1)
  high <- estimate_delay(c(1, 2, 3, 4, 5), method = "acf", crossing = 0.5, lag_max = 3)
  expect_identical(summary(high)$delay, 1L)
})

test_that("the acf delay needs continuous data and warns without a crossing", {
  expect_error(
    estimate_delay(c("a", "b", "a", "b"), method = "acf"),
    class = "dynrqa_bad_input"
  )
  expect_warning(
    estimate_delay(c(1, 2, 3, 4, 5), method = "acf", lag_max = 1),
    class = "dynrqa_no_minimum"
  )
})
