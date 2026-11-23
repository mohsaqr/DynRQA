# Distances and mutual information at the edges of the double range.
# Every expected value below is worked out by hand in the comment beside it.

test_that("a tiny difference is not squared away (radius 0)", {
  # 0 and 1e-200 differ, so only the 2 diagonal cells of 4 recur: RR 50%
  s <- summary(rqa(c(0, 1e-200), radius = 0), digits = 15)
  expect_equal(s$RR, 50)
})

test_that("a huge difference stays finite and gives a finite radius", {
  # distances 0, 1e200, 1e200, 0: RR 100% needs the radius 1e200
  r <- summary(choose_radius(c(0, 1e200), target = 100), digits = 15)
  expect_true(is.finite(r$radius))
  expect_equal(r$radius, 1e200)
  expect_equal(r$RR, 100)
  s <- summary(rqa(c(0, 1e200), target_rr = 100), digits = 15)
  expect_equal(s$RR, 100)
})

test_that("huge distances are compared at their own scale", {
  # |0 - 1e200| = 1e200 recurs at 1.5e200; 2e200 and 3e200 do not:
  # 3 diagonal cells + 2 = 5 of 9
  s <- summary(rqa(c(0, 1e200, 3e200), radius = 1.5e200), digits = 15)
  expect_equal(s$RR, 100 * 5 / 9)
})

test_that("unit normalisation handles opposite-signed extremes", {
  # range of (-1e308, 1e308, 0) overflows; the values map to 0, 1, 0.5:
  # the pairs (0, 0.5) and (1, 0.5) recur at 0.6, so 3 + 4 = 7 of 9
  s <- summary(rqa(c(-1e308, 1e308, 0), radius = 0.6, normalize = "unit"),
    digits = 15
  )
  expect_equal(s$RR, 100 * 7 / 9)
})

test_that("z-scores of tiny values are not reported as constant", {
  # (0, 1e-200, 2e-200) has z-scores -1, 0, 1: only the diagonal recurs
  s <- summary(rqa(c(0, 1e-200, 2e-200), radius = 0.1, normalize = "zscore"),
    digits = 15
  )
  expect_equal(s$RR, 100 * 3 / 9)
})

test_that("a constant series is still an error under normalisation", {
  expect_error(rqa(c(1, 1, 1), radius = 1, normalize = "zscore"),
    class = "dynrqa_constant_series"
  )
  expect_error(rqa(c(1, 1, 1), radius = 1, normalize = "unit"),
    class = "dynrqa_constant_series"
  )
})

test_that("the mean rescale survives a sum that overflows", {
  # distances 0 (x2) and 1e308 (x2): their sum overflows, their mean is
  # 2e308 / 4 = 5e307
  p <- .prepare_set(list(c(0, 1e308)), "1", "continuous", 1L, 1L, "none")
  expect_equal(.distance_scale(p[[1L]], p[[1L]], "mean", "euclidean"), 5e307)
})

test_that("distances too large to subtract are never eligible", {
  # 1e308 - (-1e308) overflows: only the 2 diagonal cells of 4 are finite
  expect_error(rqa(c(-1e308, 1e308), target_rr = 100),
    class = "dynrqa_target_unreachable"
  )
  expect_error(.radius_for_rr(c(Inf, Inf), 2, 50),
    class = "dynrqa_target_unreachable"
  )
  expect_equal(.radius_for_rr(c(0, Inf, 2), 3, 60), 2)
  expect_error(rqa(c(-1e308, 1e308), radius = 1, rescale = "max"),
    class = "dynrqa_bad_input"
  )
})

test_that("the rescued norm agrees with the plain one at ordinary scale", {
  # 3-4-5 triangle, shifted to a tiny and a huge scale
  a <- matrix(c(0, 0), nrow = 1L)
  b <- matrix(c(3, 4), nrow = 1L)
  expect_equal(.row_dist(a, b, "euclidean"), 5)
  expect_equal(.row_dist(a * 1e-200, b * 1e-200, "euclidean"), 5e-200)
  expect_equal(.row_dist(a * 1e200, b * 1e200, "euclidean"), 5e200)
  expect_equal(.row_dist(a * 1e200, b * 1e200, "manhattan"), 7e200)
})

test_that("AMI is exactly 0 when the lagged end is constant", {
  # lag 2 on 1 2 2 2: pairs (1, 2), (2, 2); the second end is constant
  expect_identical(.ami(c(1L, 2L, 2L, 2L), 2L), 0)
})

test_that("AMI uses separate marginals for the two ends", {
  # lag 1 on 1 2 1 2 2: pairs (1,2) x2, (2,1), (2,2); p = (1/2, 1/2),
  # q = (1/4, 3/4)
  expected <- 0.5 * log(0.5 / (0.5 * 0.75)) + 0.25 * log(0.25 / (0.5 * 0.25)) +
    0.25 * log(0.25 / (0.5 * 0.75))
  expect_equal(.ami(c(1L, 2L, 1L, 2L, 2L), 1L), expected)
})

test_that("AMI drops pairs with a missing value from all three tables", {
  # lag 1 on 1 NA 2 1 2 2: complete pairs (2,1), (1,2), (2,2);
  # p = q = (1/3, 2/3); MI = (1/3) log(1.5 * 1.5 * 0.75)
  expect_equal(.ami(c(1L, NA, 2L, 1L, 2L, 2L), 1L), log(1.6875) / 3)
})

test_that("AMI is never negative and lag 0 gives the entropy", {
  set.seed(11)
  values <- vapply(seq_len(200), \(i) {
    .ami(sample.int(4L, 15L, replace = TRUE), sample.int(6L, 1L) - 1L)
  }, numeric(1))
  expect_true(all(values >= -sqrt(.Machine$double.eps)))
  # lag 0 on 1 1 2 3: entropy of (1/2, 1/4, 1/4)
  expect_equal(.ami(c(1L, 1L, 2L, 3L), 0L), -(0.5 * log(0.5) + 0.5 * log(0.25)))
})

test_that("max rescale with no defined distance is the constant-series error", {
  # embed 2 on x, NA, y leaves no complete embedded pair of rows
  expect_error(rqa(c(1, NA, 2), embed = 2, radius = 0.5, rescale = "max"),
    class = "dynrqa_constant_series"
  )
})
